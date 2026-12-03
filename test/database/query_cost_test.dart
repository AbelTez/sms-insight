import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sms_insight/core/database/app_database.dart';
import 'package:sms_insight/features/insights/data/insights_repository.dart';
import 'package:sms_insight/features/messages/data/message_repository.dart';
import 'package:sms_insight/features/parsing/domain/message_source.dart';
import 'package:sms_insight/features/parsing/domain/parser_result.dart';
import 'package:sms_insight/features/parsing/domain/provider_directory.dart';
import 'package:sms_insight/features/transactions/domain/transaction_model.dart';
import 'package:sms_insight/features/transactions/data/transaction_repository.dart';

/// The screens must not get slower as history grows. These seed far more
/// rows than a real phone accumulates in a year and assert that what each
/// screen reads stays bounded.
void main() {
  late AppDatabase db;
  late TransactionRepository transactions;

  setUp(() {
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    transactions = TransactionRepository(db);
  });

  tearDown(() => db.close());

  /// Written straight to the tables: this is about query cost, not parsing.
  Future<void> seed(int count) async {
    await db.batch((batch) {
      for (var i = 0; i < count; i++) {
        // Spaced by the hour so the rows span several months; by the
        // minute they would all land in January and a month filter would
        // look effective while doing nothing.
        final at = DateTime.utc(2026, 1, 1).add(Duration(hours: i));
        batch.insert(
          db.messages,
          MessagesCompanion.insert(
            id: 'm$i',
            body: 'A message body of roughly realistic length, number $i.',
            receivedAt: at,
            provider: ProviderType.telebirr,
            category: MessageCategory.financial,
            messageType: MessageType.moneyReceived,
            processingStatus: ParseStatus.parsed,
            source: MessageSource.automaticReceiver,
            providerConfidence: ProviderConfidence.verifiedSender,
            fingerprint: 'fp$i',
            createdAt: at,
          ),
        );
        batch.insert(
          db.transactions,
          TransactionsCompanion.insert(
            id: 't$i',
            messageId: 'm$i',
            provider: ProviderType.telebirr,
            transactionType: TransactionDirection.incoming,
            amountMinor: 100 + i,
            reportedBalanceMinor: Value(5000 + i),
            transactionAt: Value(at),
            createdAt: at,
          ),
        );
      }
    });
  }

  test('the dashboard reads a handful of rows, not the whole history', () async {
    await seed(2000);

    final recent = await transactions.watchRecent().first;
    expect(recent, hasLength(5));
  });

  test('the dashboard totals without loading the transactions', () async {
    await seed(2000);

    final flow = await transactions
        .watchMoneyFlow(DateTime.utc(2025))
        .first;

    // Summed by the database: every row counted, none of them returned.
    expect(flow.transactionCount, 2000);
    expect(flow.received, greaterThan(0));
  });

  test('the transactions list is capped', () async {
    await seed(2000);

    final page = await transactions.watchTransactions().first;
    expect(page.transactions, hasLength(TransactionRepository.maxListRows));
  });

  test('the archive is capped, since every row carries a full body', () async {
    await seed(2000);

    final messages = await MessageRepository(db).watchMessages().first;
    expect(messages, hasLength(MessageRepository.maxRows));
  });

  test('balances return one row per account however long the history', () async {
    await seed(2000);

    final balances = await transactions.watchAccountBalances().first;
    expect(balances, hasLength(1));
    // The newest figure, not the first one found.
    expect(balances.single.amount, (5000 + 1999) / 100);
  });

  test('insights read one month, not every transaction ever', () async {
    await seed(2000); // spans several months from 1 January

    final january = await InsightsRepository(db).watchMonth(DateTime(2026)).first;

    // January holds 744 hours. The exact figure shifts by the local offset,
    // so this asserts the shape: roughly a month's worth, and nothing like
    // the whole 2000-row history.
    expect(january.transactionCount, inInclusiveRange(700, 760));
  });
}
