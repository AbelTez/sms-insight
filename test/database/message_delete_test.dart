import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sms_insight/core/database/app_database.dart';
import 'package:sms_insight/features/ingestion/data/drift_message_store.dart';
import 'package:sms_insight/features/ingestion/domain/ingest_message_use_case.dart';
import 'package:sms_insight/features/messages/data/message_repository.dart';
import 'package:sms_insight/features/messages/domain/sms_message.dart';
import 'package:sms_insight/features/parsing/domain/message_source.dart';
import 'package:sms_insight/features/parsing/domain/normalization_utils.dart';
import 'package:sms_insight/features/transactions/data/transaction_repository.dart';

/// Clearing out the archive must not clear out the history. The figures were
/// read from these messages, but they are not the same thing.
void main() {
  late AppDatabase db;
  late MessageRepository messages;
  late TransactionRepository transactions;
  late IngestMessageUseCase ingest;
  var counter = 0;

  setUp(() {
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    messages = MessageRepository(db);
    transactions = TransactionRepository(db);
    ingest = IngestMessageUseCase(store: DriftMessageStore(db));
    counter = 0;
  });

  tearDown(() => db.close());

  Future<String> receive(String body, {String sender = '127'}) async {
    final index = counter++;
    final at = DateTime.utc(2026, 11, 23, 9, 42).add(Duration(minutes: index));
    final id = 'msg-$index';
    await ingest(
      SmsMessage(
        id: id,
        sender: sender,
        body: body,
        receivedAt: at,
        fingerprint: NormalizationUtils.generateFingerprint(sender, at, body),
        createdAt: at,
        source: MessageSource.automaticReceiver,
      ),
    );
    return id;
  }

  String received(String amount) =>
      'Dear Customer, You have received ETB $amount from Abebe Kebede'
      '(2519****4521) on 23/11/2026 09:42:11. Your transaction number is '
      'CKN7H2LQ9P$counter. Your current E-Money Account balance is ETB 1.00.';

  group('deleting a message', () {
    test('takes it out of the archive', () async {
      final id = await receive(received('4,500.00'));
      await receive(received('1,200.00'));

      expect(await messages.watchMessages().first, hasLength(2));

      final removed = await messages.forget([id]);

      expect(removed, 1);
      expect(await messages.watchMessages().first, hasLength(1));
    });

    test('leaves the transaction in the history', () async {
      final id = await receive(received('4,500.00'));

      await messages.forget([id]);

      final page = await transactions.watchTransactions().first;
      expect(page.transactions, hasLength(1));
      expect(page.transactions.single.amount, 4500);
    });

    test('leaves the totals alone', () async {
      final id = await receive(received('4,500.00'));

      final before = await transactions.watchMoneyFlow(DateTime.utc(2026)).first;
      await messages.forget([id]);
      final after = await transactions.watchMoneyFlow(DateTime.utc(2026)).first;

      expect(after.received, before.received);
      expect(after.transactionCount, before.transactionCount);
    });

    test('returns the space the text took', () async {
      final id = await receive(received('4,500.00'));

      final before = await messages.measure();
      expect(before.bodyBytes, greaterThan(100));

      await messages.forget([id]);

      final after = await messages.measure();
      expect(after.bodyBytes, 0);
      expect(after.messageCount, 0);
    });

    test('empties the body rather than dropping the row', () async {
      final id = await receive(received('4,500.00'));

      await messages.forget([id]);

      // The row is what stops the same SMS being imported again, and what
      // the transaction is anchored to.
      final row = await (db.select(db.messages)
            ..where((m) => m.id.equals(id)))
          .getSingle();
      expect(row.body, isEmpty);
      expect(row.bodyDeletedAt, isNotNull);
      expect(row.fingerprint, isNotEmpty);
    });

    test('is not undone by the same message arriving again', () async {
      final at = DateTime.utc(2026, 11, 23, 9, 42);
      const body = 'Dear Customer, You have received ETB 4,500.00 from Abebe '
          'Kebede(2519****4521). Your transaction number is CKN7H2LQ9P.';
      final fingerprint = NormalizationUtils.generateFingerprint('127', at, body);

      await ingest(
        SmsMessage(
          id: 'first',
          sender: '127',
          body: body,
          receivedAt: at,
          fingerprint: fingerprint,
          createdAt: at,
          source: MessageSource.automaticReceiver,
        ),
      );
      await messages.forget(['first']);

      // The staging queue handing over the same SMS a second time.
      await ingest(
        SmsMessage(
          id: 'second',
          sender: '127',
          body: body,
          receivedAt: at,
          fingerprint: fingerprint,
          createdAt: at,
          source: MessageSource.automaticReceiver,
        ),
      );

      expect(await messages.watchMessages().first, isEmpty);
      expect(await db.select(db.messages).get(), hasLength(1));
    });
  });

  group('deleting several', () {
    test('removes exactly the ones chosen', () async {
      final first = await receive(received('100.00'));
      await receive(received('200.00'));
      final third = await receive(received('300.00'));

      final removed = await messages.forget([first, third]);

      expect(removed, 2);
      final kept = await messages.watchMessages().first;
      expect(kept, hasLength(1));
      expect(kept.single.body, contains('200.00'));
    });

    test('deleting the same message twice changes nothing', () async {
      final id = await receive(received('4,500.00'));

      expect(await messages.forget([id]), 1);
      expect(await messages.forget([id]), 0);
    });

    test('deleting nothing is safe', () async {
      expect(await messages.forget(const []), 0);
    });

    test('every transaction survives a full clear-out', () async {
      await receive(received('100.00'));
      await receive(received('200.00'));
      await receive(received('300.00'));

      final all = (await db.select(db.messages).get()).map((m) => m.id);
      await messages.forget(all);

      expect(await messages.watchMessages().first, isEmpty);
      final page = await transactions.watchTransactions().first;
      expect(page.transactions, hasLength(3));
    });
  });
}
