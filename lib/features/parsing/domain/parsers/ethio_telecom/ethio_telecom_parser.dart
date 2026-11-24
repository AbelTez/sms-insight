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
    // Deliberately broad: a split balance message can arrive with no
    // greeting and no preamble, so the clue is the clause itself.
    if (normalized.contains('remaining package balance') ||
        normalized.contains('package balance is') ||
        normalized.toLowerCase().contains('valid until') ||
        normalized.toLowerCase().contains('validity until') ||
        normalized.toLowerCase().contains('expiry date on') ||
        normalized.toLowerCase().contains('remaining amount')) {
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

  /// Reads every resource clause in a balance message.
  ///
  /// Ethio Telecom's balance reply is one long text listing each bundle, and
  /// it does not always arrive whole: the network splits it, so a message can
  /// begin mid-sentence with no greeting and no "remaining balance" preamble.
  /// Matching whole templates therefore fails on most of them.
  ///
  /// Instead every clause is scanned independently for
  /// `<amount> <unit> ... <expiry>`. A fragment yields what it contains, and a
  /// whole message yields all of them, with no special casing between the
  /// two.
  ParseResult _parseResourceBalance(SmsMessage message, String text) {
    final packages = <ParsedPackage>[];
    final now = DateTime.now().toUtc();

    // Clauses are separated by semicolons. Splitting first keeps an expiry
    // date tied to the amount it belongs to, instead of letting a later
    // date attach itself to an earlier figure.
    for (final clause in text.split(';')) {
      final expiresAt = _expiryIn(clause);
      final packageName = _packageNameIn(clause);

      for (final reading in _readingsIn(clause)) {
        packages.add(
          ParsedPackage(
            id: _uuid.v4(),
            messageId: message.id,
            resourceType: reading.type,
            remainingAmount: reading.amount,
            unit: reading.unit,
            observedAt: message.receivedAt,
            expiresAt: expiresAt,
            packageName: packageName,
            createdAt: now,
          ),
        );
      }
    }

    if (packages.isEmpty) {
      return ParseResult.unrecognized(
        provider: provider,
        parserVersion: version,
        warnings: ['No resource amounts found in this Ethio Telecom message.'],
      );
    }

    // An expiry-less reading is still a real figure, so it is kept and the
    // result marked partial rather than discarded.
    final missingExpiry = packages.any((package) => package.expiresAt == null);

    return ParseResult(
      status: missingExpiry ? ParseStatus.partial : ParseStatus.parsed,
      provider: provider,
      category: MessageCategory.telecom,
      messageType: MessageType.packageBalance,
      parserVersion: version,
      packages: packages,
      warnings: missingExpiry
          ? const ['Some resources did not state an expiry.']
          : const [],
      parsedAt: now,
    );
  }

  /// "with expiry date on 2026-12-08 at 17:03:21", "valid until 2026-11-25
  /// 23:59:59", "validity until 01/01/2037".
  static final _expiryPattern = RegExp(
    r'(?:valid until|validity until|with expiry date on|expiry date on|expires on)\s+'
    r'([\d]{2,4}[-/][\d]{1,2}[-/][\d]{2,4})(?:\s+at\s+|\s+)?([\d]{1,2}:[\d]{2}(?::[\d]{2})?)?',
    caseSensitive: false,
  );

  static DateTime? _expiryIn(String clause) {
    final match = _expiryPattern.firstMatch(clause);
    if (match == null) return null;
    final date = match.group(1)!;
    final time = match.group(2);
    return NormalizationUtils.parseDateTime(time == null ? date : '$date $time');
  }

  /// The bundle this clause belongs to, where the clause names one.
  static final _packageNamePattern = RegExp(
    r'from\s+(.+?)\s+to expire after',
    caseSensitive: false,
  );

  static String? _packageNameIn(String clause) {
    final name = _packageNamePattern.firstMatch(clause)?.group(1)?.trim();
    if (name == null || name.isEmpty) return null;
    return name.replaceAll(RegExp(r'\s+'), ' ');
  }

  /// A reading, and only a reading.
  ///
  /// The amount must be immediately followed by its expiry phrase. That
  /// anchor is what separates a balance from the bundle's own name: these
  /// messages are full of quantities like "Monthly student pack 1.2GB +
  /// 120SMS + 1.2GB night bonus plus 250MB", and reading those as balances
  /// would invent allowances the customer does not have.
  static final _readingPattern = RegExp(
    r'(?:(\d+)\s*minutes?\s*and\s*(\d+)\s*seconds?'
    r'|(\d[\d,]*(?:\.\d+)?)\s*(MB|GB|KB|SMS|MINUTES?|MIN|Birr))'
    r'\s*(?=(?:and\s+|with\s+)?(?:expiry date on|valid until|validity until))',
    caseSensitive: false,
  );

  static List<({double amount, String unit, ResourceType type})> _readingsIn(
    String clause,
  ) {
    final readings = <({double amount, String unit, ResourceType type})>[];

    for (final match in _readingPattern.allMatches(clause)) {
      final minutes = match.group(1);
      if (minutes != null) {
        // "438 minute and 56 second": the seconds matter, so they are kept
        // as a fraction rather than dropped.
        final whole = int.tryParse(minutes) ?? 0;
        final seconds = int.tryParse(match.group(2) ?? '0') ?? 0;
        readings.add((
          amount: whole + seconds / 60,
          unit: 'min',
          type: ResourceType.voice,
        ));
        continue;
      }

      final amount = double.tryParse(match.group(3)!.replaceAll(',', ''));
      if (amount == null) continue;
      final rawUnit = match.group(4)!.toUpperCase();

      final (unit, type) = switch (rawUnit) {
        'SMS' => ('SMS', ResourceType.sms),
        'MIN' || 'MINUTE' || 'MINUTES' => ('min', ResourceType.voice),
        'BIRR' => ('Birr', ResourceType.other),
        _ => (rawUnit, ResourceType.data),
      };

      readings.add((amount: amount, unit: unit, type: type));
    }

    return readings;
  }
}
