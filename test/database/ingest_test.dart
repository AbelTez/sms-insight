// Only the table types are needed here; a bare drift import would shadow
// matcher's isNull with drift's SQL isNull.
import 'package:drift/drift.dart' show Table, TableInfo;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sms_insight/core/database/app_database.dart';
import 'package:sms_insight/features/ingestion/data/drift_message_store.dart';
import 'package:sms_insight/features/ingestion/domain/ingest_message_use_case.dart';
import 'package:sms_insight/features/ingestion/domain/message_store.dart';
import 'package:sms_insight/features/messages/domain/sms_message.dart';
import 'package:sms_insight/features/packages/domain/package_model.dart';
import 'package:sms_insight/features/parsing/domain/message_source.dart';
import 'package:sms_insight/features/parsing/domain/normalization_utils.dart';
import 'package:sms_insight/features/parsing/domain/parser_result.dart';

void main() {
  late AppDatabase db;
  late IngestMessageUseCase ingest;

  setUp(() {
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    ingest = IngestMessageUseCase(store: DriftMessageStore(db));
  });

  tearDown(() => db.close());

  var counter = 0;
  SmsMessage incoming({
    String? sender,
    required String body,
    MessageSource source = MessageSource.automaticReceiver,
    DateTime? receivedAt,
  }) {
    final at = receivedAt ?? DateTime.utc(2026, 11, 23, 9, 42);
    return SmsMessage(
      id: 'msg-${counter++}',
      sender: sender,
      body: body,
      receivedAt: at,
      fingerprint: NormalizationUtils.generateFingerprint(sender, at, body),
      createdAt: at,
      source: source,
    );
  }

  const telebirrIncoming =
      'Dear Customer, You have received ETB 4,500.00 from Abebe Kebede'
      '(2519****4521) on 23/11/2026 09:42:11. Your transaction number is '
      'CKN7H2LQ9P. Your current E-Money Account balance is ETB 18,230.50.';

  const ethioBalance =
      'Dear customer, your remaining package balance is: 3.4 GB valid until '
      '2026-11-26 23:59:59; 87 MIN valid until 2026-11-28 23:59:59; 164 SMS '
      'valid until 2026-12-15 23:59:59.';

  const ethioPurchase =
      'Dear customer, you have successfully subscribed to Daily 1GB Package '
      'for 35.00 Birr on 2026-11-22 08:30:00. Package expires on '
      '2026-11-23 08:30:00.';

  Future<int> count(TableInfo<Table, dynamic> table) async {
    final rows = await db.select(table).get();
    return rows.length;
  }

  group('recording a received message', () {
    test('stores the message, the transaction and the parse attempt', () async {
      final report = await ingest(incoming(sender: '127', body: telebirrIncoming));

      expect(report.outcome, IngestOutcome.recorded);
      expect(await count(db.messages), 1);
      expect(await count(db.transactions), 1);
      expect(await count(db.parseAttempts), 1);

      final tx = await db.select(db.transactions).getSingle();
      expect(tx.amountMinor, 450000);
      expect(tx.reportedBalanceMinor, 1823050);
      expect(tx.reference, 'CKN7H2LQ9P');
      expect(tx.counterpartyPhone, '2519****4521');
      // No charge was stated, so no total may be recorded.
      expect(tx.feeMinor, isNull);
      expect(tx.totalDebitMinor, isNull);

      final message = await db.select(db.messages).getSingle();
      expect(message.source, MessageSource.automaticReceiver);
      expect(message.providerConfidence.name, 'verifiedSender');
      expect(message.body, telebirrIncoming);
    });

    test('keeps the received timestamp to the millisecond', () async {
      final at = DateTime.utc(2026, 11, 23, 9, 42, 11, 376);
      await ingest(incoming(sender: '127', body: telebirrIncoming, receivedAt: at));

      final message = await db.select(db.messages).getSingle();
      expect(message.receivedAt, at);
    });
  });

  group('deduplication', () {
    test('the same message twice records one set of rows', () async {
      final message = incoming(sender: '127', body: telebirrIncoming);

      final first = await ingest(message);
      final second = await ingest(message);

      expect(first.outcome, IngestOutcome.recorded);
      expect(second.outcome, IngestOutcome.duplicate);
      expect(await count(db.messages), 1);
      expect(await count(db.transactions), 1);
      // Not even a second parse attempt: nothing was written at all.
      expect(await count(db.parseAttempts), 1);
    });

    test('two genuinely different messages are both recorded', () async {
      await ingest(incoming(sender: '127', body: telebirrIncoming));
      await ingest(
        incoming(
          sender: '127',
          body: telebirrIncoming.replaceAll('4,500.00', '900.00'),
          receivedAt: DateTime.utc(2026, 11, 23, 10, 5),
        ),
      );

      expect(await count(db.messages), 2);
      expect(await count(db.transactions), 2);
    });
  });

  group('what may not be recorded', () {
    test('a pasted message is refused outright, leaving no trace', () async {
      final report = await ingest(
        incoming(body: telebirrIncoming, source: MessageSource.manualImport),
      );

      expect(report.outcome, IngestOutcome.refused);
      expect(await count(db.messages), 0);
      expect(await count(db.transactions), 0);
      expect(await count(db.parseAttempts), 0);
    });

    test('a shared message is refused too', () async {
      final report = await ingest(
        incoming(body: telebirrIncoming, source: MessageSource.sharedIntent),
      );

      expect(report.outcome, IngestOutcome.refused);
      expect(await count(db.messages), 0);
    });

    test('a bank-shaped message from an unknown number derives nothing', () async {
      // Arrived through the receiver, so it is kept; but the address is not a
      // provider's, so its figures must not become a transaction.
      final report = await ingest(
        incoming(
          sender: '5551234',
          body: 'Dear Customer your Account 1****6789 has been Credited with '
              'ETB 99,000.00 from Nobody on 23/11/2026 09:00. Ref FT999. Your '
              'Current Balance is ETB 99,000.00. Thank you for Banking with CBE!',
        ),
      );

      expect(report.outcome, IngestOutcome.storedOnly);
      expect(await count(db.messages), 1);
      expect(await count(db.transactions), 0);

      final message = await db.select(db.messages).getSingle();
      expect(message.providerConfidence.name, 'bodyHeuristic');
    });

    test('an unrecognised message is kept for later, with nothing derived', () async {
      final report = await ingest(
        incoming(sender: '8994', body: 'Win big with the lucky draw! Dial *8994#'),
      );

      expect(report.outcome, IngestOutcome.storedOnly);
      expect(await count(db.messages), 1);
      expect(await count(db.transactions), 0);

      final attempt = await db.select(db.parseAttempts).getSingle();
      expect(attempt.status, ParseStatus.unrecognized);
      expect(attempt.warnings, isNotEmpty);
    });
  });

  group('telecom resources', () {
    test('a multi-resource balance becomes one row per resource', () async {
      final report = await ingest(incoming(sender: 'EthioTelecom', body: ethioBalance));

      expect(report.outcome, IngestOutcome.recorded);
      expect(await count(db.packageBalances), 3);

      final balances = await db.select(db.packageBalances).get();
      // Each resource keeps its own expiry: they are separate bundles.
      expect(balances.map((b) => b.expiresAt).toSet(), hasLength(3));
    });

    test('quantities are stored to three decimals of the reported unit', () async {
      await ingest(incoming(sender: 'EthioTelecom', body: ethioBalance));

      final data = await (db.select(db.packageBalances)
            ..where((row) => row.unit.equals('GB')))
          .getSingle();

      // 3.4 GB, kept as reported rather than converted to megabytes, because
      // providers disagree on whether a gigabyte is 1000 or 1024 MB.
      expect(data.remainingThousandths, 3400);
      expect(data.unit, 'GB');
    });

    test('a balance message leaves its readings unattributed', () async {
      await ingest(incoming(sender: 'EthioTelecom', body: ethioBalance));

      // This template names no package, so there is nothing to attach the
      // readings to. Guessing a bundle would be worse than leaving them
      // loose: two bundles can share a name and differ in expiry.
      expect(await count(db.packageInstances), 0);

      final balances = await db.select(db.packageBalances).get();
      expect(balances, hasLength(3));
      expect(balances.every((b) => b.packageInstanceId == null), isTrue);
    });

    test('a purchase message does record the bundle size', () async {
      await ingest(incoming(sender: 'EthioTelecom', body: ethioPurchase));

      final instance = await db.select(db.packageInstances).getSingle();
      expect(instance.packageName, 'Daily 1GB Package');
      expect(instance.initialAmountThousandths, 1000);
      expect(instance.unit, 'GB');
      expect(instance.status, PackageStatus.active);

      final balance = await db.select(db.packageBalances).getSingle();
      expect(balance.packageInstanceId, instance.id);
    });
  });

  group('deleting data', () {
    test('removing a message removes everything derived from it', () async {
      await ingest(incoming(sender: '127', body: telebirrIncoming));
      expect(await count(db.transactions), 1);

      await db.delete(db.messages).go();

      expect(await count(db.messages), 0);
      expect(await count(db.transactions), 0);
      expect(await count(db.parseAttempts), 0);
    });
  });
}
