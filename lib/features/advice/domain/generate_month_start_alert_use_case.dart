import '../../../core/formatting/formatters.dart';
import '../../alerts/data/alert_repository.dart';
import '../../alerts/domain/alert_model.dart';
import '../data/advice_repository.dart';

/// Announces the finished month, once, when the new one begins.
///
/// Raised through the ordinary alert pipeline rather than scheduled, so it
/// obeys quiet hours and the hide-amounts preference like everything else.
/// It appears the first time the app is opened in the new month, which is
/// the honest limit of what a local-first app can promise without a
/// background job — and the month's figures do not go stale while it waits.
class GenerateMonthStartAlertUseCase {
  GenerateMonthStartAlertUseCase({required this.advice, required this.alerts});

  final AdviceRepository advice;
  final AlertRepository alerts;

  /// How long into the new month this is still worth announcing.
  ///
  /// Someone who did not open the app until the twentieth does not need to
  /// be told about the month before last as though it were news.
  static const int withinDays = 10;

  Future<int> call({DateTime? now}) async {
    final at = now ?? DateTime.now();
    if (at.day > withinDays) return 0;

    final summary = await advice.watch(now: at).first;
    if (!summary.hasAdvice) return 0;

    final month = summary.month;
    final stamp = '${month.year}-${month.month.toString().padLeft(2, '0')}';

    await alerts.ensure(
      AlertRecord(
        id: 'month-start:$stamp',
        alertType: AlertType.budget,
        title: '${formatMonthLabel(month)} in money',
        description: _summarise(summary.spent, summary.previousSpent),
        priority: 2,
        createdAt: at.toUtc(),
      ),
    );
    return 1;
  }

  static String _summarise(double spent, double? previous) {
    if (previous == null || previous <= 0) {
      return 'You spent ${formatEtb(spent)} ETB. Open SMS Insight to see '
          'where it went.';
    }

    final difference = spent - previous;
    if (difference.abs() / previous < 0.05) {
      return 'You spent ${formatEtb(spent)} ETB, about the same as the month '
          'before. Open SMS Insight to see where it went.';
    }

    return 'You spent ${formatEtb(spent)} ETB, '
        '${formatEtb(difference.abs())} '
        '${difference > 0 ? 'more' : 'less'} than the month before. Open SMS '
        'Insight to see where it went.';
  }
}
