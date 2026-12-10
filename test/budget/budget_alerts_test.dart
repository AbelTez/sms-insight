import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sms_insight/core/database/app_database.dart';
import 'package:sms_insight/features/alerts/data/alert_repository.dart';
import 'package:sms_insight/features/budget/data/budget_repository.dart';
import 'package:sms_insight/features/budget/domain/generate_budget_alerts_use_case.dart';
import 'package:sms_insight/features/budget/domain/spending_pace.dart';
import 'package:sms_insight/features/ingestion/data/drift_message_store.dart';
import 'package:sms_insight/features/ingestion/domain/ingest_message_use_case.dart';
import 'package:sms_insight/features/messages/domain/sms_message.dart';
import 'package:sms_insight/features/parsing/domain/message_source.dart';
import 'package:sms_insight/features/parsing/domain/normalization_utils.dart';

void main() {
  late AppDatabase db;
  late BudgetRepository budget;
  late GenerateBudgetAlertsUseCase generate;
  late IngestMessageUseCase ingest;
  var counter = 0;

  /// Mid-December, so half the month has gone.
  final midMonth = DateTime(2026, 12, 15, 12);

  setUp(() {
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    budget = BudgetRepository(db);
    generate = GenerateBudgetAlertsUseCase(
      budget: budget,
      alerts: AlertRepository(db),
    );
    ingest = IngestMessageUseCase(store: DriftMessageStore(db));
    counter = 0;
  });

  tearDown(() => db.close());

  /// Money leaving, dated inside December.
  Future<void> spend(double amount, {int day = 3}) async {
    final index = counter++;
    final at = DateTime(2026, 12, day, 10, index);
    final body =
        'Dear Customer, You have transferred ETB ${amount.toStringAsFixed(2)} '
        'to Dawit(2519****4521) on $day/12/2026 10:00:00. Your transaction '
        'number is REF$index. Your current E-Money Account balance is ETB 1.00.';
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

  /// Budget alerts only: importing a message raises its own transaction
  /// alert, which is not what these tests are about.
  Future<List<String>> alertIds() async {
    final rows = await db.select(db.alerts).get();
    return [
      for (final row in rows)
        if (row.id.startsWith('budget:')) row.id,
    ]..sort();
  }

  group('with no limit set', () {
    test('says nothing at all', () async {
      await spend(50000);

      expect(await generate(now: midMonth), 0);
      // The app does not get to decide what somebody should be spending.
      expect(await alertIds(), isEmpty);
    });
  });

  group('with a limit', () {
    setUp(() => budget.setLimit(3000));

    test('stays quiet below half', () async {
      await spend(1000);

      expect(await generate(now: midMonth), 0);
      expect(await alertIds(), isEmpty);
    });

    test('speaks at half the limit', () async {
      await spend(1500);

      expect(await generate(now: midMonth), 1);
      expect(await alertIds(), ['budget:2026-12:50']);
    });

    test('raises every threshold already passed', () async {
      await spend(2500);

      expect(await generate(now: midMonth), 2);
      expect(await alertIds(), containsAll(['budget:2026-12:50', 'budget:2026-12:80']));
    });

    test('says the limit is reached, not just nearly', () async {
      await spend(3000);

      await generate(now: midMonth);
      final rows = await db.select(db.alerts).get();
      final full = rows.firstWhere((row) => row.id == 'budget:2026-12:100');
      expect(full.title, contains('reached your monthly limit'));
    });

    test('announces each threshold once, however often it runs', () async {
      await spend(1500);

      await generate(now: midMonth);
      await generate(now: midMonth);
      await generate(now: midMonth.add(const Duration(days: 1)));

      expect(await alertIds(), ['budget:2026-12:50']);
    });

    test('starts again in a new month', () async {
      await spend(1500);
      await generate(now: midMonth);

      // January: the December spending is not in this month's total, so
      // nothing new is raised until January's own spending crosses.
      final january = DateTime(2027, 1, 15, 12);
      await generate(now: january);

      expect(await alertIds(), ['budget:2026-12:50']);
    });

    test('counts money from last month out of this month', () async {
      final november = DateTime(2026, 11, 20, 10);
      const body = 'Dear Customer, You have transferred ETB 9,000.00 to '
          'Dawit(2519****4521) on 20/11/2026 10:00:00. Your transaction '
          'number is NOVEMBER1. Your current E-Money Account balance is ETB 1.00.';
      await ingest(
        SmsMessage(
          id: 'nov',
          sender: '127',
          body: body,
          receivedAt: november,
          fingerprint:
              NormalizationUtils.generateFingerprint('127', november, body),
          createdAt: november,
          source: MessageSource.automaticReceiver,
        ),
      );

      expect(await generate(now: midMonth), 0);
    });

    test('the warning is phrased in days, not percentages', () async {
      // 80% of the limit by the middle of the month.
      await spend(2400);

      await generate(now: midMonth);
      final rows = await db.select(db.alerts).get();
      final warning = rows.firstWhere((row) => row.id == 'budget:2026-12:80');

      // Fifteen days in, spending at day twenty-four of thirty-one.
      expect(warning.description, contains('Day 15'));
      expect(warning.description, contains('day 25'));
    });
  });

  group('the limit itself', () {
    test('is remembered', () async {
      await budget.setLimit(4500);

      expect(await budget.limit(), 4500);
    });

    test('can be removed', () async {
      await budget.setLimit(4500);
      await budget.setLimit(null);

      expect(await budget.limit(), isNull);
      expect((await budget.watchPace(now: midMonth).first).verdict,
          PaceVerdict.noLimit);
    });

    test('does not disturb the rest of the preferences row', () async {
      await budget.setLimit(3000);
      await budget.setLimit(5000);

      // One row, not one per write.
      expect(await db.select(db.preferences).get(), hasLength(1));
    });
  });

  group('the pace the dashboard reads', () {
    test('counts a bank debit, not only a transfer', () async {
      await budget.setLimit(3000);
      const body = 'Dear Customer, Your Account 1****6789 has been debited '
          'with ETB 2,350.00 on 05/12/2026. Your current balance is ETB 1.00. '
          'Ref CKJ2W8TT0E';
      final at = DateTime(2026, 12, 5, 10);
      await ingest(
        SmsMessage(
          id: 'debit',
          sender: 'CBE',
          body: body,
          receivedAt: at,
          fingerprint: NormalizationUtils.generateFingerprint('CBE', at, body),
          createdAt: at,
          source: MessageSource.automaticReceiver,
        ),
      );

      final pace = await budget.watchPace(now: midMonth).first;

      // Counting only "outgoing" would have left this out entirely.
      expect(pace.spent, 2350);
    });

    test('ignores money coming in', () async {
      await budget.setLimit(3000);
      const body =
          'Dear Customer, You have received ETB 9,000.00 from Abebe Kebede'
          '(2519****4521) on 5/12/2026 10:00:00. Your transaction number is '
          'INCOMING1. Your current E-Money Account balance is ETB 1.00.';
      final at = DateTime(2026, 12, 5, 10);
      await ingest(
        SmsMessage(
          id: 'in',
          sender: '127',
          body: body,
          receivedAt: at,
          fingerprint: NormalizationUtils.generateFingerprint('127', at, body),
          createdAt: at,
          source: MessageSource.automaticReceiver,
        ),
      );

      expect((await budget.watchPace(now: midMonth).first).spent, 0);
    });
  });
}
