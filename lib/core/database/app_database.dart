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
  /// Opens the on-device database, on a background isolate so that neither a
  /// query nor a write can stall a frame.
  ///
  /// Write-ahead logging is worth asking for: SQLite's default journal takes
  /// an exclusive lock for the length of every write, and the app writes
  /// whenever a message arrives, including several at once after the staging
  /// queue is drained. Under the default journal those writes block the reads
  /// behind them, which is exactly when the screens are rebuilding.
  AppDatabase()
    : super(
        driftDatabase(
          name: 'sms_insight',
          native: DriftNativeOptions(
            setup: (db) => db.execute('PRAGMA journal_mode = WAL;'),
          ),
        ),
      );

  /// For tests, which pass an in-memory executor.
  AppDatabase.withExecutor(super.executor);

  /// Adds a column only when the table does not already have it.
  ///
  /// Guards against the case above: a freshly created table arrives with
  /// later columns already present, and a blind ALTER TABLE then fails.
  Future<void> _addColumnIfMissing(
    Migrator m,
    TableInfo<Table, dynamic> table,
    GeneratedColumn<Object> column,
  ) async {
    final existing = await customSelect(
      'PRAGMA table_info(${table.actualTableName})',
    ).get();

    final present = existing.any(
      (row) => row.data['name'] == column.name,
    );
    if (present) return;

    await m.addColumn(table, column);
  }

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      // A table created during this same run is built from the current
      // definition, so it already has every column added in later versions.
      // Adding one again raises "duplicate column name" and takes the whole
      // migration down with it, which is how an upgrade from below 4 ended
      // up leaving the database unusable. Each step therefore asks what is
      // actually there rather than assuming what a version number implies.
      if (from < 2) {
        await m.createTable(trustedSenders);
      }
      if (from < 3) {
        await m.createTable(profiles);
      }
      if (from < 4) {
        await m.createTable(preferences);
      }
      if (from < 5) {
        await _addColumnIfMissing(m, transactions, transactions.accountRef);
      }
      if (from < 6) {
        await _addColumnIfMissing(m, preferences, preferences.pinHash);
        await _addColumnIfMissing(m, preferences, preferences.pinSalt);
        await _addColumnIfMissing(m, preferences, preferences.lockAfterMinutes);
      }
      if (from < 7) {
        await _addColumnIfMissing(m, preferences, preferences.themeMode);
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
