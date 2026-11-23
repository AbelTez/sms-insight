import 'package:uuid/uuid.dart';
import '../../../../messages/domain/sms_message.dart';
import '../../../../packages/domain/package_model.dart';
import '../../../../alerts/domain/alert_model.dart';
import '../../parser_result.dart';
import '../../normalization_utils.dart';

class EthioTelecomParser implements SmsParser {
  @override
  ProviderType get provider => ProviderType.ethioTelecom;

  @override
  String get version => '1.0.0';

  final _uuid = const Uuid();

  @override
  bool canParse(SmsMessage message) {
    final sender = message.sender?.toLowerCase().trim() ?? '';
    if (sender == 'ethiotelecom' ||
        sender == 'ethio telecom' ||
        sender.contains('ethio')) {
      return true;
    }
    final body = message.body.toLowerCase();
    return body.contains('ethio telecom') ||
        body.contains('remaining package balance') ||
        body.contains('package has expired') ||
        body.contains('package has been 100% used') ||
        body.contains('subscribed to');
  }

  @override
  ParseResult parse(SmsMessage message) {
    final normalized = NormalizationUtils.normalizeText(message.body);

    // 1. Expiry alert
    if (normalized.contains('has expired on')) {
      return _parseExpired(message, normalized);
    }

    // 2. 100% exhausted alert
    if (normalized.contains('100% used') || normalized.contains('exhausted')) {
      return _parseExhausted(message, normalized);
    }

    // 3. Subscription / Purchase
    if (normalized.contains('successfully subscribed to')) {
      return _parsePurchase(message, normalized);
    }

    // 4. Resource balance check
    if (normalized.contains('remaining package balance') ||
        normalized.contains('package balance is') ||
        normalized.contains('valid until')) {
      return _parseResourceBalance(message, normalized);
    }

    return ParseResult.unrecognized(
      provider: provider,
      parserVersion: version,
      warnings: ['Unrecognized Ethio Telecom message format'],
    );
  }

  ParseResult _parseExpired(SmsMessage message, String text) {
    final alert = AlertRecord(
      id: _uuid.v4(),
      messageId: message.id,
      alertType: AlertType.expiry,
      title: 'Package Expired',
      description: text,
      priority: 2,
      createdAt: DateTime.now().toUtc(),
    );

    return ParseResult(
      status: ParseStatus.parsed,
      provider: provider,
      category: MessageCategory.telecom,
      messageType: MessageType.packageExpired,
      parserVersion: version,
      alert: alert,
      parsedAt: DateTime.now().toUtc(),
    );
  }

  ParseResult _parseExhausted(SmsMessage message, String text) {
    final alert = AlertRecord(
      id: _uuid.v4(),
      messageId: message.id,
      alertType: AlertType.exhausted,
      title: 'Package Fully Used',
      description: text,
      priority: 3,
      createdAt: DateTime.now().toUtc(),
    );

    return ParseResult(
      status: ParseStatus.parsed,
      provider: provider,
      category: MessageCategory.telecom,
      messageType: MessageType.packageExhausted,
      parserVersion: version,
      alert: alert,
      parsedAt: DateTime.now().toUtc(),
    );
  }

  ParseResult _parsePurchase(SmsMessage message, String text) {
    // Example: Dear customer, you have successfully subscribed to Daily 1GB Package for 35.00 Birr on 2026-11-22 08:30:00. Package expires on 2026-11-23 08:30:00.
    String? packageName;
    final nameMatch = RegExp(r'subscribed to\s+([^for]+?)\s+for\s+').firstMatch(text);
    if (nameMatch != null) {
      packageName = nameMatch.group(1)?.trim();
    }

    DateTime? expiresAt;
    final expMatch = RegExp(r'expires on\s+([\d-]+\s+[\d:]+)').firstMatch(text);
    if (expMatch != null) {
      expiresAt = NormalizationUtils.parseDateTime(expMatch.group(1)!);
    }

    // Try extracting resource amount & unit from package name if available (e.g. 1GB)
    final resourceMatch = RegExp(r'(\d+)\s*(GB|MB)', caseSensitive: false).firstMatch(packageName ?? '');
    List<ParsedPackage> packages = [];
    if (resourceMatch != null) {
      final amount = double.tryParse(resourceMatch.group(1)!) ?? 0.0;
      final unit = resourceMatch.group(2)!.toUpperCase();
      packages.add(
        ParsedPackage(
          id: _uuid.v4(),
          messageId: message.id,
          resourceType: ResourceType.data,
          remainingAmount: amount,
          unit: unit,
          observedAt: message.receivedAt,
          expiresAt: expiresAt,
          packageName: packageName,
          createdAt: DateTime.now().toUtc(),
        ),
      );
    }

    return ParseResult(
      status: ParseStatus.parsed,
      provider: provider,
      category: MessageCategory.telecom,
      messageType: MessageType.packagePurchased,
      parserVersion: version,
      packages: packages,
      parsedAt: DateTime.now().toUtc(),
    );
  }

  ParseResult _parseResourceBalance(SmsMessage message, String text) {
    // Example: Dear customer, your remaining package balance is: 1,229 MB valid until 2026-11-25 23:59:59; 45 MIN valid until 2026-11-25 23:59:59; 30 SMS valid until 2026-11-25 23:59:59.
    final resourceRegex = RegExp(
      r'([\d,]+(?:\.\d+)?)\s*(MB|GB|KB|MIN|MINUTE|SMS)(?:\s+valid until\s+([\d-]+\s+[\d:]+))?',
      caseSensitive: false,
    );

    final matches = resourceRegex.allMatches(text);
    final packages = <ParsedPackage>[];

    for (final match in matches) {
      final amountStr = match.group(1)?.replaceAll(',', '');
      final amount = double.tryParse(amountStr ?? '') ?? 0.0;
      final rawUnit = match.group(2)?.toUpperCase() ?? '';
      final expiryStr = match.group(3);
      final expiresAt = expiryStr != null
          ? NormalizationUtils.parseDateTime(expiryStr)
          : null;

      String unit = rawUnit;
      if (unit == 'MINUTE') unit = 'MIN';

      final resourceType = ResourceType.fromString(unit);

      packages.add(
        ParsedPackage(
          id: _uuid.v4(),
          messageId: message.id,
          resourceType: resourceType,
          remainingAmount: amount,
          unit: unit,
          observedAt: message.receivedAt,
          expiresAt: expiresAt,
          createdAt: DateTime.now().toUtc(),
        ),
      );
    }

    if (packages.isEmpty) {
      return ParseResult.unrecognized(
        provider: provider,
        parserVersion: version,
        warnings: ['Could not extract any resource balances from Ethio Telecom message'],
      );
    }

    return ParseResult(
      status: ParseStatus.parsed,
      provider: provider,
      category: MessageCategory.telecom,
      messageType: MessageType.packageBalance,
      parserVersion: version,
      packages: packages,
      parsedAt: DateTime.now().toUtc(),
    );
  }
}
