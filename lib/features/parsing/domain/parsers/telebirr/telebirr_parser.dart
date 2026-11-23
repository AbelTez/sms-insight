import 'package:uuid/uuid.dart';
import '../../../../messages/domain/sms_message.dart';
import '../../../../transactions/domain/transaction_model.dart';
import '../../../../alerts/domain/alert_model.dart';
import '../../parser_result.dart';
import '../../normalization_utils.dart';

class TelebirrParser implements SmsParser {
  @override
  ProviderType get provider => ProviderType.telebirr;

  @override
  String get version => '1.0.0';

  final _uuid = const Uuid();

  @override
  bool canParse(SmsMessage message) {
    final sender = message.sender?.toLowerCase().trim() ?? '';
    if (sender == 'telebirr' || sender.contains('telebirr')) {
      return true;
    }
    final body = message.body.toLowerCase();
    return body.contains('telebirr') ||
        body.contains('transaction number: tb') ||
        body.contains('transferred etb');
  }

  @override
  ParseResult parse(SmsMessage message) {
    final normalized = NormalizationUtils.normalizeText(message.body);

    // 1. Check for Security / OTP Alert
    if (normalized.contains('verification code') ||
        normalized.contains('OTP') ||
        normalized.contains('security code')) {
      return _parseSecurityAlert(message, normalized);
    }

    // 2. Incoming transfer
    if (normalized.contains('You have received ETB')) {
      return _parseIncomingTransfer(message, normalized);
    }

    // 3. Outgoing transfer
    if (normalized.contains('You have transferred ETB')) {
      return _parseOutgoingTransfer(message, normalized);
    }

    // 4. Merchant payment
    if (normalized.contains('You have paid ETB')) {
      return _parseMerchantPayment(message, normalized);
    }

    // 5. Airtime buy
    if (normalized.contains('You have bought ETB') &&
        normalized.contains('airtime')) {
      return _parseAirtimeBuy(message, normalized);
    }

    // Unrecognized Telebirr message
    return ParseResult.unrecognized(
      provider: provider,
      parserVersion: version,
      warnings: ['Unrecognized Telebirr template format'],
    );
  }

  ParseResult _parseSecurityAlert(SmsMessage message, String text) {
    final alert = AlertRecord(
      id: _uuid.v4(),
      messageId: message.id,
      alertType: AlertType.security,
      title: 'Telebirr Security Code',
      description: text,
      priority: 3,
      createdAt: DateTime.now().toUtc(),
    );

    return ParseResult(
      status: ParseStatus.parsed,
      provider: provider,
      category: MessageCategory.security,
      messageType: MessageType.securityAlert,
      parserVersion: version,
      alert: alert,
      parsedAt: DateTime.now().toUtc(),
    );
  }

  ParseResult _parseIncomingTransfer(SmsMessage message, String text) {
    // Example: You have received ETB 500.00 from ABEBE KEBEDE (2519****1234) on 2026-11-20 14:30:15. Transaction number: TB123456789. Your current balance is ETB 1,250.50.
    final amountRegex = RegExp(r'received ETB\s*([\d,]+(?:\.\d{1,2})?)');
    final amountMinor = NormalizationUtils.extractAmountWithRegex(text, amountRegex);

    if (amountMinor == null) {
      return ParseResult.unrecognized(
        provider: provider,
        parserVersion: version,
        warnings: ['Failed to extract received amount from Telebirr message'],
      );
    }

    // Counterparty Name & Phone
    String? counterpartyName;
    String? counterpartyPhone;
    final counterpartyMatch = RegExp(r'from\s+([^(]+?)\s*\(([^)]+)\)').firstMatch(text);
    if (counterpartyMatch != null) {
      counterpartyName = counterpartyMatch.group(1)?.trim();
      counterpartyPhone = NormalizationUtils.maskPhoneNumber(counterpartyMatch.group(2)!);
    } else {
      // Fallback: without phone
      final nameOnlyMatch = RegExp(r'from\s+([^on]+?)\s+on\s+').firstMatch(text);
      if (nameOnlyMatch != null) {
        counterpartyName = nameOnlyMatch.group(1)?.trim();
      }
    }

    // Date
    final dateMatch = RegExp(r'on\s+([\d-]+\s+[\d:]+)').firstMatch(text);
    final txDate = dateMatch != null
        ? NormalizationUtils.parseDateTime(dateMatch.group(1)!)
        : null;

    // Reference
    final refMatch = RegExp(r'Transaction (?:number|ID):\s*([A-Za-z0-9]+)').firstMatch(text);
    final ref = refMatch?.group(1);

    // Balance
    final balanceRegex = RegExp(r'(?:current balance is|new telebirr balance is)\s*ETB\s*([\d,]+(?:\.\d{1,2})?)');
    final balanceMinor = NormalizationUtils.extractAmountWithRegex(text, balanceRegex);

    final transaction = ParsedTransaction(
      id: _uuid.v4(),
      messageId: message.id,
      provider: provider,
      transactionDirection: TransactionDirection.incoming,
      amountMinor: amountMinor,
      currency: 'ETB',
      counterpartyName: counterpartyName,
      counterpartyPhone: counterpartyPhone,
      reportedBalanceMinor: balanceMinor,
      transactionAt: txDate,
      reference: ref,
      createdAt: DateTime.now().toUtc(),
    );

    return ParseResult(
      status: ParseStatus.parsed,
      provider: provider,
      category: MessageCategory.financial,
      messageType: MessageType.moneyReceived,
      parserVersion: version,
      transaction: transaction,
      parsedAt: DateTime.now().toUtc(),
    );
  }

