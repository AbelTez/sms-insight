import 'package:flutter_test/flutter_test.dart';
import 'package:sms_insight/features/categories/domain/category_model.dart';
import 'package:sms_insight/features/parsing/domain/transaction_remark.dart';

/// The bodies here are written to exercise the extractor, not copied from a
/// provider: which banks echo a remark, and under which label, has not been
/// confirmed against real messages yet. The labels covered are the ones in
/// common use, and adding another is one entry in the pattern.
void main() {
  group('finding the note', () {
    test('reads a labelled reason', () {
      expect(
        TransactionRemark.extract(
          'You have transferred ETB 1,200.00 to Selam Tesfaye. '
          'Reason: school fee. Your balance is ETB 13,730.50.',
        ),
        'school fee',
      );
    });

    test('accepts the other labels providers use', () {
      for (final label in ['Remark', 'Note', 'Narrative', 'Purpose', 'Memo']) {
        expect(
          TransactionRemark.extract('Transfer complete. $label: taxi fare.'),
          'taxi fare',
          reason: label,
        );
      }
    });

    test('is not fussy about case or spacing', () {
      expect(
        TransactionRemark.extract('Paid. REASON:   monthly   rent.'),
        'monthly rent',
      );
    });

    test('accepts a dash instead of a colon', () {
      expect(TransactionRemark.extract('Paid. Reason - lunch.'), 'lunch');
    });

    test('stops at the end of a line', () {
      expect(
        TransactionRemark.extract('Paid.\nRemark: airtime for mum\nRef: X1'),
        'airtime for mum',
      );
    });

    test('keeps a note that contains a full stop in a figure', () {
      expect(
        TransactionRemark.extract('Paid. Reason: fuel 500.00 birr. Thank you.'),
        'fuel 500.00 birr',
      );
    });
  });

  group('refusing what is not a note', () {
    test('returns nothing when the message has no remark', () {
      expect(
        TransactionRemark.extract(
          'Dear Customer, You have received ETB 4,500.00 from Abebe Kebede.',
        ),
        isNull,
      );
    });

    test('treats a placeholder as no note at all', () {
      for (final empty in ['N/A', 'none', '-', 'NIL', 'null']) {
        expect(
          TransactionRemark.extract('Paid. Reason: $empty.'),
          isNull,
          reason: empty,
        );
      }
    });

    test('refuses a note long enough to be the rest of the receipt', () {
      final runaway = 'Paid. Reason: ${'a' * 120}';

      expect(TransactionRemark.extract(runaway), isNull);
    });

    test('does not match the word inside another word', () {
      expect(
        TransactionRemark.extract('Your seasonal offer: free data'),
        isNull,
      );
    });
  });

  group('guessing a category from the note', () {
    test('finds the obvious ones', () {
      expect(categoryIdForRemark('taxi fare'), 'cat_transport');
      expect(categoryIdForRemark('school fee'), 'cat_education');
      expect(categoryIdForRemark('lunch with Selam'), 'cat_food');
      expect(categoryIdForRemark('monthly rent'), 'cat_rent');
      expect(categoryIdForRemark('equb contribution'), 'cat_savings');
    });

    test('is not case sensitive', () {
      expect(categoryIdForRemark('MONTHLY RENT'), 'cat_rent');
    });

    test('prefers the longer keyword when two match', () {
      // "data" is airtime, but "mobile card" is the longer, more specific
      // phrase and must not lose to a short word matching somewhere else.
      expect(categoryIdForRemark('mobile card'), 'cat_airtime');
    });

    test('says nothing rather than guessing', () {
      expect(categoryIdForRemark('xyz'), isNull);
      expect(categoryIdForRemark(''), isNull);
    });
  });
}
