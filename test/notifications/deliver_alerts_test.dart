import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sms_insight/core/database/app_database.dart';
import 'package:sms_insight/features/alerts/data/alert_repository.dart';
import 'package:sms_insight/features/ingestion/data/drift_message_store.dart';
import 'package:sms_insight/features/ingestion/domain/ingest_message_use_case.dart';
import 'package:sms_insight/features/messages/domain/sms_message.dart';
import 'package:sms_insight/features/notifications/data/preferences_repository.dart';
import 'package:sms_insight/features/notifications/domain/deliver_alerts_use_case.dart';
import 'package:sms_insight/features/notifications/domain/notification_policy.dart';
import 'package:sms_insight/features/notifications/domain/notification_preferences.dart';
import 'package:sms_insight/features/notifications/domain/notification_service.dart';
import 'package:sms_insight/features/parsing/domain/message_source.dart';
import 'package:sms_insight/features/parsing/domain/normalization_utils.dart';

class RecordingNotifier implements NotificationService {
  final List<({String title, String body, NotificationUrgency urgency})> shown = [];

  @override
  Future<void> initialise() async {}

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> show({
    required String id,
    required String title,
    required String body,
    required NotificationUrgency urgency,
  }) async {
    shown.add((title: title, body: body, urgency: urgency));
  }
}

void main() {
  late AppDatabase db;
  late AlertRepository alerts;
  late PreferencesRepository preferences;
  late RecordingNotifier notifier;
  late IngestMessageUseCase ingest;

  setUp(() {
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    alerts = AlertRepository(db);
    preferences = PreferencesRepository(db);
    notifier = RecordingNotifier();
    ingest = IngestMessageUseCase(store: DriftMessageStore(db));
  });

  tearDown(() => db.close());

  DeliverAlertsUseCase deliver() => DeliverAlertsUseCase(
    alerts: alerts,
    preferences: preferences,
    notifications: notifier,
  );

  var index = 0;
  Future<void> receive(String sender, String body) {
    final at = DateTime.utc(2026, 11, 25, 9).add(Duration(minutes: index++));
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

  const telebirrReceived =
      'Dear Customer, You have received ETB 4,500.00 from Abebe Kebede'
      '(2519****4521) on 25/11/2026 09:42:11. Your transaction number is '
      'CKN7H2LQ9P. Your current E-Money Account balance is ETB 18,230.50.';

  final midMorning = DateTime(2026, 11, 25, 10);

  test('a recorded transaction produces an alert and a notification', () async {
    await receive('127', telebirrReceived);

    final report = await deliver()(now: midMorning);

    expect(report.shown, 1);
    // Amounts are hidden by default, so the shade shows the kind of event.
    expect(notifier.shown.single.title, 'New transaction');
  });

  test('nothing is announced twice, even across runs', () async {
    await receive('127', telebirrReceived);

    await deliver()(now: midMorning);
    final second = await deliver()(now: midMorning);

    expect(second.considered, 0);
    expect(notifier.shown, hasLength(1));
  });

  test('only what arrived since the last run is announced', () async {
    await receive('127', telebirrReceived);
    await deliver()(now: midMorning);

    await receive('127', telebirrReceived.replaceAll('4,500.00', '900.00'));
    final second = await deliver()(now: midMorning);

    expect(second.shown, 1);
    expect(notifier.shown, hasLength(2));
  });

  test('a suppressed alert is not owed later', () async {
    await preferences.save(const NotificationPreferences(transactionAlerts: false));
    await receive('127', telebirrReceived);

    final first = await deliver()(now: midMorning);
    expect(first.shown, 0);
    expect(first.suppressed, 1);

    // Turning the switch back on does not replay what was missed: the alert
    // is still in the app, and a stale buzz helps nobody.
    await preferences.save(const NotificationPreferences());
    final second = await deliver()(now: midMorning);
    expect(second.considered, 0);
    expect(notifier.shown, isEmpty);
  });

  test('detail is shown once the user turns off hiding', () async {
    await preferences.save(const NotificationPreferences(hideAmounts: false));
    await receive('127', telebirrReceived);

    await deliver()(now: midMorning);

    expect(notifier.shown.single.title, contains('4,500.00'));
    expect(notifier.shown.single.body, contains('Abebe Kebede'));
  });

  test('a security notice interrupts, and survives quiet hours', () async {
    await preferences.save(const NotificationPreferences(quietHoursEnabled: true));
    await receive('127', 'Your verification code is 456789. Do not share your OTP.');

    final report = await deliver()(now: DateTime(2026, 11, 25, 23, 30));

    expect(report.shown, 1);
    expect(notifier.shown.single.urgency, NotificationUrgency.high);
  });

  test('an empty queue is not an error', () async {
    final report = await deliver()(now: midMorning);
    expect(report.considered, 0);
  });
}
