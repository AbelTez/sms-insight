import '../../insights/domain/monthly_insights.dart';

/// Why there is nothing useful to say yet, when there is nothing useful to
/// say.
///
/// A real state with its own screen, not an error. Advice invented from one
/// month of partial data would be confident and wrong, and being wrong early
/// is how a feature like this stops being read.
enum AdviceGap {
  /// Nothing recorded for the month being described.
  noHistory,

  /// One month only. Everything here is a comparison, and there is nothing
  /// to compare against.
  needsAnotherMonth,
}

/// What kind of observation a note is, so the UI can rank and colour it
/// without reading the sentence.
enum AdviceTone {
  /// Plain fact about the month.
  neutral,

  /// Something that went the right way.
  good,

  /// Something worth acting on.
  warning,

  /// A caveat about how much the figures can be trusted.
  caveat,
}

/// One thing the app has to say, and the money behind it.
class AdviceNote {
  const AdviceNote({
    required this.text,
    required this.tone,
    this.amount,
    this.categoryId,
  });

  final String text;
  final AdviceTone tone;

  /// The figure the sentence turns on, where there is one. Kept apart from
  /// the text so the UI can cover it with the eye like every other amount.
  final double? amount;

  final String? categoryId;
}

/// What last month looked like, said in a few sentences.
///
/// Built from figures the app already computed: no model, no network, and
/// every number here can be checked against the month's own breakdown. That
/// matters for something whose whole job is to tell someone they are
/// spending too much.
class MonthlyAdvice {
  const MonthlyAdvice({
    required this.month,
    required this.spent,
    required this.notes,
    this.gap,
    this.previousSpent,
    this.limit,
  });

  /// The month being described — the one that just finished.
  final DateTime month;

  final double spent;
  final double? previousSpent;
  final double? limit;

  final List<AdviceNote> notes;

  /// Set when there was not enough recorded to say anything honest.
  final AdviceGap? gap;

  bool get hasAdvice => gap == null && notes.isNotEmpty;

  /// Builds the month's advice from its own breakdown.
  ///
  /// [month] is the month that finished; [insights] describes it, and
  /// carries its comparison with the month before.
  static MonthlyAdvice from({
    required MonthlyInsights insights,
    double? limit,
  }) {
    if (insights.isEmpty) {
      return MonthlyAdvice(
        month: insights.month,
        spent: 0,
        notes: const [],
        gap: AdviceGap.noHistory,
        limit: limit,
      );
    }

    if (insights.previousSent == null) {
      return MonthlyAdvice(
        month: insights.month,
        spent: insights.sent,
        notes: const [],
        gap: AdviceGap.needsAnotherMonth,
        limit: limit,
      );
    }

    final notes = <AdviceNote>[
      ..._spendNote(insights),
      ..._limitNote(insights, limit),
      ..._topCategoryNote(insights),
      ..._riserNote(insights),
      ..._uncategorisedNote(insights),
    ];

    return MonthlyAdvice(
      month: insights.month,
      spent: insights.sent,
      previousSpent: insights.previousSent,
      limit: limit,
      notes: notes,
    );
  }

  static Iterable<AdviceNote> _spendNote(MonthlyInsights insights) sync* {
    final previous = insights.previousSent!;
    final difference = insights.sent - previous;

    // A twentieth either way is noise, not a trend.
    if (previous > 0 && difference.abs() / previous < 0.05) {
      yield AdviceNote(
        text: 'You spent about the same as the month before.',
        tone: AdviceTone.neutral,
        amount: insights.sent,
      );
      return;
    }

    yield AdviceNote(
      text: difference > 0
          ? 'You spent more than the month before, by'
          : 'You spent less than the month before, by',
      tone: difference > 0 ? AdviceTone.warning : AdviceTone.good,
      amount: difference.abs(),
    );
  }

  static Iterable<AdviceNote> _limitNote(
    MonthlyInsights insights,
    double? limit,
  ) sync* {
    if (limit == null || limit <= 0) return;

    final over = insights.sent - limit;
    yield AdviceNote(
      text: over > 0
          ? 'That is over the limit you set, by'
          : 'That is inside the limit you set, with room of',
      tone: over > 0 ? AdviceTone.warning : AdviceTone.good,
      amount: over.abs(),
    );
  }

  static Iterable<AdviceNote> _topCategoryNote(MonthlyInsights insights) sync* {
    final ranked = insights.categories
        .where((category) => !category.isUncategorised)
        .toList();
    if (ranked.isEmpty || insights.sent <= 0) return;

    final top = ranked.first;
    final share = (top.spent / insights.sent * 100).round();

    yield AdviceNote(
      text: 'Most of it went on ${top.name} — $share% of the month —',
      tone: AdviceTone.neutral,
      amount: top.spent,
      categoryId: top.categoryId,
    );
  }

  /// The category that grew most, and what going back would be worth.
  ///
  /// This is the only note that proposes anything, and it proposes the one
  /// thing the figures actually support: that last month's own level was
  /// affordable, because it was already paid for once.
  static Iterable<AdviceNote> _riserNote(MonthlyInsights insights) sync* {
    final risen = insights.biggestRise;
    if (risen == null) return;

    final rise = risen.spent - risen.previousSpent!;
    // Not worth a sentence if it would free less than a rounding error of
    // the month.
    if (insights.sent > 0 && rise / insights.sent < 0.05) return;

    yield AdviceNote(
      text: '${risen.name} rose the most. Back at the month before, you would '
          'have kept',
      tone: AdviceTone.warning,
      amount: rise,
      categoryId: risen.categoryId,
    );
  }

  static Iterable<AdviceNote> _uncategorisedNote(
    MonthlyInsights insights,
  ) sync* {
    final share = insights.uncategorisedShare;
    if (share <= 0.2) return;

    // Last, and phrased as a caveat on everything above it, because that is
    // what it is.
    yield AdviceNote(
      text: '${(share * 100).round()}% of the month was never filed, so the '
          'rest of this describes only part of it.',
      tone: AdviceTone.caveat,
    );
  }
}
