import 'package:flutter_test/flutter_test.dart';
import 'package:sms_insight/features/budget/domain/spending_pace.dart';

/// Thirty-day November and thirty-one-day December, so the month length is
/// never accidentally the same number as the day.
void main() {
  SpendingPace pace({
    required double spent,
    double? limit,
    int day = 15,
    int month = 11,
  }) {
    return SpendingPace(
      spent: spent,
      limit: limit,
      now: DateTime(2026, month, day, 12),
    );
  }

  group('without a limit', () {
    test('has no verdict to give', () {
      final month = pace(spent: 9000);

      expect(month.verdict, PaceVerdict.noLimit);
      expect(month.expectedByNow, isNull);
      expect(month.remaining, isNull);
      expect(month.spentAsDays, isNull);
      expect(month.isWorthSaying, isFalse);
    });

    test('still projects where the month is heading', () {
      // Half the month gone, 5,000 spent.
      final month = pace(spent: 5000, day: 15);

      expect(month.projected, closeTo(10000, 1));
    });
  });

  group('the month so far', () {
    test('counts today as spent, so day one is not already behind', () {
      final month = pace(spent: 0, limit: 3000, day: 1);

      // A thirtieth of the limit is available on the first, rather than
      // nothing until the day is over.
      expect(month.monthElapsed, closeTo(1 / 30, 0.001));
      expect(month.expectedByNow, closeTo(100, 1));
      expect(month.verdict, PaceVerdict.comfortable);
    });

    test('knows how much is left', () {
      final month = pace(spent: 1200, limit: 3000);

      expect(month.remaining, 1800);
    });

    test('reports the limit gone as a negative remainder', () {
      final month = pace(spent: 3500, limit: 3000);

      expect(month.remaining, -500);
    });
  });

  group('the verdict', () {
    test('is comfortable when the money is slower than the month', () {
      // Half the month gone, a fifth of the limit spent.
      final month = pace(spent: 600, limit: 3000, day: 15);

      expect(month.verdict, PaceVerdict.comfortable);
      expect(month.isWorthSaying, isFalse);
    });

    test('is on track within a tenth either way', () {
      // Half the month, half the limit.
      final month = pace(spent: 1500, limit: 3000, day: 15);

      expect(month.verdict, PaceVerdict.onTrack);
      // Good news nobody needs a notification about.
      expect(month.isWorthSaying, isFalse);
    });

    test('does not call a loaf of bread an overspend', () {
      // Five percent ahead of pace: inside the tolerance, deliberately.
      final month = pace(spent: 1575, limit: 3000, day: 15);

      expect(month.verdict, PaceVerdict.onTrack);
    });

    test('is ahead when the money is faster than the month', () {
      // Half the month, three quarters of the limit.
      final month = pace(spent: 2250, limit: 3000, day: 15);

      expect(month.verdict, PaceVerdict.ahead);
      expect(month.isWorthSaying, isTrue);
    });

    test('is over once the limit is reached, not after it', () {
      expect(pace(spent: 3000, limit: 3000).verdict, PaceVerdict.over);
      expect(pace(spent: 3001, limit: 3000).verdict, PaceVerdict.over);
    });

    test('is over even on the last day, when pace would say on track', () {
      final month = pace(spent: 3000, limit: 3000, day: 30);

      // Spending the whole limit by the end is arithmetically "on pace" and
      // is still the thing the user asked to be told about.
      expect(month.verdict, PaceVerdict.over);
    });
  });

  group('the sentence worth saying', () {
    test('turns money into the day of the month it has reached', () {
      // Fifteen days into a thirty-day month, 80% of the limit gone.
      final month = pace(spent: 2400, limit: 3000, day: 15);

      expect(month.dayOfMonth, 15);
      expect(month.spentAsDays, closeTo(24, 0.001));
    });

    test('never claims a day the month does not have', () {
      final month = pace(spent: 9000, limit: 3000, day: 15);

      expect(month.spentAsDays, 30);
    });

    test('says nothing when the limit is zero', () {
      final month = pace(spent: 500, limit: 0);

      expect(month.spentAsDays, isNull);
      expect(month.shareOfLimit, isNull);
    });
  });

  group('the projection', () {
    test('is what the month costs at this rate', () {
      final month = pace(spent: 1000, limit: 3000, day: 10);

      // A third of the month, 1,000 spent.
      expect(month.projected, closeTo(3000, 1));
    });

    test('uses the real length of the month', () {
      final november = pace(spent: 1000, day: 15, month: 11);
      final december = pace(spent: 1000, day: 15, month: 12);

      expect(november.daysInMonth, 30);
      expect(december.daysInMonth, 31);
      expect(december.projected, greaterThan(november.projected!));
    });

    test('handles February in a leap year without a rule for it', () {
      final leap = SpendingPace(
        spent: 100,
        limit: null,
        now: DateTime(2028, 2, 10),
      );

      expect(leap.daysInMonth, 29);
    });
  });
}
