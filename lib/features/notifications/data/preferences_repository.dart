import 'package:drift/drift.dart' as drift;
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../../../core/database/app_database.dart';
import '../domain/notification_preferences.dart';

/// Reads and writes the one preferences row.
class PreferencesRepository {
  PreferencesRepository(this._db);

  final AppDatabase _db;

  /// Emits defaults until the user changes something, so a fresh install
  /// behaves like a configured one rather than waiting for a write.
  Stream<NotificationPreferences> watch() {
    return (_db.select(_db.preferences)..limit(1)).watchSingleOrNull().map(_toDomain);
  }

  Future<NotificationPreferences> read() async {
    final row = await (_db.select(_db.preferences)..limit(1)).getSingleOrNull();
    return _toDomain(row);
  }

  /// Whether the app follows the system, or is pinned light or dark.
  Stream<ThemeMode> watchThemeMode() {
    return (_db.select(_db.preferences)..limit(1))
        .watchSingleOrNull()
        .map((row) => _toThemeMode(row?.themeMode));
  }

  Future<void> setThemeMode(ThemeMode mode) {
    return _write(PreferencesCompanion(themeMode: drift.Value(mode.name)));
  }

  static ThemeMode _toThemeMode(String? stored) {
    return switch (stored) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  /// The newest alert already announced.
  Future<DateTime?> lastNotifiedAt() async {
    final row = await (_db.select(_db.preferences)..limit(1)).getSingleOrNull();
    final millis = row?.lastNotifiedAtMillis;
    return millis == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true);
  }

  Future<void> markNotifiedUpTo(DateTime at) {
    return _write(
      PreferencesCompanion(
        lastNotifiedAtMillis: drift.Value(at.toUtc().millisecondsSinceEpoch),
      ),
    );
  }

  Future<void> save(NotificationPreferences preferences) {
    return _write(
      PreferencesCompanion(
        transactionAlerts: drift.Value(preferences.transactionAlerts),
        expiryReminders: drift.Value(preferences.expiryReminders),
        hideAmountsInNotifications: drift.Value(preferences.hideAmounts),
        quietHoursEnabled: drift.Value(preferences.quietHoursEnabled),
        quietHoursStartMinute: drift.Value(preferences.quietHoursStartMinute),
        quietHoursEndMinute: drift.Value(preferences.quietHoursEndMinute),
      ),
    );
  }

  /// Writes only the fields given.
  ///
  /// Update first, insert only when the row is absent. An upsert here would
  /// rewrite the whole row, and the two writers of this table touch
  /// different halves of it: saving preferences would wipe the notification
  /// watermark, and the app would re-announce everything.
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

  static const int _singletonId = 1;

  static NotificationPreferences _toDomain(Preference? row) {
    if (row == null) return const NotificationPreferences();
    return NotificationPreferences(
      transactionAlerts: row.transactionAlerts,
      expiryReminders: row.expiryReminders,
      hideAmounts: row.hideAmountsInNotifications,
      quietHoursEnabled: row.quietHoursEnabled,
      quietHoursStartMinute: row.quietHoursStartMinute,
      quietHoursEndMinute: row.quietHoursEndMinute,
    );
  }
}
