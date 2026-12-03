import 'package:drift/drift.dart' as drift;

import '../../../core/database/app_database.dart';
import '../domain/app_lock.dart';

/// Stores and checks the app lock.
class AppLockRepository {
  AppLockRepository(this._db);

  final AppDatabase _db;
  static const int _singletonId = 1;

  Stream<bool> watchEnabled() {
    return (_db.select(_db.preferences)..limit(1))
        .watchSingleOrNull()
        .map((row) => row?.pinHash != null);
  }

  Future<bool> isEnabled() async => (await _read())?.pinHash != null;

  Future<Duration> gracePeriod() async {
    final row = await _read();
    return Duration(minutes: row?.lockAfterMinutes ?? 1);
  }

  Future<void> setPin(String pin) {
    final salt = AppLockCrypto.newSalt();
    return _write(
      PreferencesCompanion(
        pinSalt: drift.Value(salt),
        pinHash: drift.Value(AppLockCrypto.hash(pin, salt)),
      ),
    );
  }

  Future<void> clearPin() {
    return _write(
      const PreferencesCompanion(
        pinSalt: drift.Value(null),
        pinHash: drift.Value(null),
      ),
    );
  }

  Future<bool> verify(String pin) async {
    final row = await _read();
    final hash = row?.pinHash;
    final salt = row?.pinSalt;
    if (hash == null || salt == null) return false;
    return AppLockCrypto.matches(pin: pin, salt: salt, expectedHash: hash);
  }

  Future<Preference?> _read() =>
      (_db.select(_db.preferences)..limit(1)).getSingleOrNull();

  /// Writes only the lock fields, leaving notification preferences and the
  /// delivery watermark alone.
  Future<void> _write(PreferencesCompanion companion) async {
    final updated = await (_db.update(
      _db.preferences,
    )..where((row) => row.id.equals(_singletonId))).write(companion);

    if (updated == 0) {
      await _db.into(_db.preferences).insert(
        companion.copyWith(id: const drift.Value(_singletonId)),
      );
    }
  }
}
