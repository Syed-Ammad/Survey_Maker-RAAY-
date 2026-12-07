import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Cryptographic helpers for hashed device/IP signals, passcodes, and share tokens.
abstract final class SecurityCrypto {
  /// HMAC-SHA256 hex digest (Section 8.6: never store raw device or IP IDs).
  static String hmacSha256Hex(String value, {required String pepper}) {
    final hmac = Hmac(sha256, utf8.encode(pepper));
    return hmac.convert(utf8.encode(value)).toString();
  }

  /// Iterated SHA-256 slow hash for invite-only share passcodes in mock mode.
  static String hashPasscode(String passcode, {required String salt}) {
    List<int> bytes = utf8.encode('$salt:$passcode');
    for (var i = 0; i < 4000; i++) {
      bytes = sha256.convert(bytes).bytes;
    }
    return base64UrlEncode(bytes);
  }

  static bool verifyPasscode({
    required String passcode,
    required String salt,
    required String expectedHash,
  }) {
    return hashPasscode(passcode, salt: salt) == expectedHash;
  }

  /// Generates a 128-bit cryptographically secure base64url share token (Section 7.7).
  static String generateShareToken() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return base64UrlEncode(bytes).replaceAll('=', '');
  }
}
