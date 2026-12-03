import 'package:intl/intl.dart';

/// Formats an amount the way the design does: grouped thousands and always two
/// decimals, with the currency shown separately by the caller.
final NumberFormat _etb = NumberFormat('#,##0.00', 'en_US');

String formatEtb(num value) => _etb.format(value);

/// Formats a resource quantity. Telecom amounts are fractional (3.4 GB) but
/// counts are not (164 SMS), so trailing zeros are dropped.
String formatQuantity(num value) {
  if (value == value.roundToDouble()) return value.toInt().toString();
  return NumberFormat('#,##0.##', 'en_US').format(value);
}

// 12-hour clock: the providers write their own timestamps this way and it is
// what people here read, so the app should not translate into 24-hour.
final DateFormat _timeOfDay = DateFormat('h:mm a');
final DateFormat _dayAndTime = DateFormat('d MMM, h:mm a');
final DateFormat _fullStamp = DateFormat('d MMM yyyy, h:mm a');

/// Relative stamps: "Today, 9:42 AM", "Yesterday, 6:03 PM", "21 Nov, 10:05 AM".
///
/// Timestamps are stored as UTC instants, so everything is converted to the
/// phone's zone before it is read. Without that, a message received at 1 AM
/// in Addis shows as the previous evening.
String formatSmsDate(DateTime utcOrLocal, {DateTime? now}) {
  final when = utcOrLocal.toLocal();
  final reference = (now ?? DateTime.now()).toLocal();
  final day = DateTime(when.year, when.month, when.day);
  final today = DateTime(reference.year, reference.month, reference.day);
  final difference = today.difference(day).inDays;

  if (difference == 0) return 'Today, ${_timeOfDay.format(when)}';
  if (difference == 1) return 'Yesterday, ${_timeOfDay.format(when)}';
  if (when.year == reference.year) return _dayAndTime.format(when);
  return _fullStamp.format(when);
}

/// Absolute stamp used for expiry, where ambiguity is not acceptable.
String formatExpiry(DateTime when) => _fullStamp.format(when.toLocal());

/// Calendar days from today until [when], in the phone's own zone.
///
/// Counted between dates rather than as elapsed hours. Rounding fractional
/// hours up meant a package expiring on the 26th read as four days away on
/// the 23rd, because 3.4 days became 4. People count the nights in between,
/// so tomorrow is one day whatever the clock says.
int daysUntil(DateTime when, {DateTime? now}) {
  final reference = (now ?? DateTime.now()).toLocal();
  final target = when.toLocal();
  final today = DateTime(reference.year, reference.month, reference.day);
  final day = DateTime(target.year, target.month, target.day);
  return day.difference(today).inDays;
}

/// Whether the moment has already passed.
///
/// Separate from [daysUntil] because a package expiring at 23:59 tonight and
/// one that lapsed at 09:00 this morning are both zero days away, and only
/// one of them is still usable.
bool hasExpired(DateTime when, {DateTime? now}) {
  return !when.toLocal().isAfter((now ?? DateTime.now()).toLocal());
}

/// "Expired", "Expires today", "Expires tomorrow", "Expires in 3 days".
///
/// Named days rather than a bare count: "in 1 day" leaves the reader working
/// out whether that means tonight or tomorrow.
String formatDaysLeft(DateTime when, {DateTime? now}) {
  if (hasExpired(when, now: now)) return 'Expired';

  final days = daysUntil(when, now: now);
  return switch (days) {
    <= 0 => 'Expires today',
    1 => 'Expires tomorrow',
    _ => 'Expires in $days days',
  };
}

/// The compact form for a card corner: "Today", "1d", "3d".
String formatDaysLeftShort(DateTime when, {DateTime? now}) {
  if (hasExpired(when, now: now)) return 'Expired';

  final days = daysUntil(when, now: now);
  return days <= 0 ? 'Today' : '${days}d';
}

final DateFormat _headerDate = DateFormat('EEEE, d MMMM');

String formatHeaderDate(DateTime when) => _headerDate.format(when.toLocal());

final DateFormat _monthLabel = DateFormat('MMMM yyyy');

String formatMonthLabel(DateTime when) => _monthLabel.format(when.toLocal());

/// "10:00 PM" from minutes since midnight.
String formatMinuteOfDay(int minutesFromMidnight) {
  final hour = (minutesFromMidnight ~/ 60) % 24;
  final minute = minutesFromMidnight % 60;
  return _timeOfDay.format(DateTime(2000, 1, 1, hour, minute));
}

/// Shown in place of a money figure while amounts are covered.
///
/// A fixed width, deliberately: dots that follow the length of the number
/// would announce whether a balance is in the hundreds or the hundreds of
/// thousands, which is most of what someone reading over a shoulder wants
/// to know.
const String hiddenMoney = '••••••';
