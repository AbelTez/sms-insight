import '../../transactions/presentation/models/transaction_view.dart';

/// Window the home screen's money flow is summed over.
enum FlowPeriod {
  today('Today'),
  week('Week'),
  month('Month');

  const FlowPeriod(this.label);

  final String label;

  /// Rolling windows, counted back from now rather than from a calendar
  /// boundary, so "Week" always means the last seven days.
  Duration get window => switch (this) {
    FlowPeriod.today => const Duration(days: 1),
    FlowPeriod.week => const Duration(days: 7),
    FlowPeriod.month => const Duration(days: 30),
  };
}

/// Totals shown on the home screen for one period.
class MoneyFlowSummary {
  const MoneyFlowSummary({
    required this.received,
    required this.sentAndDebited,
    this.latestBalance,
    this.latestBalanceProvider,
    this.latestBalanceAt,
  });

  final double received;
  final double sentAndDebited;

  /// The most recent balance any message reported.
  ///
  /// This is what a provider last said, not a live account balance, and the UI
  /// must label it that way.
  final double? latestBalance;
  final String? latestBalanceProvider;
  final DateTime? latestBalanceAt;

  static MoneyFlowSummary from(
    List<TransactionView> transactions,
    FlowPeriod period, {
    DateTime? now,
  }) {
    final reference = now ?? DateTime.now();
    final DateTime cutoff;
    if (period == FlowPeriod.today) {
      cutoff = DateTime(reference.year, reference.month, reference.day);
    } else {
      cutoff = reference.subtract(period.window);
    }

    var received = 0.0;
    var sent = 0.0;
    for (final tx in transactions) {
      if (tx.occurredAt.isBefore(cutoff)) continue;
      if (tx.kind.isIncoming) {
        received += tx.amount;
      } else {
        sent += tx.amount;
      }
    }

    // The latest reported balance is independent of the selected period: it is
    // the newest figure available, whenever it was reported.
    TransactionView? newestWithBalance;
    for (final tx in transactions) {
      if (tx.reportedBalance == null) continue;
      if (newestWithBalance == null || tx.occurredAt.isAfter(newestWithBalance.occurredAt)) {
        newestWithBalance = tx;
      }
    }

    return MoneyFlowSummary(
      received: received,
      sentAndDebited: sent,
      latestBalance: newestWithBalance?.reportedBalance,
      latestBalanceProvider: newestWithBalance?.provider,
      latestBalanceAt: newestWithBalance?.occurredAt,
    );
  }
}
