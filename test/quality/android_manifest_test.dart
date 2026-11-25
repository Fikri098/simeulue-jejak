import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('manifest main mendeklarasikan izin rilis yang dibutuhkan', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml');
    expect(
      manifest.existsSync(),
      isTrue,
      reason: 'android/app/src/main/AndroidManifest.xml tidak ditemukan',
    );
    final content = manifest.readAsStringSync();

    const requiredPermissions = <String>[
      'android.permission.INTERNET',
      'android.permission.ACCESS_FINE_LOCATION',
      'android.permission.ACCESS_COARSE_LOCATION',
    ];

    for (final permission in requiredPermissions) {
      expect(
        content,
        contains('<uses-permission android:name="$permission"/>'),
        reason:
            '$permission harus ada di manifest main, bukan hanya debug/profile',
      );
    }
  });
}
