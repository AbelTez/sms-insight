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

/// What one category took in a month, and what it took in the month before.
///
/// Uncategorised spending is one of these too, with a null [categoryId].
/// Leaving it out would make every share a lie — the percentages would add
/// up to a hundred while describing only part of the money — and it is the
/// one row the user can act on to make the rest accurate.
class CategorySpend {
  const CategorySpend({
    required this.categoryId,
    required this.name,
    required this.colorValue,
    required this.iconKey,
    required this.spent,
    required this.count,
    this.previousSpent,
  });

  /// Null for the uncategorised bucket.
  final String? categoryId;

  final String name;
  final int colorValue;
  final String iconKey;
  final double spent;
  final int count;

  /// The same category last month. Null when there was no previous month to
  /// read, which is different from having spent nothing in it.
  final double? previousSpent;

  bool get isUncategorised => categoryId == null;

  /// Change against last month as a fraction, or null when there is nothing
  /// honest to compare against.
  ///
  /// A category that was zero last month has no percentage change — going
  /// from nothing to something is not "up 100%", it is new — so this stays
  /// null and the UI says so in words.
  double? get change {
    final previous = previousSpent;
    if (previous == null || previous == 0) return null;
    return (spent - previous) / previous;
  }

  /// First month this category has been used.
  bool get isNew => previousSpent == 0;
}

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
    this.categories = const [],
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

  /// Where the month's spending went, biggest first. Spending only: a
  /// breakdown that mixed salary in with rent would answer no question
  /// anybody has.
  final List<CategorySpend> categories;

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

  /// How much of the month's spending nobody has filed yet.
  ///
  /// Shown as a share rather than a figure, because the point it makes is
  /// about how much of the breakdown can be trusted.
  double get uncategorisedShare {
    if (sent == 0) return 0;
    final loose = categories
        .where((category) => category.isUncategorised)
        .fold<double>(0, (total, category) => total + category.spent);
    return loose / sent;
  }

  /// The category that grew most against its own last month, if any did.
  ///
  /// Measured in money rather than in percentage: a category that doubled
  /// from twenty birr is arithmetically dramatic and worth nobody's
  /// attention, while one that rose by two thousand is the answer.
  CategorySpend? get biggestRise {
    CategorySpend? worst;
    var rise = 0.0;
    for (final category in categories) {
      final previous = category.previousSpent;
      if (previous == null) continue;
      final difference = category.spent - previous;
      if (difference <= 0 || difference <= rise) continue;
      rise = difference;
      worst = category;
    }
    return worst;
  }
}
