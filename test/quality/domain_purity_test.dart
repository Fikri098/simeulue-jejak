import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('TC-20 domain murni Dart: tidak ada import Flutter/Drift/Supabase di domain', () {
    final domainDirs = Directory('lib/features')
        .listSync()
        .whereType<Directory>()
        .map((d) => Directory('${d.path}/domain'))
        .where((d) => d.existsSync());

    final forbidden = RegExp(
      r'''import\s+['"]package:(flutter|drift|supabase_flutter|flutter_riverpod)''',
    );

    final violations = <String>[];
    for (final dir in domainDirs) {
      for (final file in dir.listSync(recursive: true)) {
        if (file is! File || !file.path.endsWith('.dart')) continue;
        for (final line in file.readAsLinesSync()) {
          if (forbidden.hasMatch(line)) {
            violations.add('${file.path}: $line');
          }
        }
      }
    }

    expect(violations, isEmpty, reason: violations.join('\n'));
  });
}
