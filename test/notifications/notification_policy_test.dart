import 'package:flutter_test/flutter_test.dart';
import 'package:sms_insight/features/alerts/domain/alert_model.dart';
import 'package:sms_insight/features/notifications/domain/notification_policy.dart';
import 'package:sms_insight/features/notifications/domain/notification_preferences.dart';

void main() {
  AlertRecord alert({
    AlertType type = AlertType.transaction,
    int priority = 1,
    String title = 'Received ETB 4,500.00',
    String description = 'From Abebe Kebede via Telebirr',
  }) {
    return AlertRecord(
      id: 'a',
      alertType: type,
      title: title,
      description: description,
      priority: priority,
      createdAt: DateTime(2026, 11, 25, 10),
    );
  }

  final midMorning = DateTime(2026, 11, 25, 10);
  final lateNight = DateTime(2026, 11, 25, 23, 30);

  group('category switches', () {
    test('transaction alerts can be turned off', () {
      const policy = NotificationPolicy(
        NotificationPreferences(transactionAlerts: false),
      );

      final decision = policy.decide(alert(), now: midMorning);
      expect(decision.shouldNotify, isFalse);
      expect(decision.reason, contains('Transaction alerts'));
    });

    test('package reminders cover expiry, exhaustion and low balance', () {
      const policy = NotificationPolicy(
        NotificationPreferences(expiryReminders: false),
      );

      for (final type in [AlertType.expiry, AlertType.exhausted, AlertType.lowBalance]) {
        expect(
          policy.decide(alert(type: type), now: midMorning).shouldNotify,
          isFalse,
          reason: type.name,
        );
      }
    });

    test('a security notice is never gated by a category switch', () {
      // Turning off transaction alerts is not a request to stop hearing that
      // the account was touched.
      const policy = NotificationPolicy(
        NotificationPreferences(transactionAlerts: false, expiryReminders: false),
      );

      final decision = policy.decide(
        alert(type: AlertType.security, priority: 3),
        now: midMorning,
      );
      expect(decision.shouldNotify, isTrue);
      expect(decision.urgency, NotificationUrgency.high);
    });
  });

  group('quiet hours', () {
    const policy = NotificationPolicy(
      NotificationPreferences(quietHoursEnabled: true),
    );

    test('hold ordinary alerts overnight', () {
      expect(policy.decide(alert(), now: lateNight).shouldNotify, isFalse);
      expect(policy.decide(alert(), now: lateNight).reason, 'Quiet hours');
    });

    test('do not hold something that should wake someone', () {
      final decision = policy.decide(
        alert(type: AlertType.security, priority: 3),
        now: lateNight,
      );
      expect(decision.shouldNotify, isTrue);
    });

    test('a window crossing midnight is quiet on both sides of it', () {
      const prefs = NotificationPreferences(quietHoursEnabled: true);

      // Default window is 22:00 to 07:00.
      expect(prefs.isQuietAt(DateTime(2026, 11, 25, 23, 0)), isTrue);
      expect(prefs.isQuietAt(DateTime(2026, 11, 25, 2, 0)), isTrue);
      expect(prefs.isQuietAt(DateTime(2026, 11, 25, 12, 0)), isFalse);
      expect(prefs.isQuietAt(DateTime(2026, 11, 25, 7, 0)), isFalse);
    });

    test('are off unless switched on', () {
      const prefs = NotificationPreferences();
      expect(prefs.isQuietAt(DateTime(2026, 11, 25, 3, 0)), isFalse);
    });
  });

  group('what the notification may say', () {
    test('hides amounts and names by default', () {
      const policy = NotificationPolicy(NotificationPreferences());

      final decision = policy.decide(alert(), now: midMorning);
      expect(decision.shouldNotify, isTrue);
      // The alert still holds the detail; the notification does not show it.
      expect(decision.title, 'New transaction');
      expect(decision.body, isNot(contains('4,500')));
      expect(decision.body, isNot(contains('Abebe')));
    });

    test('shows the detail once the user asks for it', () {
      const policy = NotificationPolicy(
        NotificationPreferences(hideAmounts: false),
      );

      final decision = policy.decide(alert(), now: midMorning);
      expect(decision.title, 'Received ETB 4,500.00');
      expect(decision.body, 'From Abebe Kebede via Telebirr');
    });

    test('redacted wording still says what kind of thing happened', () {
      const policy = NotificationPolicy(NotificationPreferences());

      expect(
        policy.decide(alert(type: AlertType.expiry), now: midMorning).title,
        'A package is expiring',
      );
      expect(
        policy.decide(alert(type: AlertType.exhausted), now: midMorning).title,
        'A package has run out',
      );
    });
  });
}
