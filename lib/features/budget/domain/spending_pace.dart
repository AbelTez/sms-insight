/// Where the month's spending stands against where it ought to be by today.
///
/// The useful question is not "how much have I spent" — that figure is on
/// every screen already and changes nobody's behaviour. It is whether the
/// money is going faster than the month is, while there is still month left
/// to do something about it.
///
/// Pure arithmetic over figures the app already has. No model, no network,
/// and every number here can be checked by hand, which matters for something
/// that is going to tell someone they are overspending.
library;

enum PaceVerdict {
  /// No limit set, so there is nothing to be ahead or behind of.
  noLimit,

  /// Spending more slowly than the month is passing.
  comfortable,

  /// Near enough to the pace that saying anything would be noise.
  onTrack,

  /// Ahead of the month. Still affordable, but not at this rate.
  ahead,

  /// The limit is gone.
  over,
}

class SpendingPace {
  SpendingPace({
    required this.spent,
    required this.limit,
    required DateTime now,
  }) : daysInMonth = DateUtilsLite.daysIn(now.year, now.month),
       dayOfMonth = now.day;

  /// Spent so far this month.
  final double spent;

  /// What the user said they wanted to stay under, or null.
  final double? limit;

  final int dayOfMonth;
  final int daysInMonth;

  /// How much of the month has gone, counting today as spent: on the 1st a
  /// whole day's worth of the limit is already available, and treating the
  /// first day as zero would report every month as over pace by lunchtime.
  double get monthElapsed => dayOfMonth / daysInMonth;

  /// What could have been spent by today and still lasted the month.
  double? get expectedByNow {
    final target = limit;
    return target == null ? null : target * monthElapsed;
  }

  /// What is left of the limit. Negative once it is gone.
  double? get remaining {
    final target = limit;
    return target == null ? null : target - spent;
  }

  /// What the month ends at if the rest of it looks like the start.
  ///
  /// A projection, not a prediction: it says "at this rate", and the rate is
  /// the only thing it knows.
  double? get projected {
    if (monthElapsed <= 0) return null;
    return spent / monthElapsed;
  }

  /// The day of the month the spending has reached, which is the sentence
  /// worth saying out loud: eighteen days in, and the money is at day
  /// twenty-six.
  ///
  /// Null without a limit, and capped at the month's length so it never
  /// claims a day that does not exist.
  double? get spentAsDays {
    final target = limit;
    if (target == null || target <= 0) return null;
    return ((spent / target) * daysInMonth).clamp(0, daysInMonth.toDouble());
  }

  /// How much of the limit has gone, as a fraction.
  double? get shareOfLimit {
    final target = limit;
    if (target == null || target <= 0) return null;
    return spent / target;
  }

  PaceVerdict get verdict {
    final expected = expectedByNow;
    final target = limit;
    if (expected == null || target == null) return PaceVerdict.noLimit;

    if (spent >= target) return PaceVerdict.over;
    // A tenth either side, so an ordinary month does not report a verdict
    // every time a loaf of bread is bought.
    if (spent > expected * 1.1) return PaceVerdict.ahead;
    if (spent < expected * 0.9) return PaceVerdict.comfortable;
    return PaceVerdict.onTrack;
  }

  /// Whether this is worth putting in front of the user unprompted.
  ///
  /// Being comfortably under budget is good news that nobody needs a
  /// notification about.
  bool get isWorthSaying =>
      verdict == PaceVerdict.ahead || verdict == PaceVerdict.over;
}

/// Days in a month, without pulling in a date library for one calculation.
abstract final class DateUtilsLite {
  const DateUtilsLite._();

  /// Day zero of the next month is the last day of this one, which is also
  /// how it handles February in a leap year without a rule for it.
  static int daysIn(int year, int month) => DateTime(year, month + 1, 0).day;
}
