import 'package:drift/drift.dart';

/// How the user wants to be told about things.
///
/// One row. Stored rather than held in the widget, because a switch that
/// forgets its position the moment you leave the screen is worse than no
/// switch: it claims a setting the app is not honouring.
class Preferences extends Table {
  /// Always 1.
  IntColumn get id => integer().withDefault(const Constant(1))();

  BoolColumn get transactionAlerts => boolean().withDefault(const Constant(true))();

  BoolColumn get expiryReminders => boolean().withDefault(const Constant(true))();

  /// Whether a notification may show amounts and counterparties.
  ///
  /// Defaults to hiding them: a notification is readable by anyone glancing
  /// at the phone, so the private option is the one that should not need
  /// choosing.
  BoolColumn get hideAmountsInNotifications =>
      boolean().withDefault(const Constant(true))();

  BoolColumn get quietHoursEnabled => boolean().withDefault(const Constant(false))();

  /// Minutes from midnight, local time.
  IntColumn get quietHoursStartMinute =>
      integer().withDefault(const Constant(22 * 60))();
  IntColumn get quietHoursEndMinute =>
      integer().withDefault(const Constant(7 * 60))();

  /// "system", "light" or "dark". Following the system is the default,
  /// because most people set this once for the whole phone.
  TextColumn get themeMode => text().withDefault(const Constant('system'))();

  /// The app lock, if one is set.
  ///
  /// Only a hash and its salt are kept; the PIN itself is never stored, so
  /// reading this table does not reveal it.
  TextColumn get pinHash => text().nullable()();
  TextColumn get pinSalt => text().nullable()();

  /// How long the app may stay open in the background before locking again.
  IntColumn get lockAfterMinutes => integer().withDefault(const Constant(1))();

  /// What the user decided they want to keep the month's spending under,
  /// in minor units. Null means they have not set one, which the app must
  /// treat as "no opinion" rather than as a limit of zero.
  IntColumn get monthlyLimitMinor => integer().nullable()();

  /// The newest alert already announced, as epoch milliseconds.
  ///
  /// Without it a restart would re-notify everything in the table, which is
  /// how an app ends up buzzing twenty times after being reopened.
  IntColumn get lastNotifiedAtMillis => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
