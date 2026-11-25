import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:simeulue_jejak/app/core_providers.dart';
import 'package:simeulue_jejak/core/observability/app_logger.dart';
import 'package:simeulue_jejak/core/sync/sync_retry_policy.dart';
import 'package:simeulue_jejak/core/sync/sync_service.dart';
import 'package:simeulue_jejak/features/catalog/data/repositories/catalog_repository.dart';
import 'package:simeulue_jejak/features/catalog/domain/entities/destination.dart';
import 'package:simeulue_jejak/features/itinerary/domain/entities/travel_graph.dart';

final catalogRepositoryProvider = Provider<CatalogRepository>((ref) {
  return CatalogRepository(
    ref.watch(appDatabaseProvider),
    forceDemo: ref.watch(appConfigProvider).forceDemo,
  );
});

final syncServiceProvider = Provider<SyncService>((ref) {
  return SyncService(
    config: ref.watch(appConfigProvider),
    database: ref.watch(appDatabaseProvider),
    catalogRepository: ref.watch(catalogRepositoryProvider),
  );
});

/// Hasil sinkronisasi yang aman ditampilkan di UI.
enum CatalogSyncStatus { idle, syncing, success, failure }

class CatalogState {
  final List<Destination> destinations;
  final TravelGraph graph;
  final bool isDemo;
  final DateTime? lastSyncedAt;
  final bool isLoading;
  final String? error;
  final CatalogSyncStatus syncStatus;
  final String? syncMessage;

  const CatalogState({
    this.destinations = const <Destination>[],
    this.graph = TravelGraph.empty,
    this.isDemo = false,
    this.lastSyncedAt,
    this.isLoading = false,
    this.error,
    this.syncStatus = CatalogSyncStatus.idle,
    this.syncMessage,
  });

  /// `clearError`/`clearSyncMessage` diperlukan karena `null` pada parameter
  /// biasa berarti "tidak diubah", bukan "hapus nilai lama".
  CatalogState copyWith({
    List<Destination>? destinations,
    TravelGraph? graph,
    bool? isDemo,
    DateTime? lastSyncedAt,
    bool? isLoading,
    String? error,
    bool clearError = false,
    CatalogSyncStatus? syncStatus,
    String? syncMessage,
    bool clearSyncMessage = false,
  }) {
    return CatalogState(
      destinations: destinations ?? this.destinations,
      graph: graph ?? this.graph,
      isDemo: isDemo ?? this.isDemo,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      syncStatus: syncStatus ?? this.syncStatus,
      syncMessage: clearSyncMessage ? null : (syncMessage ?? this.syncMessage),
    );
  }
}

class CatalogNotifier extends Notifier<CatalogState> {
  static const String _syncFailureMessage =
      'Sinkronisasi gagal. Data lokal tetap dipakai.';

  @override
  CatalogState build() {
    ref.onDispose(() => _retryTimer?.cancel());
    return const CatalogState(isLoading: true);
  }

  bool _syncing = false;
  int _failureCount = 0;
  Timer? _retryTimer;

  Future<void> load() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final snapshot = await ref.read(catalogRepositoryProvider).load();
      state = state.copyWith(
        destinations: snapshot.destinations,
        graph: snapshot.graph,
        isDemo: snapshot.isDemo,
        lastSyncedAt: snapshot.lastSyncedAt,
        isLoading: false,
        clearError: true,
      );
    } catch (error, stack) {
      AppLogger.error('Katalog gagal dimuat', error, stack, source: 'catalog');
      state = state.copyWith(isLoading: false, error: 'Katalog gagal dimuat.');
    }
  }

  /// Sinkronisasi otomatis mematuhi backoff. `force: true` dipakai oleh
  /// tombol "Coba lagi" dan mengulang dari percobaan pertama.
  Future<void> syncIfOnline({bool force = false}) async {
    if (_syncing) return;
    if (!force && _retryTimer != null) return;
    if (force) {
      _retryTimer?.cancel();
      _retryTimer = null;
      _failureCount = 0;
    }
    await _syncNow();
  }

  Future<void> _syncNow() async {
    if (_syncing) return;
    final config = ref.read(appConfigProvider);
    if (!config.hasSupabaseConfig) return;
    if ((ref.read(connectivityProvider).value ?? false) == false) return;

    _syncing = true;
    state = state.copyWith(
      syncStatus: CatalogSyncStatus.syncing,
      clearSyncMessage: true,
    );
    try {
      final result = await ref.read(syncServiceProvider).sync();
      if (!result.success) {
        _handleSyncFailure();
        return;
      }

      _failureCount = 0;
      _retryTimer?.cancel();
      _retryTimer = null;
      await load();
      state = state.copyWith(
        syncStatus: CatalogSyncStatus.success,
        syncMessage: result.message,
        lastSyncedAt: result.syncedAt ?? state.lastSyncedAt,
      );
    } catch (error, stack) {
      AppLogger.error(
        'Sinkronisasi tidak terduga',
        error,
        stack,
        source: 'catalog',
      );
      _handleSyncFailure();
    } finally {
      _syncing = false;
    }
  }

  void _handleSyncFailure() {
    _failureCount++;
    AppLogger.warning(
      '$_syncFailureMessage Percobaan ke-$_failureCount.',
      source: 'catalog',
    );

    if (!SyncRetryPolicy.shouldRetry(_failureCount)) {
      state = state.copyWith(
        syncStatus: CatalogSyncStatus.failure,
        syncMessage: '$_syncFailureMessage Tekan "Coba lagi" untuk mengulang.',
      );
      return;
    }

    final delay = SyncRetryPolicy.delayFor(_failureCount);
    _retryTimer?.cancel();
    _retryTimer = Timer(delay, () {
      _retryTimer = null;
      unawaited(_syncNow());
    });
    state = state.copyWith(
      syncStatus: CatalogSyncStatus.failure,
      syncMessage: '$_syncFailureMessage Akan dicoba lagi otomatis.',
    );
  }
}

final catalogProvider = NotifierProvider<CatalogNotifier, CatalogState>(
  CatalogNotifier.new,
);
