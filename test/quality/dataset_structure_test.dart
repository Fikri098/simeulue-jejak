import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Dataset terverifikasi: struktur folder & header CSV (jika ada)', () {
    final verifiedDir = Directory('data/verified');
    expect(
      verifiedDir.existsSync(),
      isTrue,
      reason: 'Folder data/verified harus ada',
    );

    final readme = File('data/verified/README.md');
    expect(
      readme.existsSync(),
      isTrue,
      reason: 'data/verified/README.md harus ada',
    );

    const requiredDestHeaders = [
      'id',
      'slug',
      'name',
      'category',
      'latitude',
      'longitude',
      'description',
      'access_status',
      'verified_by',
      'verified_at',
      'verification_method',
    ];
    const requiredEdgeHeaders = [
      'from_id',
      'to_id',
      'mode',
      'duration_min',
      'verified_at',
      'source',
    ];

    final destFile = File('data/verified/destinations.csv');
    if (destFile.existsSync()) {
      final lines = destFile.readAsLinesSync();
      expect(lines, isNotEmpty, reason: 'destinations.csv tidak boleh kosong');
      final headers = lines.first.split(',').map((h) => h.trim()).toList();
      for (final h in requiredDestHeaders) {
        expect(
          headers,
          contains(h),
          reason: 'destinations.csv: kolom wajib "$h" hilang',
        );
      }
    }

    final edgeFile = File('data/verified/travel_edges.csv');
    if (edgeFile.existsSync()) {
      final lines = edgeFile.readAsLinesSync();
      expect(lines, isNotEmpty, reason: 'travel_edges.csv tidak boleh kosong');
      final headers = lines.first.split(',').map((h) => h.trim()).toList();
      for (final h in requiredEdgeHeaders) {
        expect(
          headers,
          contains(h),
          reason: 'travel_edges.csv: kolom wajib "$h" hilang',
        );
      }
    }
  });
}
