/// Type of alert generated from messages
enum AlertType {
  transaction,
  expiry,
  exhausted,

  /// The month's spending against the limit the user set for it.
  budget,
  security,
  lowBalance,
  unknown;

  static AlertType fromString(String? value) {
    if (value == null) return AlertType.unknown;
    switch (value.toLowerCase().trim()) {
      case 'budget':
        return AlertType.budget;
      case 'transaction':
        return AlertType.transaction;
      case 'expiry':
        return AlertType.expiry;
      case 'exhausted':
        return AlertType.exhausted;
      case 'security':
        return AlertType.security;
      case 'low_balance':
      case 'lowbalance':
        return AlertType.lowBalance;
      default:
        return AlertType.unknown;
    }
  }
}

/// Alert notification record for time-sensitive or critical updates
class AlertRecord {
  final String id;
  final String? messageId;
  final AlertType alertType;
  final String title;
  final String description;
  final int priority; // 1 = info, 2 = warning, 3 = critical
  final bool isRead;
  final DateTime createdAt;

  const AlertRecord({
    required this.id,
    this.messageId,
    required this.alertType,
    required this.title,
    required this.description,
    this.priority = 1,
    this.isRead = false,
    required this.createdAt,
  });

  AlertRecord copyWith({
    String? id,
    String? messageId,
    AlertType? alertType,
    String? title,
    String? description,
    int? priority,
    bool? isRead,
    DateTime? createdAt,
  }) {
    return AlertRecord(
      id: id ?? this.id,
      messageId: messageId ?? this.messageId,
      alertType: alertType ?? this.alertType,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
