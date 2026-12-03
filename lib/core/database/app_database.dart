import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

// Imported for the generated part file, which resolves types against this
// library rather than against the table definitions.
import '../../features/alerts/domain/alert_model.dart';
import '../../features/packages/domain/package_model.dart';
import '../../features/parsing/domain/message_source.dart';
import '../../features/parsing/domain/parser_result.dart';
import '../../features/parsing/domain/provider_directory.dart';
import '../../features/transactions/domain/transaction_model.dart';
import 'converters.dart';

import 'tables/alert_tables.dart';
import 'tables/message_tables.dart';
import 'tables/package_tables.dart';
import 'tables/preference_tables.dart';
import 'tables/profile_tables.dart';
import 'tables/sender_tables.dart';
import 'tables/transaction_tables.dart';

export 'tables/alert_tables.dart';
export 'tables/message_tables.dart';
export 'tables/package_tables.dart';
export 'tables/preference_tables.dart';
export 'tables/profile_tables.dart';
export 'tables/sender_tables.dart';
export 'tables/transaction_tables.dart';

part 'app_database.g.dart';

/// The local database. Everything the app knows lives here, on the device.
@DriftDatabase(
  tables: [
    Messages,
    Transactions,
    PackageInstances,
    PackageBalances,
    Alerts,
    ParseAttempts,
    TrustedSenders,
    Profiles,
    Preferences,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Opens the on-device database.
  AppDatabase() : super(driftDatabase(name: 'sms_insight'));

  /// For tests, which pass an in-memory executor.
  AppDatabase.withExecutor(super.executor);

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      // 2 adds user-managed trusted senders. Existing rows are untouched:
      // nothing about stored messages changes, only which future senders
      // count as verified.
      if (from < 2) {
        await m.createTable(trustedSenders);
      }
      // 3 adds the user's profile. An existing install has none, so it is
      // asked for once, on the next launch.
      if (from < 3) {
        await m.createTable(profiles);
      }
      // 4 adds notification preferences. Defaults apply to existing
      // installs, so nobody is opted into something they did not choose.
      if (from < 4) {
        await m.createTable(preferences);
      }
      // 5 records which account a transaction moved, so balances can be
      // reported per account rather than as one figure per provider.
      if (from < 5) {
        await m.addColumn(transactions, transactions.accountRef);
      }
      // 6 adds the app lock. Nobody is locked out by the upgrade: with no
      // PIN set, the lock is simply off.
      if (from < 6) {
        await m.addColumn(preferences, preferences.pinHash);
        await m.addColumn(preferences, preferences.pinSalt);
        await m.addColumn(preferences, preferences.lockAfterMinutes);
      }
      // 7 remembers a light or dark preference. Existing installs follow the
      // system, which is what they were effectively doing.
      if (from < 7) {
        await m.addColumn(preferences, preferences.themeMode);
      }
    },
    beforeOpen: (details) async {
      // Off by default in SQLite, and the derived tables rely on it: deleting
      // a message must take its transactions, balances and alerts with it, or
      // "delete my data" would leave the figures behind.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
