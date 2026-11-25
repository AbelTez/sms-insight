import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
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

  group('time zones', () {
    // Instants are stored as UTC. On a phone east of Greenwich a message
    // received late in the UTC evening belongs to the next local day, and
    // rendering the UTC wall clock showed it hours in the past, on the wrong
    // date. Written zone-independently so it holds wherever it runs.
    test('renders a stored UTC instant on the phone clock', () {
      final instant = DateTime.utc(2026, 11, 24, 22, 40);
      final local = instant.toLocal();

      expect(
        formatSmsDate(instant, now: local),
        'Today, ${DateFormat('h:mm a').format(local)}',
      );
    });

    test('expiry is stated on the phone clock too', () {
      final instant = DateTime.utc(2026, 11, 26, 20, 59);

      expect(
        formatExpiry(instant),
        DateFormat('d MMM yyyy, h:mm a').format(instant.toLocal()),
      );
    });

    test('a local time is left alone', () {
      final local = DateTime(2026, 11, 25, 9, 42);
      expect(formatSmsDate(local, now: local), 'Today, 9:42 AM');
    });
  });

  group('formatExpiry', () {
    test('states expiry on a 12-hour clock', () {
      expect(formatExpiry(DateTime(2026, 11, 26, 23, 59)), '26 Nov 2026, 11:59 PM');
      expect(formatExpiry(DateTime(2026, 11, 24, 6)), '24 Nov 2026, 6:00 AM');
    });
  });

  group('counting down to expiry', () {
    final now = DateTime(2026, 11, 23, 12, 0);

    test('counts calendar days, not elapsed hours', () {
      // The old rounding made this four, because 3.4 days became 4. Someone
      // reading it counts the nights: the 26th is three days from the 23rd.
      expect(daysUntil(DateTime(2026, 11, 26, 23, 59), now: now), 3);
      expect(daysUntil(DateTime(2026, 11, 24, 6, 0), now: now), 1);
      expect(daysUntil(DateTime(2026, 11, 23, 23, 59), now: now), 0);
    });

    test('an expiry already past counts as behind us', () {
      expect(daysUntil(DateTime(2026, 11, 22, 23, 0), now: now), -1);
      expect(hasExpired(DateTime(2026, 11, 23, 11, 0), now: now), isTrue);
      expect(hasExpired(DateTime(2026, 11, 23, 13, 0), now: now), isFalse);
    });

    test('names the day instead of leaving a bare count', () {
      expect(formatDaysLeft(DateTime(2026, 11, 23, 23, 59), now: now), 'Expires today');
      expect(formatDaysLeft(DateTime(2026, 11, 24, 6, 0), now: now), 'Expires tomorrow');
      expect(formatDaysLeft(DateTime(2026, 11, 26, 23, 59), now: now), 'Expires in 3 days');
    });

    test('says expired once the moment has passed, even today', () {
      expect(formatDaysLeft(DateTime(2026, 11, 23, 11, 0), now: now), 'Expired');
      expect(formatDaysLeft(DateTime(2026, 11, 20, 8, 0), now: now), 'Expired');
    });

    test('the compact form fits a card corner', () {
      expect(formatDaysLeftShort(DateTime(2026, 11, 23, 23, 59), now: now), 'Today');
      expect(formatDaysLeftShort(DateTime(2026, 11, 24, 6, 0), now: now), '1d');
      expect(formatDaysLeftShort(DateTime(2026, 11, 26, 23, 59), now: now), '3d');
      expect(formatDaysLeftShort(DateTime(2026, 11, 22, 8, 0), now: now), 'Expired');
    });
  });

}
