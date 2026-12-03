import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Turns a PIN into something safe to store.
///
/// The PIN is never kept. A salted hash is, so reading the database does not
/// reveal the number, and two people choosing the same PIN do not produce
/// the same stored value.
abstract final class AppLockCrypto {
  const AppLockCrypto._();

  static String newSalt([Random? random]) {
    final source = random ?? Random.secure();
    final bytes = List<int>.generate(16, (_) => source.nextInt(256));
    return base64Url.encode(bytes);
  }

  static String hash(String pin, String salt) {
    return sha256.convert(utf8.encode('$salt|$pin')).toString();
  }

  /// Compares in constant time, so the number of correct leading digits
  /// cannot be learned from how long the check takes.
  static bool matches({
    required String pin,
    required String salt,
    required String expectedHash,
  }) {
    final actual = hash(pin, salt);
    if (actual.length != expectedHash.length) return false;

    var difference = 0;
    for (var i = 0; i < actual.length; i++) {
      difference |= actual.codeUnitAt(i) ^ expectedHash.codeUnitAt(i);
    }
    return difference == 0;
  }
}

/// Whether the app is currently covered.
enum LockState {
  /// No PIN has been set.
  disabled,

  /// A PIN is set and the app is locked.
  locked,

  /// A PIN is set and the user has entered it.
  unlocked,
}
