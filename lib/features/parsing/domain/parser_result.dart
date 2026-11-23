import '../../messages/domain/sms_message.dart';
import '../../transactions/domain/transaction_model.dart';
import '../../packages/domain/package_model.dart';
import '../../alerts/domain/alert_model.dart';

/// Supported SMS Service Providers
enum ProviderType {
  cbe,
  telebirr,
  ethioTelecom,
  unknown;

  static ProviderType fromString(String? value) {
    if (value == null) return ProviderType.unknown;
    final lower = value.toLowerCase().trim();
    if (lower == 'cbe' || lower.contains('commercial bank')) {
      return ProviderType.cbe;
    }
    if (lower == 'telebirr' || lower.contains('telebirr')) {
      return ProviderType.telebirr;
    }
    if (lower == 'ethio telecom' ||
        lower == 'ethiotelecom' ||
        lower.contains('ethio')) {
      return ProviderType.ethioTelecom;
    }
    return ProviderType.unknown;
  }
}

/// Category classification of incoming messages
enum MessageCategory {
  financial,
  telecom,
  security,
  promotional,
  general,
  unknown,
}

/// Granular type of message
enum MessageType {
  moneyReceived,
  moneySent,
  accountDebit,
  payment,
  refund,
  packagePurchased,
  packageBalance,
  packageExpired,
  packageExhausted,
  lowBalance,
  securityAlert,
  unknown,
}

/// Parsing outcome status
enum ParseStatus {
  parsed,
  partial,
  unrecognized,
  failed,
}

/// Contract for all provider-specific SMS parsers
abstract interface class SmsParser {
  ProviderType get provider;
  String get version;

  /// Returns true if this parser can handle the given message
  bool canParse(SmsMessage message);

  /// Executes parsing on the message
  ParseResult parse(SmsMessage message);
}

/// Result of parsing an SMS message
class ParseResult {
  final ParseStatus status;
  final ProviderType provider;
  final MessageCategory category;
  final MessageType messageType;
  final String parserVersion;
  final ParsedTransaction? transaction;
  final List<ParsedPackage> packages;
  final AlertRecord? alert;
  final List<String> warnings;
  final DateTime parsedAt;

  const ParseResult({
    required this.status,
    required this.provider,
    required this.category,
    required this.messageType,
    required this.parserVersion,
    this.transaction,
    this.packages = const [],
    this.alert,
    this.warnings = const [],
    required this.parsedAt,
  });

  /// Factory for unrecognized messages
  factory ParseResult.unrecognized({
    required ProviderType provider,
    required String parserVersion,
    List<String> warnings = const [],
  }) {
    return ParseResult(
      status: ParseStatus.unrecognized,
      provider: provider,
      category: MessageCategory.unknown,
      messageType: MessageType.unknown,
      parserVersion: parserVersion,
      warnings: warnings,
      parsedAt: DateTime.now().toUtc(),
    );
  }

  /// Factory for failed parse attempts with critical errors
  factory ParseResult.failed({
    required ProviderType provider,
    required String parserVersion,
    required String error,
  }) {
    return ParseResult(
      status: ParseStatus.failed,
      provider: provider,
      category: MessageCategory.unknown,
      messageType: MessageType.unknown,
      parserVersion: parserVersion,
      warnings: [error],
      parsedAt: DateTime.now().toUtc(),
    );
  }
}
