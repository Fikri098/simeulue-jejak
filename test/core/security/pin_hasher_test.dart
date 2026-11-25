import 'package:flutter_test/flutter_test.dart';
import 'package:simeulue_jejak/core/security/pin_hasher.dart';

void main() {
  const hasher = PinHasher();

  test('hash produces salt and hash; verify succeeds', () {
    final result = hasher.hash('1234');
    expect(result.salt, isNotEmpty);
    expect(result.hash, isNotEmpty);
    expect(hasher.verify('1234', result.hash, result.salt), isTrue);
  });

  test('verify rejects wrong PIN', () {
    final result = hasher.hash('1234');
    expect(hasher.verify('9999', result.hash, result.salt), isFalse);
  });

  test('same PIN gets different salt', () {
    final first = hasher.hash('1234');
    final second = hasher.hash('1234');
    expect(first.salt, isNot(second.salt));
  });

  test('invalid PIN throws', () {
    expect(() => hasher.hash('12'), throwsArgumentError);
    expect(() => hasher.hash('abcdef'), throwsArgumentError);
  });
}
