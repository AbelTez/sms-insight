import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sms_insight/core/database/app_database.dart';
import 'package:sms_insight/features/alerts/data/alert_repository.dart';
import 'package:sms_insight/features/alerts/domain/alert_model.dart';
import 'package:sms_insight/features/ingestion/data/drift_message_store.dart';
import 'package:sms_insight/features/ingestion/domain/ingest_message_use_case.dart';
import 'package:sms_insight/features/messages/domain/sms_message.dart';
import 'package:sms_insight/features/notifications/domain/generate_expiry_alerts_use_case.dart';
import 'package:sms_insight/features/packages/data/package_repository.dart';
import 'package:sms_insight/features/parsing/domain/message_source.dart';
import 'package:sms_insight/features/parsing/domain/normalization_utils.dart';

void main() {
  late AppDatabase db;
  late AlertRepository alerts;
  late GenerateExpiryAlertsUseCase sweep;
  late IngestMessageUseCase ingest;

  setUp(() {
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    alerts = AlertRepository(db);
    sweep = GenerateExpiryAlertsUseCase(
      packages: PackageRepository(db),
      alerts: alerts,
    );
    ingest = IngestMessageUseCase(store: DriftMessageStore(db));
  });

  tearDown(() => db.close());

  var index = 0;
  Future<void> receive(String body) {
    final at = DateTime.utc(2026, 11, 25, 9).add(Duration(minutes: index++));
    return ingest(
      SmsMessage(
        id: 'm-$index',
        sender: 'EthioTelecom',
        body: body,
        receivedAt: at,
        fingerprint: NormalizationUtils.generateFingerprint('994', at, body),
        createdAt: at,
        source: MessageSource.automaticReceiver,
      ),
    );
  }

  /// An Ethio Telecom balance clause, in the wording they actually send.
  String balance({required String amount, required String unit, required String expiry}) =>
      'Dear Customer, your remaining amount from Monthly pack to expire after '
      '30 days  is $amount $unit with expiry date on $expiry;';

  Future<List<AlertRecord>> raised() => alerts.createdAfter(null);

  test('warns about a bundle expiring within three days', () async {
    await receive(balance(amount: '500.000', unit: 'MB', expiry: '2026-11-27 at 14:00:00'));

    await sweep(now: DateTime(2026, 11, 25, 10));

    final alert = (await raised()).firstWhere((a) => a.alertType == AlertType.expiry);
    expect(alert.title, contains('expires in 2 days'));
    expect(alert.description, contains('500 MB'));
  });

  test('says nothing about a bundle with weeks left', () async {
    await receive(balance(amount: '500.000', unit: 'MB', expiry: '2026-12-20 at 14:00:00'));

    await sweep(now: DateTime(2026, 11, 25, 10));

    expect((await raised()).where((a) => a.alertType == AlertType.expiry), isEmpty);
  });

  test('reports a bundle that has already lapsed', () async {
    await receive(balance(amount: '500.000', unit: 'MB', expiry: '2026-11-20 at 14:00:00'));

    await sweep(now: DateTime(2026, 11, 25, 10));

    final alert = (await raised()).firstWhere((a) => a.alertType == AlertType.expiry);
    expect(alert.title, contains('has expired'));
  });

  test('reports a bundle with nothing left', () async {
    await receive(balance(amount: '0.000', unit: 'MB', expiry: '2026-12-20 at 14:00:00'));

    await sweep(now: DateTime(2026, 11, 25, 10));

    expect(
      (await raised()).where((a) => a.alertType == AlertType.exhausted),
      hasLength(1),
    );
  });

  test('sweeping repeatedly does not pile up duplicates', () async {
    await receive(balance(amount: '500.000', unit: 'MB', expiry: '2026-11-27 at 14:00:00'));

    // The sweep runs on every launch and resume, so this is the normal case.
    await sweep(now: DateTime(2026, 11, 25, 10));
    await sweep(now: DateTime(2026, 11, 25, 11));
    await sweep(now: DateTime(2026, 11, 25, 18));

    expect(
      (await raised()).where((a) => a.alertType == AlertType.expiry),
      hasLength(1),
    );
  });

  test('a later expiry for the same bundle is its own warning', () async {
    await receive(balance(amount: '500.000', unit: 'MB', expiry: '2026-11-27 at 14:00:00'));
    await sweep(now: DateTime(2026, 11, 25, 10));

    // A renewed bundle reports a new expiry, which deserves its own notice.
    await receive(balance(amount: '900.000', unit: 'MB', expiry: '2026-11-28 at 14:00:00'));
    await sweep(now: DateTime(2026, 11, 26, 10));

    expect(
      (await raised()).where((a) => a.alertType == AlertType.expiry),
      hasLength(2),
    );
  });
}
