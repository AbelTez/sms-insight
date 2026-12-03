import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sms_insight/core/database/app_database.dart';
import 'package:sms_insight/core/state/app_providers.dart';
import 'package:sms_insight/features/ingestion/data/drift_message_store.dart';
import 'package:sms_insight/features/ingestion/domain/ingest_message_use_case.dart';
import 'package:sms_insight/features/messages/domain/sms_message.dart';
import 'package:sms_insight/features/parsing/domain/message_source.dart';
import 'package:sms_insight/features/parsing/domain/normalization_utils.dart';
import 'package:sms_insight/features/parsing/domain/parser_result.dart';
import 'package:sms_insight/features/transactions/data/transaction_repository.dart';

void main() {
  late AppDatabase db;
  late TransactionRepository transactions;
  late IngestMessageUseCase ingest;

  setUp(() {
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    transactions = TransactionRepository(db);
    ingest = IngestMessageUseCase(store: DriftMessageStore(db));
  });

  tearDown(() => db.close());

  var index = 0;
  Future<void> receive(String sender, String body, {required DateTime at}) {
    index++;
    return ingest(
      SmsMessage(
        id: 'm-$index',
        sender: sender,
        body: body,
        receivedAt: at,
        fingerprint: NormalizationUtils.generateFingerprint(sender, at, body),
        createdAt: at,
        source: MessageSource.automaticReceiver,
      ),
    );
  }

  String telebirrSent(String amount, String on) =>
      'Dear Customer, You have transferred ETB $amount to Sample Person '
      '(2519****0000) on $on. Your transaction number is DK${index}A. The '
      'service fee is ETB 0.87 and 15% VAT on the service fee is ETB 0.13. '
      'Your current E-Money Account balance is ETB 100.00.';

  String cbePaid(String amount, String on) =>
      'Dear Customer, you have paid ETB $amount to Sample Shop on $on. Ref '
      'FT2632${index}XX. Your Current Balance is ETB 44,462.50. Thank you for '
      'Banking with CBE!';

  Future<void> seed() async {
    await receive('127', telebirrSent('100.00', '05/11/2026 10:00:00'),
        at: DateTime.utc(2026, 11, 5, 10));
    await receive('127', telebirrSent('5000.00', '15/11/2026 10:00:00'),
        at: DateTime.utc(2026, 11, 15, 10));
    await receive('CBE', cbePaid('250.00', '20/11/2026 10:00'),
        at: DateTime.utc(2026, 11, 20, 10));
  }

  test('no filters returns everything', () async {
    await seed();
    final page = await transactions.watchTransactions().first;
    expect(page.transactions, hasLength(3));
  });

  test('filters by provider', () async {
    await seed();
    final page = await transactions
        .watchTransactions(const TransactionQuery(provider: ProviderType.cbe))
        .first;

    expect(page.transactions, hasLength(1));
    expect(page.transactions.single.provider, 'CBE');
  });

  test('filters by amount range', () async {
    await seed();
    final page = await transactions
        .watchTransactions(const TransactionQuery(minAmount: 200, maxAmount: 1000))
        .first;

    expect(page.transactions.map((t) => t.amount), [250.0]);
  });

  test('filters by date range, inclusive of both ends', () async {
    await seed();
    final page = await transactions
        .watchTransactions(
          TransactionQuery(
            from: DateTime(2026, 11, 15),
            to: DateTime(2026, 11, 20, 23, 59, 59),
          ),
        )
        .first;

    expect(page.transactions, hasLength(2));
  });

  test('filters combine rather than replace each other', () async {
    await seed();
    final page = await transactions
        .watchTransactions(
          TransactionQuery(
            provider: ProviderType.telebirr,
            minAmount: 1000,
            from: DateTime(2026, 11, 1),
          ),
        )
        .first;

    expect(page.transactions.map((t) => t.amount), [5000.0]);
  });

  test('a filter that matches nothing returns nothing, not everything', () async {
    await seed();
    final page = await transactions
        .watchTransactions(const TransactionQuery(minAmount: 99999))
        .first;

    expect(page.transactions, isEmpty);
  });

  test('counts how many filters are narrowing the list', () {
    const query = TransactionQuery(
      provider: ProviderType.cbe,
      minAmount: 10,
    );
    expect(query.activeCount, 2);
    expect(query.isUnfiltered, isFalse);
    expect(const TransactionQuery().isUnfiltered, isTrue);
  });
}
