import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sms_insight/core/database/app_database.dart';
import 'package:sms_insight/features/ingestion/data/drift_message_store.dart';
import 'package:sms_insight/features/ingestion/domain/ingest_message_use_case.dart';
import 'package:sms_insight/features/insights/data/insights_repository.dart';
import 'package:sms_insight/features/messages/domain/sms_message.dart';
import 'package:sms_insight/features/parsing/domain/message_source.dart';
import 'package:sms_insight/features/parsing/domain/normalization_utils.dart';

void main() {
  late AppDatabase db;
  late InsightsRepository insights;
  late IngestMessageUseCase ingest;

  setUp(() {
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    insights = InsightsRepository(db);
    ingest = IngestMessageUseCase(store: DriftMessageStore(db));
  });

  tearDown(() => db.close());

  var index = 0;
  Future<void> receive(String body, {required DateTime at}) {
    index++;
    return ingest(
      SmsMessage(
        id: 'm-$index',
        sender: '127',
        body: body,
        receivedAt: at,
        fingerprint: NormalizationUtils.generateFingerprint('127', at, body),
        createdAt: at,
        source: MessageSource.automaticReceiver,
      ),
    );
  }

  /// Telebirr's real wording, so the amounts come through the parser rather
  /// than being written straight into the database.
  String sent({required String amount, required String to, required String on}) =>
      'Dear Customer, You have transferred ETB $amount to $to (2519****0000) '
      'on $on. Your transaction number is DK${index}X. The service fee is '
      'ETB 0.87 and 15% VAT on the service fee is ETB 0.13. Your current '
      'E-Money Account balance is ETB 100.00.';

  String got({required String amount, required String from, required String on}) =>
      'Dear Customer, You have received ETB $amount from $from(2519****0000) '
      'on $on. Your transaction number is DK${index}Y. Your current E-Money '
      'Account balance is ETB 500.00.';

  final november = DateTime(2026, 11);

  test('adds up a month in both directions', () async {
    await receive(
      sent(amount: '100.00', to: 'Sample One', on: '05/11/2026 10:00:00'),
      at: DateTime.utc(2026, 11, 5, 10),
    );
    await receive(
      got(amount: '250.00', from: 'Sample Two', on: '07/11/2026 10:00:00'),
      at: DateTime.utc(2026, 11, 7, 10),
    );

    final result = await insights.watchMonth(november).first;

    expect(result.sent, 100.0);
    expect(result.received, 250.0);
    expect(result.net, 150.0);
    expect(result.transactionCount, 2);
  });

  test('leaves other months out of it', () async {
    await receive(
      sent(amount: '100.00', to: 'Sample One', on: '05/11/2026 10:00:00'),
      at: DateTime.utc(2026, 11, 5, 10),
    );
    await receive(
      sent(amount: '999.00', to: 'Sample One', on: '05/10/2026 10:00:00'),
      at: DateTime.utc(2026, 10, 5, 10),
    );

    final result = await insights.watchMonth(november).first;

    expect(result.transactionCount, 1);
    expect(result.sent, 100.0);
    // October is kept aside for comparison rather than discarded.
    expect(result.previousSent, 999.0);
    expect(result.sentChange, closeTo((100.0 - 999.0) / 999.0, 0.0001));
  });

  test('ranks counterparties by amount', () async {
    await receive(
      sent(amount: '100.00', to: 'Sample One', on: '05/11/2026 10:00:00'),
      at: DateTime.utc(2026, 11, 5, 10),
    );
    await receive(
      sent(amount: '700.00', to: 'Sample Two', on: '06/11/2026 10:00:00'),
      at: DateTime.utc(2026, 11, 6, 10),
    );

    final result = await insights.watchMonth(november).first;

    expect(result.counterparties.first.name, 'Sample Two');
    expect(result.counterparties.first.sent, 700.0);
  });

  test('who you deal with most is not always who gets the most', () async {
    // Three small transfers to one person, one large to another.
    for (var day = 1; day <= 3; day++) {
      await receive(
        sent(amount: '10.00', to: 'Sample Frequent', on: '0$day/11/2026 10:00:00'),
        at: DateTime.utc(2026, 11, day, 10),
      );
    }
    await receive(
      sent(amount: '900.00', to: 'Sample Large', on: '10/11/2026 10:00:00'),
      at: DateTime.utc(2026, 11, 10, 10),
    );

    final result = await insights.watchMonth(november).first;

    expect(result.counterparties.first.name, 'Sample Large');
    expect(result.mostFrequent!.name, 'Sample Frequent');
    expect(result.mostFrequent!.count, 3);
  });

  test('names the single biggest movement', () async {
    await receive(
      sent(amount: '100.00', to: 'Sample One', on: '05/11/2026 10:00:00'),
      at: DateTime.utc(2026, 11, 5, 10),
    );
    await receive(
      got(amount: '4500.00', from: 'Sample Two', on: '07/11/2026 10:00:00'),
      at: DateTime.utc(2026, 11, 7, 10),
    );

    final result = await insights.watchMonth(november).first;

    expect(result.largest!.name, 'Sample Two');
    expect(result.largest!.received, 4500.0);
  });

  test('a month with nothing in it says so', () async {
    final result = await insights.watchMonth(november).first;

    expect(result.isEmpty, isTrue);
    expect(result.sentChange, isNull);
  });
}
