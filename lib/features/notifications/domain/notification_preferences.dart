/// How the user wants to be told about things.
class NotificationPreferences {
  const NotificationPreferences({
    this.transactionAlerts = true,
    this.expiryReminders = true,
    this.hideAmounts = true,
    this.quietHoursEnabled = false,
    this.quietHoursStartMinute = 22 * 60,
    this.quietHoursEndMinute = 7 * 60,
  });

  final bool transactionAlerts;
  final bool expiryReminders;

  /// Whether a notification may name amounts and counterparties.
  final bool hideAmounts;

  final bool quietHoursEnabled;

  /// Minutes from midnight, local time.
  final int quietHoursStartMinute;
  final int quietHoursEndMinute;

  /// Whether [at] falls inside quiet hours.
  ///
  /// Handles a window that crosses midnight, which the usual one does:
  /// 22:00 to 07:00 is quiet on both sides of the date change, and treating
  /// it as a simple range would make it quiet all day instead.
  bool isQuietAt(DateTime at) {
    if (!quietHoursEnabled) return false;

    final minute = at.hour * 60 + at.minute;
    if (quietHoursStartMinute == quietHoursEndMinute) return false;

    if (quietHoursStartMinute < quietHoursEndMinute) {
      return minute >= quietHoursStartMinute && minute < quietHoursEndMinute;
    }
    return minute >= quietHoursStartMinute || minute < quietHoursEndMinute;
  }

  NotificationPreferences copyWith({
    bool? transactionAlerts,
    bool? expiryReminders,
    bool? hideAmounts,
    bool? quietHoursEnabled,
    int? quietHoursStartMinute,
    int? quietHoursEndMinute,
  }) {
    return NotificationPreferences(
      transactionAlerts: transactionAlerts ?? this.transactionAlerts,
      expiryReminders: expiryReminders ?? this.expiryReminders,
      hideAmounts: hideAmounts ?? this.hideAmounts,
      quietHoursEnabled: quietHoursEnabled ?? this.quietHoursEnabled,
      quietHoursStartMinute: quietHoursStartMinute ?? this.quietHoursStartMinute,
      quietHoursEndMinute: quietHoursEndMinute ?? this.quietHoursEndMinute,
    );
  }
}
