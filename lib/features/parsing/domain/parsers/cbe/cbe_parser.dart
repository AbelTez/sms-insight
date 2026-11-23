import 'package:uuid/uuid.dart';
import '../../../../messages/domain/sms_message.dart';
import '../../../../transactions/domain/transaction_model.dart';
import '../../parser_result.dart';
import '../../normalization_utils.dart';

class CbeParser implements SmsParser {
  @override
  ProviderType get provider => ProviderType.cbe;

  @override
  String get version => '1.0.0';

  final _uuid = const Uuid();

  @override
  bool canParse(SmsMessage message) {
    final sender = message.sender?.toLowerCase().trim() ?? '';
    if (sender == 'cbe' ||
        sender == 'cbebirr' ||
        sender.contains('commercial bank')) {
      return true;
    }
    final body = message.body.toLowerCase();
    return body.contains('cbe account') ||
        body.contains('commercial bank of ethiopia') ||
        body.contains('cbebirr');
  }

  @override
  ParseResult parse(SmsMessage message) {
    final normalized = NormalizationUtils.normalizeText(message.body);

    // 1. CBEBirr transfer
    if (normalized.contains('CBEBirr') ||
        (message.sender?.toLowerCase().contains('cbebirr') ?? false)) {
      return _parseCbeBirr(message, normalized);
    }

    // 2. Credited (incoming)
    if (normalized.contains('has been credited with ETB')) {
      return _parseCredited(message, normalized);
    }

    // 3. Debited for transfer (outgoing)
    if (normalized.contains('has been debited with ETB') &&
        normalized.contains('transfer to')) {
      return _parseDebitedTransfer(message, normalized);
    }

    // 4. Debited at ATM / POS (general debit)
    if (normalized.contains('has been debited with ETB')) {
      return _parseGeneralDebit(message, normalized);
    }

    return ParseResult.unrecognized(
      provider: provider,
      parserVersion: version,
      warnings: ['Unrecognized CBE template format'],
    );
  }

