import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sms_insight/core/database/app_database.dart';
import 'package:sms_insight/features/categories/data/category_repository.dart';
import 'package:sms_insight/features/ingestion/data/drift_message_store.dart';
import 'package:sms_insight/features/ingestion/domain/ingest_message_use_case.dart';
import 'package:sms_insight/features/insights/data/insights_repository.dart';
import 'package:sms_insight/features/messages/domain/sms_message.dart';
import 'package:sms_insight/features/parsing/domain/message_source.dart';
import 'package:sms_insight/features/parsing/domain/normalization_utils.dart';
import 'package:sms_insight/features/transactions/data/transaction_repository.dart';

/// "Which category is taking my money" — the question the categories were
/// built to answer.
void main() {
  late AppDatabase db;
  late InsightsRepository insights;
  late CategoryRepository categories;
  late TransactionRepository transactions;
  late IngestMessageUseCase ingest;
  var counter = 0;

  final november = DateTime(2026, 11);
  final december = DateTime(2026, 12);

  setUp(() async {
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    insights = InsightsRepository(db);
    categories = CategoryRepository(db);
    transactions = TransactionRepository(db);
    ingest = IngestMessageUseCase(store: DriftMessageStore(db));
    counter = 0;
    await categories.ensureDefaults();
  });

  tearDown(() => db.close());

  /// A transfer out, dated, so it lands in a chosen month.
  Future<String> spend(double amount, DateTime at, {String to = 'Dawit'}) async {
    final index = counter++;
    final body =
        'Dear Customer, You have transferred ETB ${amount.toStringAsFixed(2)} '
        'to $to(2519****4521) on ${at.day}/${at.month}/${at.year} 10:00:00. '
        'Your transaction number is REF$index. Your current E-Money Account '
        'balance is ETB 1.00.';
    await ingest(
      SmsMessage(
        id: 'msg-$index',
        sender: '127',
        body: body,
        receivedAt: at,
        fingerprint: NormalizationUtils.generateFingerprint('127', at, body),
        createdAt: at,
        source: MessageSource.automaticReceiver,
      ),
    );

    final page = await transactions.watchTransactions().first;
    return page.transactions.first.id;
  }

  Future<void> file(String transactionId, String categoryId) =>
      categories.assign(transactionId, categoryId);

  test('spending is split by category, biggest first', () async {
    await file(await spend(300, DateTime(2026, 12, 3)), 'cat_transport');
    await file(await spend(1200, DateTime(2026, 12, 4)), 'cat_rent');
    await file(await spend(150, DateTime(2026, 12, 5)), 'cat_food');

    final month = await insights.watchMonth(december).first;

    expect(month.categories.map((c) => c.name), [
      'Rent',
      'Transport',
      'Food & drink',
    ]);
    expect(month.categories.first.spent, 1200);
  });

  test('money coming in is left out of the breakdown', () async {
    await file(await spend(300, DateTime(2026, 12, 3)), 'cat_transport');

    final index = counter++;
    const body =
        'Dear Customer, You have received ETB 9,000.00 from Abebe Kebede'
        '(2519****4521) on 3/12/2026 10:00:00. Your transaction number is '
        'INCOMING1. Your current E-Money Account balance is ETB 1.00.';
    final at = DateTime(2026, 12, 3, 11);
    await ingest(
      SmsMessage(
        id: 'in-$index',
        sender: '127',
        body: body,
        receivedAt: at,
        fingerprint: NormalizationUtils.generateFingerprint('127', at, body),
        createdAt: at,
        source: MessageSource.automaticReceiver,
      ),
    );

    final month = await insights.watchMonth(december).first;

    // A breakdown that mixed salary in with rent would answer no question.
    expect(month.received, 9000);
    expect(month.categories, hasLength(1));
    expect(month.categories.single.name, 'Transport');
  });

  group('what has not been filed', () {
    test('is counted as its own line rather than dropped', () async {
      await file(await spend(300, DateTime(2026, 12, 3)), 'cat_transport');
      await spend(700, DateTime(2026, 12, 4));

      final month = await insights.watchMonth(december).first;

      final loose = month.categories.firstWhere((c) => c.isUncategorised);
      expect(loose.spent, 700);
      expect(loose.name, 'Uncategorised');
    });

    test('is reported as a share, so the rest can be trusted or not', () async {
      await file(await spend(250, DateTime(2026, 12, 3)), 'cat_transport');
      await spend(750, DateTime(2026, 12, 4));

      final month = await insights.watchMonth(december).first;

      expect(month.uncategorisedShare, closeTo(0.75, 0.001));
    });

    test('is nothing when everything has been filed', () async {
      await file(await spend(250, DateTime(2026, 12, 3)), 'cat_transport');

      final month = await insights.watchMonth(december).first;

      expect(month.uncategorisedShare, 0);
      expect(month.categories.any((c) => c.isUncategorised), isFalse);
    });
  });

  group('against last month', () {
    test('compares each category with its own previous figure', () async {
      await file(await spend(400, DateTime(2026, 11, 10)), 'cat_transport');
      await file(await spend(1000, DateTime(2026, 12, 10)), 'cat_transport');

      final month = await insights.watchMonth(december).first;
      final transport = month.categories.single;

      expect(transport.previousSpent, 400);
      expect(transport.change, closeTo(1.5, 0.001));
      expect(transport.isNew, isFalse);
    });

    test('says nothing about change when there is no previous month', () async {
      await file(await spend(1000, DateTime(2026, 12, 10)), 'cat_transport');

      final month = await insights.watchMonth(december).first;

      // No November rows at all: "up from zero" would be invented.
      expect(month.categories.single.previousSpent, isNull);
      expect(month.categories.single.change, isNull);
    });

    test('marks a category used for the first time as new', () async {
      await file(await spend(400, DateTime(2026, 11, 10)), 'cat_rent');
      await file(await spend(900, DateTime(2026, 12, 10)), 'cat_transport');

      final month = await insights.watchMonth(december).first;
      final transport = month.categories.firstWhere((c) => c.name == 'Transport');

      // Going from nothing to something is new, not "up 100%".
      expect(transport.previousSpent, 0);
      expect(transport.change, isNull);
      expect(transport.isNew, isTrue);
    });

    test('names the category that grew most in money, not in percent', () async {
      // Transport tripled, from a small base. Rent rose by far more birr.
      await file(await spend(100, DateTime(2026, 11, 2)), 'cat_transport');
      await file(await spend(3000, DateTime(2026, 11, 3)), 'cat_rent');
      await file(await spend(300, DateTime(2026, 12, 2)), 'cat_transport');
      await file(await spend(5000, DateTime(2026, 12, 3)), 'cat_rent');

      final month = await insights.watchMonth(december).first;

      expect(month.biggestRise?.name, 'Rent');
    });

    test('names nothing when no category grew', () async {
      await file(await spend(3000, DateTime(2026, 11, 3)), 'cat_rent');
      await file(await spend(1000, DateTime(2026, 12, 3)), 'cat_rent');

      final month = await insights.watchMonth(december).first;

      expect(month.biggestRise, isNull);
    });
  });

  test('a month with nothing in it reports no categories', () async {
    final month = await insights.watchMonth(november).first;

    expect(month.categories, isEmpty);
    expect(month.uncategorisedShare, 0);
  });
}
