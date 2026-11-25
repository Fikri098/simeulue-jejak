import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:simeulue_jejak/core/config/app_config.dart';
import 'package:simeulue_jejak/core/database/app_database.dart' as db;
import 'package:simeulue_jejak/core/services/map_cache_service.dart';

export 'package:simeulue_jejak/core/config/app_config.dart';

final appDatabaseProvider = Provider<db.AppDatabase>((ref) {
  final database = db.AppDatabase();
  ref.onDispose(database.close);
  return database;
});

final appConfigProvider = Provider<AppConfig>(
  (ref) => AppConfig.fromEnvironment(),
);

/// Masalah non-fatal yang terjadi sebelum `runApp()`.
///
/// Isinya sudah berupa pesan aman untuk pengguna, bukan teks exception mentah.
final startupIssuesProvider = Provider<List<String>>((ref) => const <String>[]);

final mapCacheServiceProvider = Provider<MapCacheService>(
  (ref) => MapCacheService(),
);

final connectivityProvider = StreamProvider<bool>((ref) async* {
  final results = await Connectivity().checkConnectivity();
  yield results.any((result) => result != ConnectivityResult.none);
  yield* Connectivity().onConnectivityChanged.map(
    (results) => results.any((result) => result != ConnectivityResult.none),
  );
});

class SessionNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void unlock() => state = true;
  void lock() => state = false;
}

final sessionProvider = NotifierProvider<SessionNotifier, bool>(
  SessionNotifier.new,
);
