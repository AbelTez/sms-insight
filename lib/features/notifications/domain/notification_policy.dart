import '../../alerts/domain/alert_model.dart';
import 'notification_preferences.dart';

/// How loudly a notification should arrive.
enum NotificationUrgency {
  /// Quiet: money moved, which is expected.
  normal,

  /// Interrupts: something the user may need to act on.
  high,
}

/// Whether to notify, and what the notification may say.
class NotificationDecision {
  const NotificationDecision.suppress(this.reason)
    : shouldNotify = false,
      title = '',
      body = '',
      urgency = NotificationUrgency.normal;

  const NotificationDecision.show({
    required this.title,
    required this.body,
    required this.urgency,
  }) : shouldNotify = true,
       reason = '';

  final bool shouldNotify;
  final String title;
  final String body;
  final NotificationUrgency urgency;

  /// Why nothing was shown. Useful when a user asks why they heard nothing.
  final String reason;
}

/// Decides what reaches the phone's notification shade.
///
/// Kept free of plugins and clocks so the rules can be read and tested on
/// their own, which matters because they are privacy rules as much as
/// delivery rules.
class NotificationPolicy {
  const NotificationPolicy(this.preferences);

  final NotificationPreferences preferences;

  NotificationDecision decide(AlertRecord alert, {DateTime? now}) {
    final at = (now ?? DateTime.now()).toLocal();

    final isCritical = alert.priority >= 3;

    switch (alert.alertType) {
      case AlertType.transaction:
        if (!preferences.transactionAlerts) {
          return const NotificationDecision.suppress('Transaction alerts are off');
        }
      case AlertType.expiry:
      case AlertType.exhausted:
      case AlertType.lowBalance:
        if (!preferences.expiryReminders) {
          return const NotificationDecision.suppress('Package reminders are off');
        }
      case AlertType.budget:
        // Not gated by a switch either, for a different reason: setting a
        // monthly limit is itself the request to be told about it. Someone
        // who does not want these removes the limit, rather than keeping a
        // limit the app has been told to say nothing about.
        break;
      case AlertType.security:
        // Never gated by a category switch. Someone turning off transaction
        // alerts has not asked to stop hearing that their account was
        // touched.
        break;
      case AlertType.unknown:
        return const NotificationDecision.suppress('Unclassified alert');
    }

    // Quiet hours hold everything except what should wake someone.
    if (preferences.isQuietAt(at) && !isCritical) {
      return const NotificationDecision.suppress('Quiet hours');
    }

    return NotificationDecision.show(
      title: _title(alert),
      body: _body(alert),
      urgency: isCritical ? NotificationUrgency.high : NotificationUrgency.normal,
    );
  }

  /// With amounts hidden, the notification says what kind of thing happened
  /// and nothing more. A notification is readable by whoever is holding the
  /// phone, so this is the default.
  String _title(AlertRecord alert) {
    if (!preferences.hideAmounts) return alert.title;

    return switch (alert.alertType) {
      AlertType.transaction => 'New transaction',
      AlertType.expiry => 'A package is expiring',
      AlertType.exhausted => 'A package has run out',
      AlertType.lowBalance => 'Low balance reported',
      AlertType.budget => 'Spending update',
      AlertType.security => 'Security notice',
      AlertType.unknown => 'New message',
    };
  }

  String _body(AlertRecord alert) {
    if (!preferences.hideAmounts) return alert.description;
    return 'Open SMS Insight to see the details.';
  }
}
