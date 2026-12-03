import 'package:flutter_test/flutter_test.dart';
import 'package:sms_insight/features/parsing/domain/normalization_utils.dart';

void main() {
  group('NormalizationUtils', () {
    test('normalizeText cleans whitespace and CRLF', () {
      const input = '  Hello \r\n  world\t\u00A0again!  ';
      final result = NormalizationUtils.normalizeText(input);
      expect(result, 'Hello \n world again!');
    });

    test('parseAmountToMinor parses currency representations to minor integer units', () {
      expect(NormalizationUtils.parseAmountToMinor('1,250.50'), 125050);
      expect(NormalizationUtils.parseAmountToMinor('ETB 500.00'), 50000);
      expect(NormalizationUtils.parseAmountToMinor('35.00 Birr'), 3500);
      expect(NormalizationUtils.parseAmountToMinor('Br 0.87'), 87);
      expect(NormalizationUtils.parseAmountToMinor('0.08'), 8);
      expect(NormalizationUtils.parseAmountToMinor(''), isNull);
    });

    test('parseDateTime handles ISO and Ethiopian banking formats', () {
      final isoDate = NormalizationUtils.parseDateTime('2026-11-20 14:30:15');
      expect(isoDate, DateTime(2026, 11, 20, 14, 30, 15));

      final dmyDateWithAt = NormalizationUtils.parseDateTime('22/11/2026 at 11:20:45');
      expect(dmyDateWithAt, DateTime(2026, 11, 22, 11, 20, 45));

      final dmyDate = NormalizationUtils.parseDateTime('22/11/2026 10:30');
      expect(dmyDate, DateTime(2026, 11, 22, 10, 30, 0));
    });

    test('reads a 12-hour clock, including noon and midnight', () {
      expect(
        NormalizationUtils.parseDateTime('08/07/2026 05:31:40 PM'),
        DateTime(2026, 7, 8, 17, 31, 40),
      );
      // The two the hour arithmetic gets wrong if written carelessly.
      expect(
        NormalizationUtils.parseDateTime('08/07/2026 12:30:00 AM'),
        DateTime(2026, 7, 8, 0, 30),
      );
      expect(
        NormalizationUtils.parseDateTime('08/07/2026 12:30:00 PM'),
        DateTime(2026, 7, 8, 12, 30),
      );
    });

    test('maskPhoneNumber keeps existing masking or masks middle digits', () {
      expect(NormalizationUtils.maskPhoneNumber('2519****1234'), '2519****1234');
      expect(NormalizationUtils.maskPhoneNumber('+2519****1234'), '+2519****1234');
      expect(NormalizationUtils.maskPhoneNumber('0911223344'), '0911****3344');
      expect(NormalizationUtils.maskPhoneNumber('+251911223344'), '+251****3344');
    });

    test('generateFingerprint creates deterministic sha256', () {
      final dt = DateTime.utc(2026, 11, 20, 14, 30, 15);
      final fp1 = NormalizationUtils.generateFingerprint('telebirr', dt, 'Test message');
      final fp2 = NormalizationUtils.generateFingerprint('telebirr', dt, 'Test  message ');
      expect(fp1, fp2);
      expect(fp1.length, 64);
    });
  });
}
