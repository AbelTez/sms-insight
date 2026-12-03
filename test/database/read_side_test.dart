import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sms_insight/core/database/app_database.dart';
import 'package:sms_insight/core/state/app_providers.dart';
import 'package:sms_insight/features/alerts/data/alert_repository.dart';
import 'package:sms_insight/features/alerts/presentation/models/alert_view.dart';
import 'package:sms_insight/features/ingestion/data/drift_message_store.dart';
import 'package:sms_insight/features/ingestion/domain/ingest_message_use_case.dart';
import 'package:sms_insight/features/messages/data/message_repository.dart';
import 'package:sms_insight/features/messages/domain/sms_message.dart';
import 'package:sms_insight/features/messages/presentation/models/message_view.dart';
import 'package:sms_insight/features/packages/data/package_repository.dart';
import 'package:sms_insight/features/packages/presentation/models/resource_view.dart';
import 'package:sms_insight/features/parsing/domain/message_source.dart';
import 'package:sms_insight/features/parsing/domain/normalization_utils.dart';
import 'package:sms_insight/features/settings/data/data_management_repository.dart';
import 'package:sms_insight/features/transactions/data/transaction_repository.dart';
import 'package:sms_insight/features/transactions/presentation/models/transaction_view.dart';

void main() {
  late AppDatabase db;
  late IngestMessageUseCase ingest;
  late TransactionRepository transactions;
  late PackageRepository packages;
  late AlertRepository alerts;
  late MessageRepository messages;

  setUp(() {
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    ingest = IngestMessageUseCase(store: DriftMessageStore(db));
    transactions = TransactionRepository(db);
    packages = PackageRepository(db);
    alerts = AlertRepository(db);
    messages = MessageRepository(db);
  });

  tearDown(() => db.close());

  var counter = 0;
  Future<void> receive(String sender, String body, {DateTime? at}) async {
    // Incremented unconditionally: when `at` is supplied the fallback is not
    // evaluated, so folding the increment into it would reuse the last id.
    final index = counter++;
    final receivedAt =
        at ?? DateTime.utc(2026, 11, 23, 9, 42).add(Duration(minutes: index));
    await ingest(
      SmsMessage(
        id: 'msg-$index',
        sender: sender,
        body: body,
        receivedAt: receivedAt,
        fingerprint: NormalizationUtils.generateFingerprint(sender, receivedAt, body),
        createdAt: receivedAt,
        source: MessageSource.automaticReceiver,
      ),
    );
  }

  const received4500 =
      'Dear Customer, You have received ETB 4,500.00 from Abebe Kebede'
      '(2519****4521) on 23/11/2026 09:42:11. Your transaction number is '
      'CKN7H2LQ9P. Your current E-Money Account balance is ETB 18,230.50.';

  const sent1200 =
      'Dear Customer, You have transferred ETB 1,200.00 to Selam Tesfaye '
      '(2519****7788) on 23/11/2026 08:15:02. Your transaction number is '
      'CKN6Y1PL3A. The service fee is ETB 5.00 and 15% VAT on the service fee '
      'is ETB 0.75. Your current E-Money Account balance is ETB 13,730.50.';

  const cbePayment =
      'Dear Customer, you have paid ETB 865.40 to Shoa Supermarket on '
      '22/11/2026 13:20. Ref FT26327P0QZ4. Your Current Balance is ETB '
      '44,462.50. Thank you for Banking with CBE!';

  /// The fixtures' bundles are valid until late November 2026, and lapsed
  /// bundles are no longer listed. Reading them against a fixed clock keeps
  /// these tests about grouping and history rather than about today's date.
  final fixtureNow = DateTime.utc(2026, 11, 23, 12);

  String ethioBalance(String data) =>
      'Dear customer, your remaining package balance is: $data GB valid until '
      '2026-11-26 23:59:59; 87 MIN valid until 2026-11-28 23:59:59; 164 SMS '
      'valid until 2026-12-15 23:59:59.';

  group('transactions', () {
    test('maps stored rows to what the screens show', () async {
      await receive('127', received4500);

      final page = await transactions.watchTransactions().first;
      final tx = page.transactions.single;

      expect(tx.kind, TxKind.received);
      expect(tx.amount, 4500.0);
      expect(tx.provider, 'Telebirr');
      expect(tx.counterparty, 'Abebe Kebede');
      expect(tx.counterpartyPhone, '2519****4521');
      expect(tx.reportedBalance, 18230.50);
      expect(tx.parseState, ParseState.parsed);
      // The original wording travels with the row, so the detail screen can
      // show it without another query.
      expect(tx.rawSms, received4500);
      expect(page.unclassifiedCount, 0);
    });

    test('newest first', () async {
      await receive('127', received4500);
      await receive('127', sent1200);
      await receive('CBE', cbePayment);

      final page = await transactions.watchTransactions().first;
      final dates = page.transactions.map((t) => t.occurredAt).toList();
      expect(dates, [
        ...dates.toList()..sort((a, b) => b.compareTo(a)),
      ]);
      expect(page.transactions.first.amount, 4500.0);
    });

    test('filters by type', () async {
      await receive('127', received4500);
      await receive('127', sent1200);

      final sent = await transactions.watchTransactions(const TransactionQuery(kind: TxKind.sent)).first;
      expect(sent.transactions.single.amount, 1200.0);

      final payments = await transactions.watchTransactions(const TransactionQuery(kind: TxKind.payment)).first;
      expect(payments.transactions, isEmpty);
    });

    test('searches counterparty and reference, ignoring case', () async {
      await receive('127', received4500);
      await receive('CBE', cbePayment);

      final byName = await transactions.watchTransactions(const TransactionQuery(search: 'shoa')).first;
      expect(byName.transactions.single.counterparty, 'Shoa Supermarket');

      final byRef = await transactions.watchTransactions(const TransactionQuery(search: 'ckn7h2')).first;
      expect(byRef.transactions.single.reference, 'CKN7H2LQ9P');

      final nothing = await transactions.watchTransactions(const TransactionQuery(search: 'zzz')).first;
      expect(nothing.transactions, isEmpty);
    });

    test('reports the latest stated balance, with who stated it', () async {
      await receive('127', received4500);
      await receive('CBE', cbePayment, at: DateTime.utc(2026, 11, 23, 14));

      final balance = await transactions.watchLatestReportedBalance().first;
      expect(balance!.amount, 44462.50);
      expect(balance.provider, 'CBE');
    });

    test('has no balance to report before any message states one', () async {
      expect(await transactions.watchLatestReportedBalance().first, isNull);
    });
  });

  group('account balances', () {
    const dashenCredit =
        "Dear Customer, your account '5138**011' is credited with ETB 1.00 "
        'from Sample Person on 28/11/2026 at 05:11:27 PM. Your current '
        'balance is ETB 102.59. Dashen Bank - Always one step ahead!';

    const enatCredit =
        'Dear Customer, Your account 0021**27113001 has been credited with '
        '7,500.00 ETB. Your current balance is 15,090.66 ETB. '
        '2026-11-10  10:47:09 Man Ende Enat!';

    test('reports one balance per account, not one per bank', () async {
      await receive('Dashen', dashenCredit);
      await receive('Enat', enatCredit);
      await receive('127', received4500);

      final balances = await transactions.watchAccountBalances().first;

      expect(balances, hasLength(3));
      expect(
        balances.map((b) => b.label),
        containsAll([
          'Dashen Bank · 5138**011',
          'Enat Bank · 0021**27113001',
          'Telebirr',
        ]),
      );
    });

    test('two accounts at one bank stay apart', () async {
      await receive('Dashen', dashenCredit);
      await receive(
        'Dashen',
        dashenCredit.replaceAll('5138**011', '5138**022').replaceAll('102.59', '900.00'),
      );

      final balances = await transactions.watchAccountBalances().first;

      // A single figure per bank would flip between the two depending on
      // which message arrived last.
      expect(balances, hasLength(2));
      expect(
        balances.map((b) => b.amount).toSet(),
        {102.59, 900.00},
      );
    });

    test('keeps the newest figure for an account', () async {
      await receive('Dashen', dashenCredit);
      await receive(
        'Dashen',
        dashenCredit.replaceAll('102.59', '250.00'),
        at: DateTime.utc(2026, 11, 29, 12),
      );

      final balances = await transactions.watchAccountBalances().first;
      expect(balances.single.amount, 250.00);
    });

    test('an account that never reported a balance is not listed', () async {
      await receive('8994', 'Win big with the lucky draw! Dial *8994#');
      expect(await transactions.watchAccountBalances().first, isEmpty);
    });
  });

  group('resources', () {
    test('one entry per bundle, soonest expiry first', () async {
      await receive('EthioTelecom', ethioBalance('3.4'));

      final page = await packages.watchResources(now: fixtureNow).first;
      expect(page.resources.map((r) => r.kind), [
        ResourceKind.internet,
        ResourceKind.voice,
        ResourceKind.sms,
      ]);
      expect(page.resources.first.remaining, 3.4);
      expect(page.resources.first.unit, 'GB');
    });

    test('a balance message reports no bundle size', () async {
      await receive('EthioTelecom', ethioBalance('3.4'));

      final page = await packages.watchResources(now: fixtureNow).first;
      expect(page.resources.every((r) => r.total == null), isTrue);
      expect(page.resources.first.fraction, isNull);
    });

    test('later readings of the same bundle accumulate as history', () async {
      await receive('EthioTelecom', ethioBalance('3.4'));
      await receive(
        'EthioTelecom',
        ethioBalance('2.1'),
        at: DateTime.utc(2026, 11, 23, 18),
      );

      final page = await packages.watchResources(now: fixtureNow).first;
      final internet = page.resources.firstWhere((r) => r.kind == ResourceKind.internet);

      // The newest reading is current; the older one survives as history.
      expect(internet.remaining, 2.1);
      expect(internet.history.map((h) => h.remaining), [2.1, 3.4]);
    });

    test('a purchase gives the bundle its size, so a fraction exists', () async {
      await receive(
        'EthioTelecom',
        'Dear customer, you have successfully subscribed to Daily 1GB Package '
        'for 35.00 Birr on 2026-11-22 08:30:00. Package expires on '
        '2026-11-23 08:30:00.',
      );

      // This bundle expires on the 23rd at 08:30, so it is read on the 22nd
      // rather than against the shared clock, which is later than that.
      final resource = (await packages
              .watchResources(now: DateTime.utc(2026, 11, 22, 12))
              .first)
          .resources
          .single;
      expect(resource.name, 'Daily 1GB Package');
      expect(resource.total, 1.0);
      expect(resource.fraction, 1.0);
    });
  });

  group('alerts', () {
    test('a security message becomes a critical alert, and can be read', () async {
      await receive('127', 'Your verification code is 456789. Do not share your OTP.');

      expect(await alerts.watchUnreadCount().first, 1);

      final alert = (await alerts.watchAlerts().first).single;
      expect(alert.severity, AlertSeverity.critical);
      expect(alert.isRead, isFalse);

      await alerts.setRead(alert.id, isRead: true);
      expect(await alerts.watchUnreadCount().first, 0);
      expect((await alerts.watchAlerts(unreadOnly: true).first), isEmpty);
    });

    test('marking all read clears the count', () async {
      await receive('127', 'Your verification code is 111111. Do not share your OTP.');
      await receive('127', 'Your verification code is 222222. Do not share your OTP.');

      expect(await alerts.watchUnreadCount().first, 2);
      await alerts.markAllRead();
      expect(await alerts.watchUnreadCount().first, 0);
    });
  });

  group('message archive', () {
    test('keeps unrecognised messages and labels them', () async {
      await receive('127', received4500);
      await receive('8994', 'Win big with the lucky draw! Dial *8994#');

      final all = await messages.watchMessages().first;
      expect(all, hasLength(2));

      final unrecognized = await messages.watchMessages(recognizedOnly: false).first;
      expect(unrecognized.single.state, MessageParseState.unrecognized);
      expect(unrecognized.single.provider, 'Unknown');

      final recognized = await messages.watchMessages(recognizedOnly: true).first;
      expect(recognized.single.state, MessageParseState.parsed);
      expect(recognized.single.category, 'Transaction');
      expect(recognized.single.sender, '127');
    });

    test('labels a package message as such', () async {
      await receive('EthioTelecom', ethioBalance('3.4'));

      final message = (await messages.watchMessages().first).single;
      expect(message.category, 'Package');
      expect(message.provider, 'Ethio Telecom');
    });
  });

  group('clearing local data', () {
    test('removes every trace', () async {
      await receive('127', received4500);
      await receive('EthioTelecom', ethioBalance('3.4'));
      await receive('127', 'Your verification code is 456789. Do not share your OTP.');

      final repository = DataManagementRepository(db);
      final before = await repository.summarise();
      expect(before.isEmpty, isFalse);

      await repository.clearAllLocalData();

      final after = await repository.summarise();
      expect(after.isEmpty, isTrue);
      expect((await transactions.watchTransactions().first).transactions, isEmpty);
      expect((await packages.watchResources(now: fixtureNow).first).resources, isEmpty);
      expect(await alerts.watchUnreadCount().first, 0);
      expect(await messages.watchMessages().first, isEmpty);
    });
  });
}
