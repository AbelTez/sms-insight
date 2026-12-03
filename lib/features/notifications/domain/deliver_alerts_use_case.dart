import '../../alerts/data/alert_repository.dart';
import '../data/preferences_repository.dart';
import 'notification_policy.dart';
import 'notification_service.dart';

/// What a delivery run did.
class DeliveryReport {
  const DeliveryReport({this.shown = 0, this.suppressed = 0});

  final int shown;
  final int suppressed;

  int get considered => shown + suppressed;
}

/// Announces alerts the user has not been told about yet.
///
/// Driven by a stored watermark rather than by what happens to be in memory,
/// so closing the app does not cause everything to be announced again on the
/// next launch.
class DeliverAlertsUseCase {
  DeliverAlertsUseCase({
    required this.alerts,
    required this.preferences,
    required this.notifications,
  });

  final AlertRepository alerts;
  final PreferencesRepository preferences;
  final NotificationService notifications;

  Future<DeliveryReport> call({DateTime? now}) async {
    final since = await preferences.lastNotifiedAt();
    final pending = await alerts.createdAfter(since);
    if (pending.isEmpty) return const DeliveryReport();

    final policy = NotificationPolicy(await preferences.read());

    var shown = 0;
    var suppressed = 0;

    for (final alert in pending) {
      final decision = policy.decide(alert, now: now);
      if (!decision.shouldNotify) {
        suppressed++;
        continue;
      }

      await notifications.show(
        id: alert.id,
        title: decision.title,
        body: decision.body,
        urgency: decision.urgency,
      );
      shown++;
    }

    // Advanced past everything considered, including what was suppressed: a
    // notification held back during quiet hours is not owed later, and the
    // alert is still waiting in the app.
    await preferences.markNotifiedUpTo(pending.last.createdAt);

    return DeliveryReport(shown: shown, suppressed: suppressed);
  }
}
