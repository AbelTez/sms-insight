import '../../messages/domain/sms_message.dart';
import 'message_source.dart';
import 'provider_directory.dart';
import '../../transactions/domain/transaction_model.dart';
import '../../packages/domain/package_model.dart';
import '../../alerts/domain/alert_model.dart';

/// Supported SMS Service Providers
enum ProviderType {
  cbe,

  /// CBE Birr is a separate wallet from a CBE bank account, with its own
  /// balance, so it is its own provider rather than a CBE template.
  cbeBirr,
  telebirr,
  ethioTelecom,
  boa,
  dashen,
  enat,
  unknown;

  static ProviderType fromString(String? value) {
    if (value == null) return ProviderType.unknown;
    final lower = value.toLowerCase().trim();
    // Checked before CBE: "cbebirr" contains "cbe".
    if (lower.replaceAll(RegExp(r'[^a-z]'), '').contains('cbebirr')) {
      return ProviderType.cbeBirr;
    }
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
    if (lower == 'boa' || lower.contains('abyssinia')) {
      return ProviderType.boa;
    }
    if (lower.contains('dashen')) return ProviderType.dashen;
    if (lower.contains('enat')) return ProviderType.enat;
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

  /// How the message reached the app.
  final MessageSource source;

  /// How the provider was established.
  final ProviderConfidence providerConfidence;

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
    // Defaults are the untrusted ones on purpose: a result only becomes
    // trustworthy by being told where it came from, never by omission.
    this.source = MessageSource.manualImport,
    this.providerConfidence = ProviderConfidence.none,
  });

  /// Whether this result's origin allows it to be stored as history and
  /// counted in totals.
  ///
  /// Requires both halves: the platform receiver delivered it, and the
  /// originating address matched a known provider address. Parsed content
  /// alone is never enough, because body text can be written by anyone.
  bool get isProvenanceTrusted =>
      source.isTrustedForAnalytics &&
      providerConfidence == ProviderConfidence.verifiedSender;

  /// True when this result may be recorded: trusted origin and the parser
  /// actually understood something.
  bool get mayEnterAnalytics =>
      isProvenanceTrusted &&
      (status == ParseStatus.parsed || status == ParseStatus.partial);

  /// Returns a copy stamped with where the message came from.
  ParseResult withProvenance({
    required MessageSource source,
    required ProviderConfidence providerConfidence,
  }) {
    return ParseResult(
      status: status,
      provider: provider,
      category: category,
      messageType: messageType,
      parserVersion: parserVersion,
      transaction: transaction,
      packages: packages,
      alert: alert,
      warnings: warnings,
      parsedAt: parsedAt,
      source: source,
      providerConfidence: providerConfidence,
    );
  }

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
