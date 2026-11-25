import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Penandatanganan release tanpa secret plaintext', () {
    test('Gradle membaca kredensial dari environment variable', () {
      final gradle = File('android/app/build.gradle.kts').readAsStringSync();

      for (final name in <String>[
        'SIMEULUE_STORE_PASSWORD',
        'SIMEULUE_KEY_PASSWORD',
        'SIMEULUE_KEY_ALIAS',
        'SIMEULUE_KEYSTORE_FILE',
      ]) {
        expect(gradle, contains(name), reason: '$name belum dipakai Gradle');
      }
      expect(gradle, contains('System.getenv(name)'));
      expect(gradle, isNot(contains('keyPassword = keystoreProperties[')));
      expect(gradle, isNot(contains('storePassword = keystoreProperties[')));
    });

    test('Template key.properties hanya berisi penanda env', () {
      final example = File('android/key.properties.example').readAsStringSync();

      expect(example, contains('storePassword=env:SIMEULUE_STORE_PASSWORD'));
      expect(example, contains('keyPassword=env:SIMEULUE_KEY_PASSWORD'));
      expect(example, isNot(contains('GANTI_DENGAN_')));
    });

    test('key.properties lokal tidak menyimpan password plaintext', () {
      final file = File('android/key.properties');
      if (!file.existsSync()) return;

      final pattern = RegExp(r'^\s*(storePassword|keyPassword)\s*=\s*(.*)$');
      for (final line in file.readAsLinesSync()) {
        final match = pattern.firstMatch(line);
        if (match == null) continue;
        final value = match.group(2)!.trim();
        expect(
          value.isEmpty || value.startsWith('env:'),
          isTrue,
          reason: '${match.group(1)} tidak boleh berisi nilai plaintext',
        );
      }
    });

    test('CI memakai repository secret dan tidak mencetak nilainya', () {
      final workflow = File('.github/workflows/ci.yml').readAsStringSync();

      for (final name in <String>[
        'SIMEULUE_KEYSTORE_BASE64',
        'SIMEULUE_STORE_PASSWORD',
        'SIMEULUE_KEY_PASSWORD',
        'SIMEULUE_KEY_ALIAS',
      ]) {
        expect(
          workflow,
          contains('secrets.$name'),
          reason: '$name belum dipakai CI',
        );
      }
      expect(workflow, contains('base64 --decode'));
      expect(workflow, contains('chmod 600'));
      expect(workflow, isNot(contains('echo \$SIMEULUE_STORE_PASSWORD')));
      expect(workflow, isNot(contains('echo \$SIMEULUE_KEY_PASSWORD')));
    });
  });
}
