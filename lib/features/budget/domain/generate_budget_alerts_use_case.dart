import '../../../core/formatting/formatters.dart';
import '../../alerts/data/alert_repository.dart';
import '../../alerts/domain/alert_model.dart';
import '../data/budget_repository.dart';
import 'spending_pace.dart';

/// Warns about the month's spending while there is still month left.
///
/// Run after every import, which means it runs when a bank message arrives —
/// that is, moments after the money was spent. A summary at the end of the
/// month is a report; this is the only moment the user can still act on it.
///
/// Nothing is raised without a limit. The app does not get to decide what
/// somebody should be spending.
class GenerateBudgetAlertsUseCase {
  GenerateBudgetAlertsUseCase({required this.budget, required this.alerts});

  final BudgetRepository budget;
  final AlertRepository alerts;

  /// Shares of the limit worth interrupting someone for.
  ///
  /// Half is early enough to change the rest of the month, four fifths is
  /// the last useful warning, and the whole is not a warning at all but a
  /// statement of fact.
  static const List<double> thresholds = [0.5, 0.8, 1.0];

  Future<int> call({DateTime? now}) async {
    final at = now ?? DateTime.now();
    final pace = await budget.watchPace(now: at).first;

    final share = pace.shareOfLimit;
    final target = pace.limit;
    if (share == null || target == null) return 0;

    // The month is part of the id, so each threshold is announced once per
    // month and crossing it again in January does not reuse December's.
    final month = '${at.year}-${at.month.toString().padLeft(2, '0')}';

    var raised = 0;
    for (final threshold in thresholds) {
      if (share < threshold) continue;

      await alerts.ensure(
        AlertRecord(
          id: 'budget:$month:${(threshold * 100).round()}',
          alertType: AlertType.budget,
          title: _titleFor(threshold, pace),
          description: _descriptionFor(threshold, pace),
          priority: threshold >= 1.0 ? 1 : 2,
          createdAt: at.toUtc(),
        ),
      );
      raised++;
    }
    return raised;
  }

  static String _titleFor(double threshold, SpendingPace pace) {
    if (threshold >= 1.0) return 'You have reached your monthly limit';
    return '${(threshold * 100).round()}% of your limit is gone';
  }

  /// Says it in days rather than in percentages.
  ///
  /// "Eighteen days in, and the money is at day twenty-six" is a sentence
  /// somebody can act on. "You have used 84% of your budget" is a statistic
  /// about the past.
  static String _descriptionFor(double threshold, SpendingPace pace) {
    final remaining = pace.remaining ?? 0;
    final daysLeft = pace.daysInMonth - pace.dayOfMonth;

    if (threshold >= 1.0) {
      return daysLeft <= 0
          ? 'The month is done. ${formatEtb(pace.spent)} ETB spent against a '
                'limit of ${formatEtb(pace.limit!)}.'
          : 'There are $daysLeft day${daysLeft == 1 ? '' : 's'} of the month '
                'left, and ${formatEtb(-remaining)} ETB over.';
    }

    final asDays = pace.spentAsDays;
    if (asDays == null) {
      return '${formatEtb(remaining)} ETB left for $daysLeft more '
          'day${daysLeft == 1 ? '' : 's'}.';
    }

    return 'Day ${pace.dayOfMonth} of the month, and the spending is at day '
        '${asDays.round()}. ${formatEtb(remaining)} ETB left.';
  }
}
