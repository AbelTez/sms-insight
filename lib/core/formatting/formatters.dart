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

/// Whole days until [when], rounded up, so "expires in 1 day" covers anything
/// still live today.
int daysUntil(DateTime when, {DateTime? now}) {
  final reference = now ?? DateTime.now();
  if (!when.isAfter(reference)) return 0;
  return (when.difference(reference).inMinutes / (60 * 24)).ceil();
}

String formatDaysLeft(int days) {
  if (days <= 0) return 'Expired';
  return 'Expires in $days ${days == 1 ? 'day' : 'days'}';
}

final DateFormat _headerDate = DateFormat('EEEE, d MMMM');

String formatHeaderDate(DateTime when) => _headerDate.format(when.toLocal());

final DateFormat _monthLabel = DateFormat('MMMM yyyy');

String formatMonthLabel(DateTime when) => _monthLabel.format(when.toLocal());