  ParseResult _parseOutgoingTransfer(SmsMessage message, String text) {
    // Example: You have transferred ETB 350.00 to CHALA BEKELE (2519****4321) on 2026-11-22 10:00:22. Transaction number: TB456789123. Service fee: ETB 2.00, VAT: ETB 0.30. Your current balance is ETB 898.20.
    final amountRegex = RegExp(r'transferred ETB\s*([\d,]+(?:\.\d{1,2})?)');
    final amountMinor = NormalizationUtils.extractAmountWithRegex(text, amountRegex);

    if (amountMinor == null) {
      return ParseResult.unrecognized(
        provider: provider,
        parserVersion: version,
        warnings: ['Failed to extract transferred amount from Telebirr message'],
      );
    }

    // Counterparty
    String? counterpartyName;
    String? counterpartyPhone;
    final counterpartyMatch = RegExp(r'to\s+([^(]+?)\s*\(([^)]+)\)').firstMatch(text);
    if (counterpartyMatch != null) {
      counterpartyName = counterpartyMatch.group(1)?.trim();
      counterpartyPhone = NormalizationUtils.maskPhoneNumber(counterpartyMatch.group(2)!);
    }

    // Date
    final dateMatch = RegExp(r'on\s+([\d-]+\s+[\d:]+)').firstMatch(text);
    final txDate = dateMatch != null
        ? NormalizationUtils.parseDateTime(dateMatch.group(1)!)
        : null;

    // Reference
    final refMatch = RegExp(r'Transaction (?:number|ID):\s*([A-Za-z0-9]+)').firstMatch(text);
    final ref = refMatch?.group(1);

    // Fee & VAT
    final feeRegex = RegExp(r'Service fee:\s*ETB\s*([\d,]+(?:\.\d{1,2})?)');
    final feeMinor = NormalizationUtils.extractAmountWithRegex(text, feeRegex);

    final vatRegex = RegExp(r'VAT:\s*ETB\s*([\d,]+(?:\.\d{1,2})?)');
    final vatMinor = NormalizationUtils.extractAmountWithRegex(text, vatRegex);

    // Total debit = amount + fee + vat
    int? totalDebitMinor;
    if (amountMinor > 0) {
      totalDebitMinor = amountMinor + (feeMinor ?? 0) + (vatMinor ?? 0);
    }

    // Balance
    final balanceRegex = RegExp(r'current balance is\s*ETB\s*([\d,]+(?:\.\d{1,2})?)');
    final balanceMinor = NormalizationUtils.extractAmountWithRegex(text, balanceRegex);

    final transaction = ParsedTransaction(
      id: _uuid.v4(),
      messageId: message.id,
      provider: provider,
      transactionDirection: TransactionDirection.outgoing,
      amountMinor: amountMinor,
      currency: 'ETB',
      feeMinor: feeMinor,
      taxMinor: vatMinor,
      totalDebitMinor: totalDebitMinor,
      counterpartyName: counterpartyName,
      counterpartyPhone: counterpartyPhone,
      reportedBalanceMinor: balanceMinor,
      transactionAt: txDate,
      reference: ref,
      createdAt: DateTime.now().toUtc(),
    );

    return ParseResult(
      status: ParseStatus.parsed,
      provider: provider,
      category: MessageCategory.financial,
      messageType: MessageType.moneySent,
      parserVersion: version,
      transaction: transaction,
      parsedAt: DateTime.now().toUtc(),
    );
  }

