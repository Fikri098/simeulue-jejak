import 'package:flutter_test/flutter_test.dart';

import 'package:simeulue_jejak/core/observability/app_logger.dart';

void main() {
  setUp(AppLogger.clear);

  test('redact menghapus URL dan penugasan nilai sensitif', () {
    final result = AppLogger.redact(
      'Gagal ke https://example.invalid/path '
      'api_key=abcdefghijklmnopqrstuvwxyz123456 token=jwt-placeholder',
    );

    expect(result, contains('[URL dihapus]'));
    expect(result, contains('api_key=[dihapus]'));
    expect(result, contains('token=[dihapus]'));
    expect(result, isNot(contains('example.invalid')));
    expect(result, isNot(contains('abcdefghijklmnopqrstuvwxyz123456')));
  });

  test('redact menghapus pola kunci dan token yang dikenal', () {
    final result = AppLogger.redact(
      'kunci sb_publishable_abcdefghij dan '
      'token eyJabcdefgh.ijklmnop.qrstuvwx',
    );

    expect(result, contains('[kunci dihapus]'));
    expect(result, contains('[token dihapus]'));
    expect(result, isNot(contains('sb_publishable_abcdefghij')));
  });

  test('error memakai runtimeType, bukan toString exception', () {
    AppLogger.error(
      'Gagal menyimpan',
      StateError('detail rahasia'),
      StackTrace.current,
      source: 'test',
    );

    final entry = AppLogger.entries.single;
    expect(entry.level, AppLogLevel.error);
    expect(entry.message, contains('StateError'));
    expect(entry.message, isNot(contains('detail rahasia')));
  });

  test('penyimpanan dibatasi 50 entri terakhir', () {
    for (var index = 1; index <= 52; index++) {
      AppLogger.info('pesan $index');
    }

    expect(AppLogger.entries, hasLength(50));
    expect(AppLogger.entries.first.message, contains('pesan 3'));
    expect(AppLogger.entries.last.message, contains('pesan 52'));
  });
}
