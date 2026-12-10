import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sms_insight/core/database/app_database.dart';
import 'package:sms_insight/features/budget/data/budget_repository.dart';
import 'package:sms_insight/features/categories/data/category_repository.dart';
import 'package:sms_insight/features/messages/data/message_repository.dart';
import 'package:sms_insight/features/notifications/data/preferences_repository.dart';
import 'package:sms_insight/features/notifications/domain/notification_preferences.dart';
import 'package:sms_insight/features/onboarding/data/user_profile_repository.dart';
import 'package:sms_insight/features/security/data/app_lock_repository.dart';

/// Upgrades from an installed database, which is the path every real user
/// takes and the one a fresh-database test never exercises.
void main() {
  /// Enough of an older schema for the upgrade steps to act on, with a
  /// message and a transaction in it so data survival can be checked.
  AppDatabase openAt(int version) {
    return AppDatabase.withExecutor(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute('''
            CREATE TABLE messages (
              id TEXT NOT NULL PRIMARY KEY,
              sender TEXT NULL,
              body TEXT NOT NULL,
              received_at INTEGER NOT NULL,
              provider TEXT NOT NULL,
              category TEXT NOT NULL,
              message_type TEXT NOT NULL,
              processing_status TEXT NOT NULL,
              source TEXT NOT NULL,
              provider_confidence TEXT NOT NULL,
              parser_version TEXT NULL,
              fingerprint TEXT NOT NULL UNIQUE,
              created_at INTEGER NOT NULL
            )
          ''');
          raw.execute('''
            CREATE TABLE transactions (
              id TEXT NOT NULL PRIMARY KEY,
              message_id TEXT NOT NULL REFERENCES messages (id),
              provider TEXT NOT NULL,
              transaction_type TEXT NOT NULL,
              amount_minor INTEGER NOT NULL,
              currency TEXT NOT NULL DEFAULT 'ETB',
              fee_minor INTEGER NULL,
              tax_minor INTEGER NULL,
              other_charges_minor INTEGER NULL,
              total_debit_minor INTEGER NULL,
              counterparty_name TEXT NULL,
              counterparty_phone TEXT NULL,
              reported_balance_minor INTEGER NULL,
              transaction_at INTEGER NULL,
              reference TEXT NULL,
              created_at INTEGER NOT NULL
            )
          ''');
          raw.execute('''
            INSERT INTO messages VALUES (
              'm1', '127', 'You have received ETB 1.00', 1795000000000,
              'telebirr', 'financial', 'moneyReceived', 'parsed',
              'automaticReceiver', 'verifiedSender', '1.0.0', 'fp-1',
              1795000000000
            )
          ''');
          raw.execute('''
            INSERT INTO transactions (
              id, message_id, provider, transaction_type, amount_minor,
              currency, created_at
            ) VALUES ('t1', 'm1', 'telebirr', 'incoming', 100, 'ETB', 1795000000000)
          ''');
          // Each version is given the shape it actually had, or the
          // migration skips a step that a real database of that vintage
          // would already have taken.
          if (version >= 2) {
            raw.execute('''
              CREATE TABLE trusted_senders (
                address TEXT NOT NULL PRIMARY KEY,
                provider TEXT NOT NULL,
                label TEXT NULL,
                created_at INTEGER NOT NULL
              )
            ''');
          }
          if (version >= 3) {
            raw.execute('''
              CREATE TABLE profiles (
                id INTEGER NOT NULL DEFAULT 1 PRIMARY KEY,
                name TEXT NOT NULL,
                primary_phone TEXT NULL,
                onboarded_at INTEGER NOT NULL
              )
            ''');
          }
          if (version >= 4) {
            raw.execute('''
              CREATE TABLE preferences (
                id INTEGER NOT NULL DEFAULT 1 PRIMARY KEY,
                transaction_alerts INTEGER NOT NULL DEFAULT 1,
                expiry_reminders INTEGER NOT NULL DEFAULT 1,
                hide_amounts_in_notifications INTEGER NOT NULL DEFAULT 1,
                quiet_hours_enabled INTEGER NOT NULL DEFAULT 0,
                quiet_hours_start_minute INTEGER NOT NULL DEFAULT 1320,
                quiet_hours_end_minute INTEGER NOT NULL DEFAULT 420,
                last_notified_at_millis INTEGER NULL
              )
            ''');
          }
          if (version >= 5) {
            raw.execute('ALTER TABLE transactions ADD COLUMN account_ref TEXT NULL');
          }
          if (version >= 6) {
            raw.execute('ALTER TABLE preferences ADD COLUMN pin_hash TEXT NULL');
            raw.execute('ALTER TABLE preferences ADD COLUMN pin_salt TEXT NULL');
            raw.execute(
              'ALTER TABLE preferences ADD COLUMN lock_after_minutes '
              'INTEGER NOT NULL DEFAULT 1',
            );
          }
          if (version >= 7) {
            raw.execute(
              "ALTER TABLE preferences ADD COLUMN theme_mode TEXT NOT NULL "
              "DEFAULT 'system'",
            );
          }

          if (version >= 8) {
            raw.execute('''
              CREATE TABLE categories (
                id TEXT NOT NULL PRIMARY KEY,
                name TEXT NOT NULL,
                kind TEXT NOT NULL,
                icon_key TEXT NOT NULL,
                color_value INTEGER NOT NULL,
                is_built_in INTEGER NOT NULL DEFAULT 0,
                sort_order INTEGER NOT NULL DEFAULT 0,
                created_at INTEGER NOT NULL
              )
            ''');
            raw.execute('''
              CREATE TABLE category_rules (
                id TEXT NOT NULL PRIMARY KEY,
                match_key TEXT NOT NULL,
                category_id TEXT NOT NULL REFERENCES categories (id),
                created_at INTEGER NOT NULL
              )
            ''');
            raw.execute(
              'CREATE UNIQUE INDEX idx_category_rules_match '
              'ON category_rules (match_key)',
            );
            raw.execute('ALTER TABLE transactions ADD COLUMN category_id TEXT NULL');
            raw.execute('ALTER TABLE transactions ADD COLUMN remark TEXT NULL');
          }

          if (version >= 9) {
            raw.execute('ALTER TABLE messages ADD COLUMN body_deleted_at INTEGER NULL');
          }

          raw.execute('PRAGMA user_version = $version');
        },
      ),
    );
  }

  for (final from in [1, 2, 3, 4, 5, 6, 7, 8, 9]) {
    test('upgrades from version $from and stays usable', () async {
      final db = openAt(from);
      addTearDown(db.close);

      // The first query forces the migration to run.
      final messages = await db.select(db.messages).get();
      expect(messages, hasLength(1), reason: 'existing data survives');

      // Each of these touches a table or column a later version added. A
      // failed migration rolls back and leaves every one of them throwing.
      await UserProfileRepository(db).save(name: 'Abel', primaryPhone: '0911');
      expect((await UserProfileRepository(db).read())!.name, 'Abel');

      await PreferencesRepository(db).save(
        const NotificationPreferences(transactionAlerts: false),
      );
      expect((await PreferencesRepository(db).read()).transactionAlerts, isFalse);

      await AppLockRepository(db).setPin('4821');
      expect(await AppLockRepository(db).verify('4821'), isTrue);

      // Added in 5, and the column every later balance query reads.
      await db.update(db.transactions).write(
        TransactionsCompanion(accountRef: const Value('5138**011')),
      );
      expect((await db.select(db.transactions).getSingle()).accountRef, '5138**011');

      // Added in 8: two new tables and two new columns, all of which the
      // categories feature reads on every launch.
      expect(await CategoryRepository(db).ensureDefaults(), greaterThan(0));
      final filed = await CategoryRepository(db).rememberRule(
        counterparty: 'Abebe Kebede',
        categoryId: 'cat_family',
      );
      expect(filed, greaterThanOrEqualTo(0));
      await db.update(db.transactions).write(
        const TransactionsCompanion(remark: Value('school fee')),
      );
      expect((await db.select(db.transactions).getSingle()).remark, 'school fee');

      // Added in 9: deleting a message keeps the row and its transaction.
      expect(await MessageRepository(db).forget(['m1']), 1);
      expect(await MessageRepository(db).watchMessages().first, isEmpty);
      expect(await db.select(db.transactions).get(), hasLength(1));

      // Added in 10: the monthly limit, which lives on the same single
      // preferences row as the lock and the notification watermark.
      await BudgetRepository(db).setLimit(3000);
      expect(await BudgetRepository(db).limit(), 3000);
      expect(await AppLockRepository(db).verify('4821'), isTrue);
    });
  }
}
