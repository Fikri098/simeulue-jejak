import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/foundation.dart' show FlutterError, kReleaseMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simeulue_jejak/app/app.dart';
import 'package:simeulue_jejak/app/providers.dart';
import 'package:simeulue_jejak/core/observability/app_logger.dart';
import 'package:simeulue_jejak/core/services/map_cache_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  await runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      FlutterError.onError = (details) {
        FlutterError.presentError(details);
        AppLogger.error(
          'Galat Flutter',
          details.exception,
          details.stack,
          source: 'flutter',
        );
      };
      PlatformDispatcher.instance.onError = (error, stack) {
        AppLogger.error('Galat platform', error, stack, source: 'platform');
        return true;
      };

      var config = AppConfig.fromEnvironment();
      AppConfig.assertReleaseConfig(config, isRelease: kReleaseMode);
      final startupIssues = <String>[];

      if (config.hasSupabaseConfig) {
        try {
          await Supabase.initialize(
            url: config.supabaseUrl,
            publishableKey: config.supabaseAnonKey,
          );
        } catch (error, stack) {
          AppLogger.error(
            'Inisialisasi Supabase gagal',
            error,
            stack,
            source: 'startup',
          );
          // Jangan tampilkan exception mentah: bisa memuat detail endpoint/kunci.
          config = config.withoutSupabase;
          startupIssues.add(
            'Supabase gagal diinisialisasi. Aplikasi berjalan tanpa sinkronisasi; data lokal tetap tersedia.',
          );
        }
      }

      try {
        await MapCacheService().ensureInitialized();
      } catch (error, stack) {
        AppLogger.error(
          'Inisialisasi cache peta gagal',
          error,
          stack,
          source: 'startup',
        );
        startupIssues.add(
          'Cache peta belum siap. Peta tetap dapat dibuka tanpa unduhan offline.',
        );
      }

      runApp(
        ProviderScope(
          overrides: [
            appConfigProvider.overrideWithValue(config),
            startupIssuesProvider.overrideWithValue(
              List.unmodifiable(startupIssues),
            ),
          ],
          child: const SimeulueJejakApp(),
        ),
      );
    },
    (error, stack) {
      AppLogger.error('Galat zone async', error, stack, source: 'zone');
    },
  );
}
