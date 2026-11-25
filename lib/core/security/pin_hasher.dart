import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Hash PIN ringan untuk proteksi antarmuka, bukan autentikasi akun.
///
/// Gunakan HMAC-SHA256 berulang dengan salt acak per profil. Ini bukan
/// pengganti Argon2/bcrypt dan tidak boleh dipasarkan sebagai keamanan akun.
class PinHasher {
  static const int iterations = 50000;
  static const int saltBytes = 16;

  const PinHasher();

  PinHashResult hash(String pin) {
    _validate(pin);
    final salt = _newSalt();
    return PinHashResult(hash: _derive(pin, salt), salt: salt);
  }

  bool verify(String pin, String expectedHash, String salt) {
    _validate(pin);
    if (expectedHash.isEmpty || salt.isEmpty) return false;
    final actual = _derive(pin, salt);
    return _constantTimeEquals(actual, expectedHash);
  }

  void _validate(String pin) {
    if (pin.length < 4 || pin.length > 8 || RegExp(r'\D').hasMatch(pin)) {
      throw ArgumentError('PIN harus 4–8 digit angka');
    }
  }

  String _newSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(saltBytes, (_) => random.nextInt(256));
    return base64.encode(bytes);
  }

  String _derive(String pin, String salt) {
    final key = utf8.encode(salt);
    final hmac = Hmac(sha256, key);
    var block = utf8.encode(pin).toList();
    for (var i = 0; i < iterations; i++) {
      final counter = utf8.encode(i.toString());
      block = hmac.convert(<int>[...block, ...counter]).bytes.toList();
    }
    return base64.encode(block);
  }

  bool _constantTimeEquals(String a, String b) {
    final aBytes = utf8.encode(a);
    final bBytes = utf8.encode(b);
    if (aBytes.length != bBytes.length) return false;
    var diff = 0;
    for (var i = 0; i < aBytes.length; i++) {
      diff |= aBytes[i] ^ bBytes[i];
    }
    return diff == 0;
  }
}

class PinHashResult {
  final String hash;
  final String salt;

  const PinHashResult({required this.hash, required this.salt});
}
