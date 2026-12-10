import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sms_insight/core/database/app_database.dart';
import 'package:sms_insight/features/advice/data/advice_repository.dart';
import 'package:sms_insight/features/advice/domain/generate_month_start_alert_use_case.dart';
import 'package:sms_insight/features/alerts/data/alert_repository.dart';
import 'package:sms_insight/features/budget/data/budget_repository.dart';
import 'package:sms_insight/features/ingestion/data/drift_message_store.dart';
import 'package:sms_insight/features/ingestion/domain/ingest_message_use_case.dart';
import 'package:sms_insight/features/insights/data/insights_repository.dart';
import 'package:sms_insight/features/messages/domain/sms_message.dart';
import 'package:sms_insight/features/parsing/domain/message_source.dart';
import 'package:sms_insight/features/parsing/domain/normalization_utils.dart';

void main() {
  late AppDatabase db;
  late AdviceRepository advice;
  late GenerateMonthStartAlertUseCase generate;
  late IngestMessageUseCase ingest;
  var counter = 0;

  /// The second of January: December has just finished.
  final newYear = DateTime(2027, 1, 2, 9);

  setUp(() {
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    advice = AdviceRepository(
      insights: InsightsRepository(db),
      budget: BudgetRepository(db),
    );
    generate = GenerateMonthStartAlertUseCase(
      advice: advice,
      alerts: AlertRepository(db),
    );
    ingest = IngestMessageUseCase(store: DriftMessageStore(db));
    counter = 0;
  });

  tearDown(() => db.close());

  Future<void> spend(double amount, DateTime at) async {
    final index = counter++;
    final body =
        'Dear Customer, You have transferred ETB ${amount.toStringAsFixed(2)} '
        'to Dawit(2519****4521) on ${at.day}/${at.month}/${at.year} 10:00:00. '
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
  }

  Future<List<Alert>> monthStartAlerts() async {
    final rows = await db.select(db.alerts).get();
    return [
      for (final row in rows)
        if (row.id.startsWith('month-start:')) row,
    ];
  }

  /// Two months of spending, which is the minimum the advice will speak on.
  Future<void> seedTwoMonths() async {
    await spend(4000, DateTime(2026, 11, 10));
    await spend(6000, DateTime(2026, 12, 10));
  }

  test('describes the month that just finished, not the one running', () async {
    await seedTwoMonths();

    expect(await generate(now: newYear), 1);

    final alert = (await monthStartAlerts()).single;
    expect(alert.id, 'month-start:2026-12');
    expect(alert.title, contains('December 2026'));
  });

  test('says what changed, in money', () async {
    await seedTwoMonths();

    await generate(now: newYear);

    final alert = (await monthStartAlerts()).single;
    expect(alert.description, contains('6,000.00'));
    expect(alert.description, contains('2,000.00'));
    expect(alert.description, contains('more'));
  });

  test('announces the month once, however often the app is opened', () async {
    await seedTwoMonths();

    await generate(now: newYear);
    await generate(now: newYear.add(const Duration(days: 1)));
    await generate(now: newYear.add(const Duration(days: 5)));

    expect(await monthStartAlerts(), hasLength(1));
  });

  test('stops being news once the new month is well under way', () async {
    await seedTwoMonths();

    // Opened for the first time on the twentieth: last month is not news.
    expect(await generate(now: DateTime(2027, 1, 20)), 0);
    expect(await monthStartAlerts(), isEmpty);
  });

  test('says nothing when there is only one month recorded', () async {
    await spend(6000, DateTime(2026, 12, 10));

    // Every sentence it has is a comparison.
    expect(await generate(now: newYear), 0);
    expect(await monthStartAlerts(), isEmpty);
  });

  test('says nothing when the finished month was empty', () async {
    await spend(4000, DateTime(2026, 11, 10));

    // November has figures, December has none: there is no finished month
    // to describe.
    expect(await generate(now: newYear), 0);
  });

  test('a new month brings a new announcement', () async {
    await seedTwoMonths();
    await generate(now: newYear);

    await spend(5000, DateTime(2027, 1, 10));
    await generate(now: DateTime(2027, 2, 2, 9));

    final ids = (await monthStartAlerts()).map((row) => row.id).toList()..sort();
    expect(ids, ['month-start:2026-12', 'month-start:2027-01']);
  });

  test('the advice it is built from reads the finished month', () {
    expect(
      AdviceRepository.monthToAdviseOn(DateTime(2027, 1, 2)),
      DateTime(2026, 12),
    );
    // And rolls the year back rather than asking for month zero.
    expect(
      AdviceRepository.monthToAdviseOn(DateTime(2027, 1, 31)).year,
      2026,
    );
  });
}
