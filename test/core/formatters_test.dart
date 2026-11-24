import 'package:flutter_test/flutter_test.dart';
import 'package:sms_insight/core/formatting/formatters.dart';

void main() {
  group('formatEtb', () {
    test('groups thousands and always shows two decimals', () {
      expect(formatEtb(4500), '4,500.00');
      expect(formatEtb(865.4), '865.40');
      expect(formatEtb(18230.5), '18,230.50');
      expect(formatEtb(0), '0.00');
    });
  });

  group('formatQuantity', () {
    test('drops trailing zeros but keeps real fractions', () {
      expect(formatQuantity(164), '164');
      expect(formatQuantity(3.4), '3.4');
      expect(formatQuantity(0.6), '0.6');
      expect(formatQuantity(12), '12');
    });
  });

  group('formatSmsDate', () {
    final now = DateTime(2026, 11, 23, 12, 0);

    test('labels today and yesterday', () {
      expect(formatSmsDate(DateTime(2026, 11, 23, 9, 42), now: now), 'Today, 9:42 AM');
      expect(
        formatSmsDate(DateTime(2026, 11, 22, 18, 3), now: now),
        'Yesterday, 6:03 PM',
      );
    });

    test('uses day and month within the same year', () {
      expect(formatSmsDate(DateTime(2026, 11, 21, 10, 5), now: now), '21 Nov, 10:05 AM');
    });

    test('includes the year for older messages', () {
      expect(formatSmsDate(DateTime(2025, 12, 1, 8, 0), now: now), '1 Dec 2025, 8:00 AM');
    });
  });

  group('formatExpiry', () {
    test('states expiry on a 12-hour clock', () {
      expect(formatExpiry(DateTime(2026, 11, 26, 23, 59)), '26 Nov 2026, 11:59 PM');
      expect(formatExpiry(DateTime(2026, 11, 24, 6)), '24 Nov 2026, 6:00 AM');
    });
  });

  group('daysUntil', () {
    final now = DateTime(2026, 11, 23, 12, 0);

    test('rounds up so anything still live today counts as a day', () {
      expect(daysUntil(DateTime(2026, 11, 24, 6, 0), now: now), 1);
      expect(daysUntil(DateTime(2026, 11, 26, 23, 59), now: now), 4);
    });

    test('is zero once passed', () {
      expect(daysUntil(DateTime(2026, 11, 23, 11, 0), now: now), 0);
    });
  });

  test('formatDaysLeft reads naturally and marks expiry', () {
    expect(formatDaysLeft(1), 'Expires in 1 day');
    expect(formatDaysLeft(3), 'Expires in 3 days');
    expect(formatDaysLeft(0), 'Expired');
  });
}
