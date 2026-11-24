import 'package:flutter_test/flutter_test.dart';
import 'package:sms_insight/features/parsing/domain/parser_result.dart';
import 'package:sms_insight/features/parsing/domain/transaction_patterns.dart';

void main() {
  group('reference', () {
    test('reads every wording the providers use', () {
      const cases = {
        'Transaction number: TB123456789.': 'TB123456789',
        'Your transaction number is CKN7H2LQ9P.': 'CKN7H2LQ9P',
        'Trans ID: CB123456. Balance': 'CB123456',
        'Ref FT26327P0QZ4. Your Current': 'FT26327P0QZ4',
        'Transaction ID: ATM26326123.': 'ATM26326123',
      };
      cases.forEach((text, expected) {
        expect(TxPatterns.referenceIn(text), expected, reason: text);
      });
    });

    test('is absent rather than wrong when no reference is stated', () {
      expect(TxPatterns.referenceIn('You have received ETB 50.00.'), isNull);
    });
  });

  group('balance', () {
    test('reads the plain, e-money and bank wordings', () {
      const cases = {
        'Your current balance is ETB 1,250.50.': 125050,
        'Your current E-Money Account balance is ETB 18,230.50.': 1823050,
        'Your Current Balance is ETB 42,110.20.': 4211020,
        'Your new telebirr balance is ETB 898.20.': 89820,
      };
      cases.forEach((text, expected) {
        expect(TxPatterns.amountMatching(text, TxPatterns.balance), expected, reason: text);
      });
    });
  });

  group('fee and VAT', () {
    test('reads fees however they are phrased', () {
      const cases = {
        'Service fee: ETB 2.00': 200,
        'The service fee is ETB 5.00': 500,
        'Service charge of ETB 2.00': 200,
        'Transaction fee: ETB 0.00': 0,
      };
      cases.forEach((text, expected) {
        expect(TxPatterns.amountMatching(text, TxPatterns.fee), expected, reason: text);
      });
    });

    test('reads VAT however it is phrased', () {
      const cases = {
        'VAT: ETB 0.30': 30,
        'VAT(15%) of ETB 0.30.': 30,
        'and 15% VAT on the service fee is ETB 0.75.': 75,
      };
      cases.forEach((text, expected) {
        expect(TxPatterns.amountMatching(text, TxPatterns.vat), expected, reason: text);
      });
    });

    test('does not reach past a sentence for a VAT figure', () {
      // No VAT in this message; the later amount must not be mistaken for one.
      const text = 'Service fee: ETB 2.00. Your current balance is ETB 900.00.';
      expect(TxPatterns.amountMatching(text, TxPatterns.vat), isNull);
    });
  });

  group('date', () {
    test('reads both the ISO and day-first forms', () {
      // Local, because that is how a provider writes a time: no zone marker,
      // meaning the customer's own clock.
      expect(
        TxPatterns.occurredAtIn('on 2026-11-20 14:30:15. Transaction'),
        DateTime(2026, 11, 20, 14, 30, 15),
      );
      expect(
        TxPatterns.occurredAtIn('on 23/11/2026 09:42:11. Your'),
        DateTime(2026, 11, 23, 9, 42, 11),
      );
      expect(
        TxPatterns.occurredAtIn('on 22/11/2026 13:20. Ref'),
        DateTime(2026, 11, 22, 13, 20),
      );
    });
  });

  group('assessTransactionFields', () {
    test('is a clean parse only with a date and a reference', () {
      final assessment = assessTransactionFields(
        occurredAt: DateTime.utc(2026, 11, 23),
        reference: 'TB1',
        reportedBalanceMinor: 100,
      );
      expect(assessment.status, ParseStatus.parsed);
      expect(assessment.warnings, isEmpty);
    });

    test('is partial when the reference is missing, and says so', () {
      final assessment = assessTransactionFields(
        occurredAt: DateTime.utc(2026, 11, 23),
        reference: null,
        reportedBalanceMinor: 100,
      );
      expect(assessment.status, ParseStatus.partial);
      expect(assessment.warnings.single, contains('reference'));
    });

    test('is partial when the date is missing', () {
      final assessment = assessTransactionFields(
        occurredAt: null,
        reference: 'TB1',
        reportedBalanceMinor: 100,
      );
      expect(assessment.status, ParseStatus.partial);
    });

    test('notes a missing balance without calling the parse incomplete', () {
      final assessment = assessTransactionFields(
        occurredAt: DateTime.utc(2026, 11, 23),
        reference: 'TB1',
        reportedBalanceMinor: null,
      );
      expect(assessment.status, ParseStatus.parsed);
      expect(assessment.warnings.single, contains('balance'));
    });
  });
}