  ParseResult _parseMerchantPayment(SmsMessage message, String text) {
    // Example: You have paid ETB 450.00 to TOTAL ENERGIES (Merchant ID: 12345) on 2026-11-22 12:10:05. Transaction number: TB789123456. Transaction fee: ETB 0.00. Your current balance is ETB 448.20.
    final amountRegex = RegExp(r'paid ETB\s*([\d,]+(?:\.\d{1,2})?)');
    final amountMinor = NormalizationUtils.extractAmountWithRegex(text, amountRegex);

    if (amountMinor == null) {
      return ParseResult.unrecognized(
        provider: provider,
        parserVersion: version,
        warnings: ['Failed to extract payment amount from Telebirr message'],
      );
    }

    String? merchantName;
    final merchantMatch = RegExp(r'to\s+([^(on]+?)(?:\s*\([^)]*\))?\s+on\s+').firstMatch(text);
    if (merchantMatch != null) {
      merchantName = merchantMatch.group(1)?.trim();
    }

    final dateMatch = RegExp(r'on\s+([\d-]+\s+[\d:]+)').firstMatch(text);
    final txDate = dateMatch != null
        ? NormalizationUtils.parseDateTime(dateMatch.group(1)!)
        : null;

    final refMatch = RegExp(r'Transaction (?:number|ID):\s*([A-Za-z0-9]+)').firstMatch(text);
    final ref = refMatch?.group(1);

    final feeRegex = RegExp(r'(?:Transaction|Service) fee:\s*ETB\s*([\d,]+(?:\.\d{1,2})?)');
    final feeMinor = NormalizationUtils.extractAmountWithRegex(text, feeRegex);

    final balanceRegex = RegExp(r'current balance is\s*ETB\s*([\d,]+(?:\.\d{1,2})?)');
    final balanceMinor = NormalizationUtils.extractAmountWithRegex(text, balanceRegex);

    final transaction = ParsedTransaction(
      id: _uuid.v4(),
      messageId: message.id,
      provider: provider,
      transactionDirection: TransactionDirection.payment,
      amountMinor: amountMinor,
      currency: 'ETB',
      feeMinor: feeMinor,
      totalDebitMinor: amountMinor + (feeMinor ?? 0),
      counterpartyName: merchantName,
      reportedBalanceMinor: balanceMinor,
      transactionAt: txDate,
      reference: ref,
      createdAt: DateTime.now().toUtc(),
    );

    return ParseResult(
      status: ParseStatus.parsed,
      provider: provider,
      category: MessageCategory.financial,
      messageType: MessageType.payment,
      parserVersion: version,
      transaction: transaction,
      parsedAt: DateTime.now().toUtc(),
    );
  }

  ParseResult _parseAirtimeBuy(SmsMessage message, String text) {
    // Example: You have bought ETB 50.00 airtime for 2519****1234 on 2026-11-22 13:00:00. Transaction number: TB321654987. Your current balance is ETB 398.20.
    final amountRegex = RegExp(r'bought ETB\s*([\d,]+(?:\.\d{1,2})?)');
    final amountMinor = NormalizationUtils.extractAmountWithRegex(text, amountRegex);

    if (amountMinor == null) {
      return ParseResult.unrecognized(
        provider: provider,
        parserVersion: version,
        warnings: ['Failed to extract airtime amount from Telebirr message'],
      );
    }

    final phoneMatch = RegExp(r'airtime for\s+(\S+)\s+on\s+').firstMatch(text);
    final phone = phoneMatch != null
        ? NormalizationUtils.maskPhoneNumber(phoneMatch.group(1)!)
        : null;

    final dateMatch = RegExp(r'on\s+([\d-]+\s+[\d:]+)').firstMatch(text);
    final txDate = dateMatch != null
        ? NormalizationUtils.parseDateTime(dateMatch.group(1)!)
        : null;

    final refMatch = RegExp(r'Transaction (?:number|ID):\s*([A-Za-z0-9]+)').firstMatch(text);
    final ref = refMatch?.group(1);

    final balanceRegex = RegExp(r'current balance is\s*ETB\s*([\d,]+(?:\.\d{1,2})?)');
    final balanceMinor = NormalizationUtils.extractAmountWithRegex(text, balanceRegex);

    final transaction = ParsedTransaction(
      id: _uuid.v4(),
      messageId: message.id,
      provider: provider,
      transactionDirection: TransactionDirection.payment,
      amountMinor: amountMinor,
      currency: 'ETB',
      counterpartyPhone: phone,
      counterpartyName: 'Airtime Recharge',
      totalDebitMinor: amountMinor,
      reportedBalanceMinor: balanceMinor,
      transactionAt: txDate,
      reference: ref,
      createdAt: DateTime.now().toUtc(),
    );

    return ParseResult(
      status: ParseStatus.parsed,
      provider: provider,
      category: MessageCategory.financial,
      messageType: MessageType.payment,
      parserVersion: version,
      transaction: transaction,
      parsedAt: DateTime.now().toUtc(),
    );
  }
}
