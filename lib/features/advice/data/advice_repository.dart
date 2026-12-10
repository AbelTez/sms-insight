import '../../budget/data/budget_repository.dart';
import '../../insights/data/insights_repository.dart';
import '../domain/monthly_advice.dart';

/// Builds the advice for the month that just finished.
class AdviceRepository {
  AdviceRepository({required this.insights, required this.budget});

  final InsightsRepository insights;
  final BudgetRepository budget;

  /// The month before [now].
  ///
  /// Always the finished month, never the one in progress: advice about a
  /// month still running describes an incomplete figure and would change
  /// every time another message arrived.
  static DateTime monthToAdviseOn(DateTime now) =>
      DateTime(now.year, now.month - 1);

  Stream<MonthlyAdvice> watch({DateTime? now}) {
    final month = monthToAdviseOn(now ?? DateTime.now());

    return insights.watchMonth(month).asyncMap(
      (summary) async =>
          MonthlyAdvice.from(insights: summary, limit: await budget.limit()),
    );
  }
}
