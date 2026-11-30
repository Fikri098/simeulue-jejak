import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('TC-19 audit secret: tidak ada kredensial nyata di seluruh repo', () {
    // Direktori hasil build dan state lokal CLI bukan source; keberadaannya
    // diverifikasi lewat .gitignore, bukan dipindai sebagai konten repo.
    const ignoredDirNames = <String>{
      '.dart_tool',
      '.git',
      '.gradle',
      '.idea',
      'build',
      'coverage',
    };

    // File konfigurasi lokal bersifat gitignored. Audit tetap memastikan
    // pola pengabaiannya ada di .gitignore (lihat assertion di bawah).
    const skippedFiles = <String>{
      '.env',
      '.env.local',
      'config.local.json',
      'config.staging.json',
      // File ini mengandung pola deteksi, sehingga akan self-match.
      'test/quality/secret_audit_test.dart',
    };

    final patterns = _forbiddenPatterns();

    final files = <File>[];
    _collectTextFiles(Directory.current, files, ignoredDirNames, skippedFiles);
    expect(
      files,
      isNotEmpty,
      reason: 'Audit tidak menemukan file untuk dipindai',
    );

    final violations = <String>[];
    for (final file in files) {
      final String content;
      try {
        // Beberapa artefak bukti ditulis oleh PowerShell dengan enkode yang
        // tidak selalu UTF-8 murni. Decode dengan allowMalformed tetap
        // memindai bagian teks yang valid tanpa menggagalkan audit.
        content = utf8.decode(file.readAsBytesSync(), allowMalformed: true);
      } on FormatException {
        // File teks yang ternyata biner dilewati dengan aman.
        continue;
      }
      for (final entry in patterns.entries) {
        if (entry.value.hasMatch(content)) {
          violations.add('${_relative(file.path)}: ${entry.key}');
        }
      }
    }

    expect(violations, isEmpty, reason: violations.join('\n'));

    final gitignore = File('.gitignore').readAsStringSync();
    for (final pattern in const <String>[
      'config.local.json',
      'config.staging.json',
      'android/key.properties',
      'supabase/.temp/',
      '!.env.example',
    ]) {
      expect(
        gitignore.contains(pattern),
        isTrue,
        reason: '.gitignore harus memuat aturan "$pattern"',
      );
    }
  });

  test('pola audit mendeteksi nilai nyata dan menerima placeholder', () {
    final patterns = _forbiddenPatterns();

    final samples = <String, String>{
      'URL proyek Supabase nyata': 'https://abcdefghijklmnopqrst.supabase.co',
      'publishable key nyata': 'sb_publishable_${'A' * 30}',
      'secret key internal': 'sb_secret_${'B' * 24}',
      'penugasan service_role': 'service_role: ${'C' * 30}',
      'JWT': 'eyJ${'A' * 12}.${'B' * 12}.${'C' * 12}',
    };
    for (final entry in samples.entries) {
      expect(
        patterns[entry.key]!.hasMatch(entry.value),
        isTrue,
        reason: 'Pola ${entry.key} gagal mendeteksi contoh nyata',
      );
    }

    const placeholders = <String>[
      'https://<project-ref>.supabase.co',
      'sb_publishable_<GANTI_DENGAN_PUBLISHABLE_KEY>',
      'Jangan pernah memasukkan service_role key ke aplikasi.',
    ];
    for (final placeholder in placeholders) {
      final matched = patterns.entries
          .where((entry) => entry.value.hasMatch(placeholder))
          .map((entry) => entry.key)
          .toList();
      expect(
        matched,
        isEmpty,
        reason: 'Placeholder terdeteksi sebagai secret: $matched',
      );
    }
  });
}

Map<String, RegExp> _forbiddenPatterns() {
  return <String, RegExp>{
    'URL proyek Supabase nyata': RegExp(
      r'https://[a-z0-9]{20,}\.supabase\.co',
      caseSensitive: false,
    ),
    'publishable key nyata': RegExp(r'sb_publishable_[A-Za-z0-9_-]{20,}'),
    'secret key internal': RegExp(r'sb_secret_[A-Za-z0-9_-]{16,}'),
    'penugasan service_role': RegExp(
      r'service_role.{0,24}?[:=].{0,4}?[A-Za-z0-9_-]{20,}',
      caseSensitive: false,
    ),
    'JWT': RegExp(
      r'eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}',
    ),
  };
}

const _textExtensions = <String>{
  '.dart',
  '.kt',
  '.kts',
  '.gradle',
  '.xml',
  '.properties',
  '.md',
  '.yaml',
  '.yml',
  '.json',
  '.sql',
  '.env',
  '.example',
  '.toml',
  '.txt',
  '.lock',
};

void _collectTextFiles(
  Directory dir,
  List<File> out,
  Set<String> ignoredDirNames,
  Set<String> skippedFiles,
) {
  for (final entity in dir.listSync()) {
    final relative = _relative(entity.path);
    if (entity is Directory) {
      final segments = relative.split('/');
      if (segments.any(ignoredDirNames.contains) ||
          relative == 'supabase/.temp' ||
          relative.startsWith('supabase/.temp/')) {
        continue;
      }
      _collectTextFiles(entity, out, ignoredDirNames, skippedFiles);
      continue;
    }
    if (entity is! File) continue;
    if (skippedFiles.contains(relative)) continue;
    final lower = entity.path.toLowerCase();
    if (!_textExtensions.any(lower.endsWith)) continue;
    out.add(entity);
  }
}

String _relative(String path) {
  final normalized = path.replaceAll(r'\', '/');
  final root = Directory.current.path.replaceAll(r'\', '/');
  final prefix = '$root/';
  return normalized.startsWith(prefix)
      ? normalized.substring(prefix.length)
      : normalized;
}
