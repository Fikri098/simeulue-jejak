import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simeulue_jejak/app/catalog_provider.dart';
import 'package:simeulue_jejak/app/core_providers.dart';
import 'package:simeulue_jejak/core/database/app_database.dart';
import 'package:simeulue_jejak/core/sync/sync_service.dart';
import 'package:simeulue_jejak/features/catalog/data/repositories/catalog_repository.dart';

class _StubSyncService extends SyncService {
  _StubSyncService({
    required super.config,
    required super.database,
    required super.catalogRepository,
    required this.result,
  }) : super();

  final SyncResult result;
  int callCount = 0;

  @override
  Future<SyncResult> sync() async {
    callCount++;
    return result;
  }
}

void main() {
  test(
    'AppConfig default aman dan withoutSupabase menonaktifkan sinkronisasi',
    () {
      const config = AppConfig();
      expect(config.forceDemo, isTrue);
      expect(config.hasSupabaseConfig, isFalse);

      const configured = AppConfig(
        supabaseUrl: 'https://example.invalid',
        supabaseAnonKey: 'dummy-key',
        forceDemo: false,
      );
      final degraded = configured.withoutSupabase;
      expect(degraded.hasSupabaseConfig, isFalse);
      expect(degraded.forceDemo, isFalse);
      expect(degraded.syncConfigLabel, 'Supabase belum dikonfigurasi');
    },
  );

  test('copyWith dapat menghapus error dan pesan sinkronisasi lama', () {
    const state = CatalogState(
      error: 'Kesalahan lama',
      syncStatus: CatalogSyncStatus.failure,
      syncMessage: 'Pesan lama',
    );
    final cleared = state.copyWith(
      clearError: true,
      clearSyncMessage: true,
      syncStatus: CatalogSyncStatus.idle,
    );

    expect(cleared.error, isNull);
    expect(cleared.syncMessage, isNull);
    expect(cleared.syncStatus, CatalogSyncStatus.idle);
  });

  test(
    'kegagalan sync terlihat di state tetapi katalog lokal tetap dipakai',
    () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);

      const config = AppConfig(
        supabaseUrl: 'https://example.invalid',
        supabaseAnonKey: 'dummy-key',
      );
      const message = 'Sinkronisasi gagal. Data lokal tetap dipakai.';
      final container = ProviderContainer(
        overrides: [
          appConfigProvider.overrideWithValue(config),
          appDatabaseProvider.overrideWithValue(database),
          connectivityProvider.overrideWithValue(const AsyncData<bool>(true)),
          syncServiceProvider.overrideWithValue(
            _StubSyncService(
              config: config,
              database: database,
              catalogRepository: CatalogRepository(database),
              result: const SyncResult(success: false, message: message),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(catalogProvider.notifier).load();
      await container.read(catalogProvider.notifier).syncIfOnline();

      final state = container.read(catalogProvider);
      expect(state.syncStatus, CatalogSyncStatus.failure);
      expect(state.syncMessage, contains(message));
      expect(state.syncMessage, contains('otomatis'));
      expect(state.destinations, isNotEmpty);
    },
  );

  test('retry otomatis ditunda dan tombol paksa mengulang segera', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);

    const config = AppConfig(
      supabaseUrl: 'https://example.invalid',
      supabaseAnonKey: 'dummy-key',
    );
    final stub = _StubSyncService(
      config: config,
      database: database,
      catalogRepository: CatalogRepository(database),
      result: const SyncResult(
        success: false,
        message: 'Sinkronisasi gagal. Data lokal tetap dipakai.',
      ),
    );
    final container = ProviderContainer(
      overrides: [
        appConfigProvider.overrideWithValue(config),
        appDatabaseProvider.overrideWithValue(database),
        connectivityProvider.overrideWithValue(const AsyncData<bool>(true)),
        syncServiceProvider.overrideWithValue(stub),
      ],
    );
    addTearDown(container.dispose);

    final notifier = container.read(catalogProvider.notifier);
    await notifier.syncIfOnline();
    await notifier.syncIfOnline();

    expect(stub.callCount, 1);
    expect(container.read(catalogProvider).syncMessage, contains('otomatis'));

    await notifier.syncIfOnline(force: true);
    expect(stub.callCount, 2);
  });
}
