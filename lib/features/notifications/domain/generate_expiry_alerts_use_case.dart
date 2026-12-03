import '../../../core/formatting/formatters.dart';
import '../../alerts/data/alert_repository.dart';
import '../../alerts/domain/alert_model.dart';
import '../../packages/data/package_repository.dart';
import '../../packages/presentation/models/resource_view.dart';

/// Raises alerts about packages running down or out.
///
/// These cannot come from a parser. A provider's balance message states what
/// is left, not that it is nearly gone, and nothing arrives at all on the day
/// a bundle quietly lapses. Knowing that requires looking across what is
/// stored and comparing it to the clock, which is what this does.
class GenerateExpiryAlertsUseCase {
  GenerateExpiryAlertsUseCase({required this.packages, required this.alerts});

  final PackageRepository packages;
  final AlertRepository alerts;

  /// How much warning counts as "soon".
  static const int warnWithinDays = 3;

  Future<int> call({DateTime? now}) async {
    final at = now ?? DateTime.now();
    // Expired bundles included deliberately: this is the only thing that can
    // say one has lapsed, and the screens no longer list them.
    final page = await packages
        .watchResources(includeExpired: true, now: at)
        .first;

    var raised = 0;
    for (final resource in page.resources) {
      for (final alert in _alertsFor(resource, at)) {
        await alerts.ensure(alert);
        raised++;
      }
    }
    return raised;
  }

  Iterable<AlertRecord> _alertsFor(ResourceView resource, DateTime at) sync* {
    final name = resource.name ?? resource.kind.label;
    final expiresAt = resource.expiresAt;

    if (expiresAt != null) {
      // Identified by what it is about rather than when it was raised, so a
      // sweep on every launch produces one alert, not one per launch.
      final stamp = expiresAt.toUtc().millisecondsSinceEpoch;

      if (hasExpired(expiresAt, now: at)) {
        yield AlertRecord(
          id: 'expired:${resource.id}:$stamp',
          alertType: AlertType.expiry,
          title: '$name has expired',
          description: 'It expired ${formatSmsDate(expiresAt, now: at)}.',
          priority: 2,
          createdAt: at.toUtc(),
        );
      } else if (daysUntil(expiresAt, now: at) <= warnWithinDays) {
        yield AlertRecord(
          id: 'expiring:${resource.id}:$stamp',
          alertType: AlertType.expiry,
          title: '$name ${formatDaysLeft(expiresAt, now: at).toLowerCase()}',
          description:
              '${formatQuantity(resource.remaining)} ${resource.unit} left.',
          priority: 2,
          createdAt: at.toUtc(),
        );
      }
    }

    // Reported as nothing left, which is worth saying whether or not it has
    // also expired.
    if (resource.remaining <= 0) {
      yield AlertRecord(
        id: 'exhausted:${resource.id}:'
            '${resource.observedAt.toUtc().millisecondsSinceEpoch}',
        alertType: AlertType.exhausted,
        title: '$name has run out',
        description: 'The last report showed nothing left.',
        priority: 2,
        createdAt: at.toUtc(),
      );
    }
  }
}
