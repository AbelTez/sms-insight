/// Type of telecom resource
enum ResourceType {
  data,
  voice,
  sms,
  nightData,
  other;

  static ResourceType fromString(String? value) {
    if (value == null) return ResourceType.other;
    final lower = value.toLowerCase().trim();
    if (lower.contains('data') || lower.contains('internet') || lower == 'mb' || lower == 'gb') {
      return ResourceType.data;
    }
    if (lower.contains('voice') || lower.contains('min') || lower.contains('call')) {
      return ResourceType.voice;
    }
    if (lower.contains('sms') || lower.contains('message')) {
      return ResourceType.sms;
    }
    if (lower.contains('night')) {
      return ResourceType.nightData;
    }
    return ResourceType.other;
  }
}

/// Lifecycle of a package instance, as far as messages have revealed it.
enum PackageStatus {
  active,
  expired,
  exhausted,
  unknown;

  static PackageStatus fromString(String? value) {
    return switch (value?.toLowerCase().trim()) {
      'active' => PackageStatus.active,
      'expired' => PackageStatus.expired,
      'exhausted' => PackageStatus.exhausted,
      _ => PackageStatus.unknown,
    };
  }
}

/// Represents an observed telecom package / resource balance
class ParsedPackage {
  final String id;
  final String? packageInstanceId;
  final String messageId;
  final ResourceType resourceType;
  final double remainingAmount;
  final String unit; // "MB", "GB", "MIN", "SMS"
  final DateTime observedAt;
  final DateTime? expiresAt;
  final String? packageName;
  final DateTime createdAt;

  const ParsedPackage({
    required this.id,
    this.packageInstanceId,
    required this.messageId,
    required this.resourceType,
    required this.remainingAmount,
    required this.unit,
    required this.observedAt,
    this.expiresAt,
    this.packageName,
    required this.createdAt,
  });

  /// True if resource is expired based on current time
  bool isExpired([DateTime? now]) {
    if (expiresAt == null) return false;
    return (now ?? DateTime.now()).isAfter(expiresAt!);
  }

  ParsedPackage copyWith({
    String? id,
    String? packageInstanceId,
    String? messageId,
    ResourceType? resourceType,
    double? remainingAmount,
    String? unit,
    DateTime? observedAt,
    DateTime? expiresAt,
    String? packageName,
    DateTime? createdAt,
  }) {
    return ParsedPackage(
      id: id ?? this.id,
      packageInstanceId: packageInstanceId ?? this.packageInstanceId,
      messageId: messageId ?? this.messageId,
      resourceType: resourceType ?? this.resourceType,
      remainingAmount: remainingAmount ?? this.remainingAmount,
      unit: unit ?? this.unit,
      observedAt: observedAt ?? this.observedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      packageName: packageName ?? this.packageName,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