  ParseResult _parseCredited(SmsMessage message, String text) {
    // Example: Dear Customer, your CBE Account 1000****1234 has been credited with ETB 2,500.00 on 22/11/2026 at 11:20:45 by ABEBE BIKILA. Ref: FT26326ABC12. Your current balance is ETB 15,450.75.
    final amountRegex = RegExp(r'credited with ETB\s*([\d,]+(?:\.\d{1,2})?)');
    final amountMinor = NormalizationUtils.extractAmountWithRegex(text, amountRegex);

    if (amountMinor == null) {
      return ParseResult.unrecognized(
        provider: provider,
        parserVersion: version,
        warnings: ['Failed to extract credited amount from CBE message'],
      );
    }

    // Sender / Counterparty name
    String? counterpartyName;
    final senderMatch = RegExp(r'by\s+([^.]+?)\.').firstMatch(text);
    if (senderMatch != null) {
      counterpartyName = senderMatch.group(1)?.trim();
    }

    // Date
    final dateMatch = RegExp(
      r'on\s+(\d{1,2}/\d{1,2}/\d{4}(?:\s+at\s+|\s+)\d{1,2}:\d{1,2}(?::\d{1,2})?)',
    ).firstMatch(text);
    final txDate = dateMatch != null
        ? NormalizationUtils.parseDateTime(dateMatch.group(1)!)
        : null;

    // Reference
    final refMatch = RegExp(r'Ref:\s*([A-Za-z0-9]+)').firstMatch(text);
    final ref = refMatch?.group(1);

    // Balance
    final balanceRegex = RegExp(r'current balance is\s*ETB\s*([\d,]+(?:\.\d{1,2})?)');
    final balanceMinor = NormalizationUtils.extractAmountWithRegex(text, balanceRegex);

    final transaction = ParsedTransaction(
      id: _uuid.v4(),
      messageId: message.id,
      provider: provider,
      transactionDirection: TransactionDirection.incoming,
      amountMinor: amountMinor,
      currency: 'ETB',
      counterpartyName: counterpartyName,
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

  ParseResult _parseDebitedTransfer(SmsMessage message, String text) {
    // Example: Dear Customer, your CBE Account 1000****1234 has been debited with ETB 1,200.00 on 22/11/2026 at 15:10:02 for transfer to KEBEDE DERESSE. Ref: FT26326XYZ99. Service Charge: ETB 5.00. Your current balance is ETB 14,245.75.
    final amountRegex = RegExp(r'debited with ETB\s*([\d,]+(?:\.\d{1,2})?)');
    final amountMinor = NormalizationUtils.extractAmountWithRegex(text, amountRegex);

    if (amountMinor == null) {
      return ParseResult.unrecognized(
        provider: provider,
        parserVersion: version,
        warnings: ['Failed to extract debited transfer amount from CBE message'],
      );
    }

    // Recipient
    String? recipientName;
    final recipientMatch = RegExp(r'for transfer to\s+([^.]+?)\.').firstMatch(text);
    if (recipientMatch != null) {
      recipientName = recipientMatch.group(1)?.trim();
    }

    // Date
    final dateMatch = RegExp(
      r'on\s+(\d{1,2}/\d{1,2}/\d{4}(?:\s+at\s+|\s+)\d{1,2}:\d{1,2}(?::\d{1,2})?)',
    ).firstMatch(text);
    final txDate = dateMatch != null
        ? NormalizationUtils.parseDateTime(dateMatch.group(1)!)
        : null;

    // Ref
    final refMatch = RegExp(r'Ref:\s*([A-Za-z0-9]+)').firstMatch(text);
    final ref = refMatch?.group(1);

    // Service Charge
    final feeRegex = RegExp(r'Service Charge:\s*ETB\s*([\d,]+(?:\.\d{1,2})?)');
    final feeMinor = NormalizationUtils.extractAmountWithRegex(text, feeRegex);

    final totalDebitMinor = amountMinor + (feeMinor ?? 0);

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
      totalDebitMinor: totalDebitMinor,
      counterpartyName: recipientName,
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

  ParseResult _parseGeneralDebit(SmsMessage message, String text) {
    // Example: Dear Customer, your CBE Account 1000****1234 has been debited with ETB 2,000.00 on 22/11/2026 at 16:05:10 at ATM-BOLE-01. Ref: ATM26326123. Your current balance is ETB 12,245.75.
    final amountRegex = RegExp(r'debited with ETB\s*([\d,]+(?:\.\d{1,2})?)');
    final amountMinor = NormalizationUtils.extractAmountWithRegex(text, amountRegex);

    if (amountMinor == null) {
      return ParseResult.unrecognized(
        provider: provider,
        parserVersion: version,
        warnings: ['Failed to extract debit amount from CBE message'],
      );
    }

    String? location;
    final locMatch = RegExp(r'\d{1,2}:\d{1,2}(?::\d{1,2})?\s+at\s+([^.]+?)\.').firstMatch(text) ??
        RegExp(r'at\s+([^.]+?)\.').firstMatch(text);
    if (locMatch != null) {
      location = locMatch.group(1)?.trim();
    }

    final dateMatch = RegExp(
      r'on\s+(\d{1,2}/\d{1,2}/\d{4}(?:\s+at\s+|\s+)\d{1,2}:\d{1,2}(?::\d{1,2})?)',
    ).firstMatch(text);
    final txDate = dateMatch != null
        ? NormalizationUtils.parseDateTime(dateMatch.group(1)!)
        : null;

    final refMatch = RegExp(r'Ref:\s*([A-Za-z0-9]+)').firstMatch(text);
    final ref = refMatch?.group(1);

    final balanceRegex = RegExp(r'current balance is\s*ETB\s*([\d,]+(?:\.\d{1,2})?)');
    final balanceMinor = NormalizationUtils.extractAmountWithRegex(text, balanceRegex);

    final transaction = ParsedTransaction(
      id: _uuid.v4(),
      messageId: message.id,
      provider: provider,
      transactionDirection: TransactionDirection.debit,
      amountMinor: amountMinor,
      currency: 'ETB',
      counterpartyName: location,
      reportedBalanceMinor: balanceMinor,
      transactionAt: txDate,
      reference: ref,
      createdAt: DateTime.now().toUtc(),
    );

    return ParseResult(
      status: ParseStatus.parsed,
      provider: provider,
      category: MessageCategory.financial,
      messageType: MessageType.accountDebit,
      parserVersion: version,
      transaction: transaction,
      parsedAt: DateTime.now().toUtc(),
    );
  }

  ParseResult _parseCbeBirr(SmsMessage message, String text) {
    // Example: You have received ETB 300.00 from 2519****8888 on 22/11/2026 10:30. Trans ID: CB123456. Balance: ETB 1,500.00.
    final amountRegex = RegExp(r'received ETB\s*([\d,]+(?:\.\d{1,2})?)');
    final amountMinor = NormalizationUtils.extractAmountWithRegex(text, amountRegex);

    if (amountMinor == null) {
      return ParseResult.unrecognized(
        provider: provider,
        parserVersion: version,
        warnings: ['Failed to extract amount from CBEBirr message'],
      );
    }

    final phoneMatch = RegExp(r'from\s+(\S+)\s+on\s+').firstMatch(text);
    final phone = phoneMatch != null
        ? NormalizationUtils.maskPhoneNumber(phoneMatch.group(1)!)
        : null;

    final dateMatch = RegExp(
      r'on\s+(\d{1,2}/\d{1,2}/\d{4}(?:\s+at\s+|\s+)\d{1,2}:\d{1,2}(?::\d{1,2})?)',
    ).firstMatch(text);
    final txDate = dateMatch != null
        ? NormalizationUtils.parseDateTime(dateMatch.group(1)!)
        : null;

    final refMatch = RegExp(r'(?:Trans ID|Ref):\s*([A-Za-z0-9]+)').firstMatch(text);
    final ref = refMatch?.group(1);

    final balanceRegex = RegExp(r'Balance:\s*ETB\s*([\d,]+(?:\.\d{1,2})?)');
    final balanceMinor = NormalizationUtils.extractAmountWithRegex(text, balanceRegex);

    final transaction = ParsedTransaction(
      id: _uuid.v4(),
      messageId: message.id,
      provider: provider,
      transactionDirection: TransactionDirection.incoming,
      amountMinor: amountMinor,
      currency: 'ETB',
      counterpartyPhone: phone,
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
}
