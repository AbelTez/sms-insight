/// A counterparty and what passed between them and the user.
class CounterpartyTotal {
  const CounterpartyTotal({
    required this.name,
    required this.sent,
    required this.received,
    required this.count,
  });

  final String name;
  final double sent;
  final double received;
  final int count;

  double get total => sent + received;
}

/// What one provider accounted for.
class ProviderTotal {
  const ProviderTotal({
    required this.provider,
    required this.sent,
    required this.received,
    required this.count,
  });

  final String provider;
  final double sent;
  final double received;
  final int count;
}

/// A month's spending, summarised.
///
/// Every figure here is derived from messages the providers sent. It is a
/// record of what was reported, not an audit: a transaction whose message
/// never arrived is not in it, and nothing here can know that.
class MonthlyInsights {
  const MonthlyInsights({
    required this.month,
    required this.received,
    required this.sent,
    required this.transactionCount,
    required this.counterparties,
    required this.providers,
    this.largest,
    this.previousSent,
    this.previousReceived,
  });

  /// The first day of the month this describes.
  final DateTime month;

  final double received;
  final double sent;
  final int transactionCount;

  /// Biggest first.
  final List<CounterpartyTotal> counterparties;
  final List<ProviderTotal> providers;

  /// The single largest movement, either direction.
  final CounterpartyTotal? largest;

  /// The month before, for comparison. Null when there is nothing to compare.
  final double? previousSent;
  final double? previousReceived;

  double get net => received - sent;

  bool get isEmpty => transactionCount == 0;

  /// Who the user dealt with most often, which is not always who they sent
  /// the most money to.
  CounterpartyTotal? get mostFrequent {
    if (counterparties.isEmpty) return null;
    return counterparties.reduce((a, b) => b.count > a.count ? b : a);
  }

  /// Change in spending against last month, as a fraction. Null when there
  /// is no previous month to compare with, or it spent nothing.
  double? get sentChange {
    final previous = previousSent;
    if (previous == null || previous == 0) return null;
    return (sent - previous) / previous;
  }
}
