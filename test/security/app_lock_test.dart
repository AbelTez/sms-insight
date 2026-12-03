import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sms_insight/core/database/app_database.dart';
import 'package:sms_insight/features/notifications/data/preferences_repository.dart';
import 'package:sms_insight/features/notifications/domain/notification_preferences.dart';
import 'package:sms_insight/features/security/data/app_lock_repository.dart';
import 'package:sms_insight/features/security/domain/app_lock.dart';

void main() {
  late AppDatabase db;
  late AppLockRepository lock;

  setUp(() {
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    lock = AppLockRepository(db);
  });

  tearDown(() => db.close());

  group('storing a PIN', () {
    test('is off until one is set', () async {
      expect(await lock.isEnabled(), isFalse);
      expect(await lock.verify('1234'), isFalse);
    });

    test('accepts the right PIN and refuses the wrong one', () async {
      await lock.setPin('4821');

      expect(await lock.isEnabled(), isTrue);
      expect(await lock.verify('4821'), isTrue);
      expect(await lock.verify('4822'), isFalse);
      expect(await lock.verify(''), isFalse);
    });

    test('never stores the PIN itself', () async {
      await lock.setPin('4821');

      final row = await db.select(db.preferences).getSingle();
      // Only a salted hash is kept, so reading the table does not reveal it.
      expect(row.pinHash, isNotNull);
      expect(row.pinHash, isNot(contains('4821')));
      expect(row.pinSalt, isNotNull);
    });

    test('two people choosing the same PIN store different values', () async {
      await lock.setPin('1234');
      final first = (await db.select(db.preferences).getSingle()).pinHash;

      await lock.setPin('1234');
      final second = (await db.select(db.preferences).getSingle()).pinHash;

      // The salt differs, so identical PINs are not recognisable as such.
      expect(first, isNot(second));
    });

    test('turning it off forgets the PIN', () async {
      await lock.setPin('4821');
      await lock.clearPin();

      expect(await lock.isEnabled(), isFalse);
      expect(await lock.verify('4821'), isFalse);
    });
  });

  group('living alongside other settings', () {
    test('setting a PIN leaves notification preferences alone', () async {
      final preferences = PreferencesRepository(db);
      await preferences.save(
        const NotificationPreferences(transactionAlerts: false, hideAmounts: false),
      );

      await lock.setPin('4821');

      final back = await preferences.read();
      expect(back.transactionAlerts, isFalse);
      expect(back.hideAmounts, isFalse);
    });

    test('changing preferences does not unset the PIN', () async {
      await lock.setPin('4821');
      await PreferencesRepository(db).save(const NotificationPreferences());

      expect(await lock.isEnabled(), isTrue);
      expect(await lock.verify('4821'), isTrue);
    });
  });

  group('hashing', () {
    test('matches only the right PIN', () {
      const salt = 'a-salt';
      final hash = AppLockCrypto.hash('4821', salt);

      expect(
        AppLockCrypto.matches(pin: '4821', salt: salt, expectedHash: hash),
        isTrue,
      );
      expect(
        AppLockCrypto.matches(pin: '4820', salt: salt, expectedHash: hash),
        isFalse,
      );
    });

    test('the same PIN under a different salt does not match', () {
      final hash = AppLockCrypto.hash('4821', 'one-salt');
      expect(
        AppLockCrypto.matches(pin: '4821', salt: 'other-salt', expectedHash: hash),
        isFalse,
      );
    });
  });
}
