import 'package:flutter_test/flutter_test.dart';
import 'package:sms_insight/core/formatting/formatters.dart';
import 'package:sms_insight/features/advice/domain/monthly_advice.dart';
import 'package:sms_insight/features/insights/domain/monthly_insights.dart';

/// The advice is the one place the app speaks in sentences, so these tests
/// are mostly about what it refuses to say.
void main() {
  final december = DateTime(2026, 12);

  CategorySpend category(
    String name,
    double spent, {
    double? previous,
    String? id,
    bool uncategorised = false,
  }) {
    return CategorySpend(
      categoryId: uncategorised ? null : (id ?? 'cat_${name.toLowerCase()}'),
      name: uncategorised ? 'Uncategorised' : name,
      colorValue: 0xFF000000,
      iconKey: 'other',
      spent: spent,
      count: 1,
      previousSpent: previous,
    );
  }

  MonthlyInsights month({
    double sent = 5000,
    double received = 9000,
    double? previousSent = 4000,
    List<CategorySpend> categories = const [],
    int transactionCount = 10,
  }) {
    return MonthlyInsights(
      month: december,
      received: received,
      sent: sent,
      transactionCount: transactionCount,
      counterparties: const [],
      providers: const [],
      categories: categories,
      previousSent: previousSent,
      previousReceived: 9000,
    );
  }

  group('when there is not enough to go on', () {
    test('says so rather than inventing a month', () {
      final advice = MonthlyAdvice.from(
        insights: month(transactionCount: 0, sent: 0),
      );

      expect(advice.gap, AdviceGap.noHistory);
      expect(advice.hasAdvice, isFalse);
      expect(advice.notes, isEmpty);
    });

    test('waits for a second month before comparing anything', () {
      final advice = MonthlyAdvice.from(
        insights: month(previousSent: null),
      );

      // Every sentence it has is a comparison. With one month there is
      // nothing to compare against, and a confident guess here is how a
      // feature like this stops being read.
      expect(advice.gap, AdviceGap.needsAnotherMonth);
      expect(advice.notes, isEmpty);
    });
  });

  group('the month against the one before', () {
    test('says it went up, and by how much', () {
      final advice = MonthlyAdvice.from(
        insights: month(sent: 6000, previousSent: 4000),
      );

      final note = advice.notes.first;
      expect(note.text, contains('more than the month before'));
      expect(note.amount, 2000);
      expect(note.tone, AdviceTone.warning);
    });

    test('says it went down, and treats that as good', () {
      final advice = MonthlyAdvice.from(
        insights: month(sent: 3000, previousSent: 4000),
      );

      final note = advice.notes.first;
      expect(note.text, contains('less than the month before'));
      expect(note.amount, 1000);
      expect(note.tone, AdviceTone.good);
    });

    test('calls a small difference what it is: about the same', () {
      // Two percent. Not a trend.
      final advice = MonthlyAdvice.from(
        insights: month(sent: 4080, previousSent: 4000),
      );

      expect(advice.notes.first.text, contains('about the same'));
      expect(advice.notes.first.tone, AdviceTone.neutral);
    });
  });

  group('against the limit', () {
    test('says nothing when none was set', () {
      final advice = MonthlyAdvice.from(insights: month());

      expect(
        advice.notes.any((note) => note.text.contains('limit')),
        isFalse,
      );
    });

    test('reports going over it', () {
      final advice = MonthlyAdvice.from(
        insights: month(sent: 5000),
        limit: 4000,
      );

      final note = advice.notes.firstWhere((n) => n.text.contains('limit'));
      expect(note.text, contains('over the limit'));
      expect(note.amount, 1000);
      expect(note.tone, AdviceTone.warning);
    });

    test('reports staying inside it', () {
      final advice = MonthlyAdvice.from(
        insights: month(sent: 3000),
        limit: 4000,
      );

      final note = advice.notes.firstWhere((n) => n.text.contains('limit'));
      expect(note.text, contains('inside the limit'));
      expect(note.amount, 1000);
      expect(note.tone, AdviceTone.good);
    });
  });

  group('where the money went', () {
    test('names the biggest category with its share', () {
      final advice = MonthlyAdvice.from(
        insights: month(
          sent: 5000,
          categories: [
            category('Rent', 3000, previous: 3000),
            category('Food', 2000, previous: 2000),
          ],
        ),
      );

      final note = advice.notes.firstWhere((n) => n.text.contains('Rent'));
      expect(note.text, contains('60%'));
      expect(note.amount, 3000);
    });

    test('does not name uncategorised as the thing money went on', () {
      final advice = MonthlyAdvice.from(
        insights: month(
          sent: 5000,
          categories: [
            category('', 4000, previous: 4000, uncategorised: true),
            category('Rent', 1000, previous: 1000),
          ],
        ),
      );

      // "Most of it went on Uncategorised" is not advice.
      final note = advice.notes.firstWhere(
        (n) => n.text.contains('Most of it went on'),
      );
      expect(note.text, contains('Rent'));
    });
  });

  group('the one suggestion it makes', () {
    test('names the category that grew most, and what going back is worth', () {
      final advice = MonthlyAdvice.from(
        insights: month(
          sent: 6000,
          previousSent: 4000,
          categories: [
            category('Transport', 2500, previous: 500),
            category('Rent', 3500, previous: 3500),
          ],
        ),
      );

      final note = advice.notes.firstWhere((n) => n.text.contains('rose the most'));
      expect(note.text, contains('Transport'));
      // The proposal is last month's own level, because it was affordable:
      // it was already paid for once.
      expect(note.amount, 2000);
    });

    test('stays quiet about a rise too small to be worth acting on', () {
      final advice = MonthlyAdvice.from(
        insights: month(
          sent: 6000,
          previousSent: 5900,
          categories: [
            category('Transport', 600, previous: 500),
            category('Rent', 5400, previous: 5400),
          ],
        ),
      );

      // A hundred birr out of six thousand frees nothing worth a sentence.
      expect(
        advice.notes.any((n) => n.text.contains('rose the most')),
        isFalse,
      );
    });

    test('stays quiet when nothing rose', () {
      final advice = MonthlyAdvice.from(
        insights: month(
          sent: 3000,
          previousSent: 5000,
          categories: [category('Rent', 3000, previous: 5000)],
        ),
      );

      expect(
        advice.notes.any((n) => n.text.contains('rose the most')),
        isFalse,
      );
    });
  });

  group('how far the figures can be trusted', () {
    test('warns when much of the month was never filed', () {
      final advice = MonthlyAdvice.from(
        insights: month(
          sent: 5000,
          categories: [
            category('', 2000, previous: 0, uncategorised: true),
            category('Rent', 3000, previous: 3000),
          ],
        ),
      );

      final caveat = advice.notes.last;
      expect(caveat.tone, AdviceTone.caveat);
      expect(caveat.text, contains('40%'));
      // Last, because it is a caveat on everything above it.
      expect(advice.notes.indexOf(caveat), advice.notes.length - 1);
    });

    test('says nothing when nearly all of it was filed', () {
      final advice = MonthlyAdvice.from(
        insights: month(
          sent: 5000,
          categories: [
            category('', 100, previous: 0, uncategorised: true),
            category('Rent', 4900, previous: 4900),
          ],
        ),
      );

      expect(
        advice.notes.any((n) => n.tone == AdviceTone.caveat),
        isFalse,
      );
    });
  });

  test('no sentence spells out the money it carries', () {
    final advice = MonthlyAdvice.from(
      insights: month(
        sent: 6000,
        previousSent: 4000,
        categories: [category('Transport', 2500, previous: 500)],
      ),
      limit: 5000,
    );

    // The amount travels beside the sentence rather than inside it, so the
    // eye can cover it like every other figure in the app. A share of the
    // month is not a figure of that kind and is allowed to stay in the text.
    for (final note in advice.notes.where((n) => n.amount != null)) {
      expect(note.text, isNot(contains(formatEtb(note.amount!))));
    }
  });
}
