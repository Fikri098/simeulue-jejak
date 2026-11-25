import 'package:flutter_test/flutter_test.dart';

import 'package:simeulue_jejak/core/config/app_config.dart';

void main() {
  AppConfig productionLike() => const AppConfig(
    supabaseUrl: 'https://example.invalid',
    supabaseAnonKey: 'dummy-anon-key',
    forceDemo: false,
  );

  group('AppConfig.assertReleaseConfig', () {
    test('debug tetap boleh memakai data demo', () {
      expect(
        () =>
            AppConfig.assertReleaseConfig(const AppConfig(), isRelease: false),
        returnsNormally,
      );
    });

    test('release menolak FORCE_DEMO=true', () {
      expect(
        () => AppConfig.assertReleaseConfig(const AppConfig(), isRelease: true),
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            contains('FORCE_DEMO=false'),
          ),
        ),
      );
    });

    test('release menolak konfigurasi Supabase yang tidak disuntikkan', () {
      expect(
        () => AppConfig.assertReleaseConfig(
          const AppConfig(forceDemo: false),
          isRelease: true,
        ),
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            contains('SUPABASE_URL'),
          ),
        ),
      );
    });

    test('release menerima konfigurasi yang lengkap', () {
      expect(
        () => AppConfig.assertReleaseConfig(productionLike(), isRelease: true),
        returnsNormally,
      );
    });
  });
}
