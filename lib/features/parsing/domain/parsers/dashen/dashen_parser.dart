import 'package:uuid/uuid.dart';

import '../../../../messages/domain/sms_message.dart';
import '../../../../transactions/domain/transaction_model.dart';
import '../../normalization_utils.dart';
import '../../parser_result.dart';
import '../../transaction_patterns.dart';

/// Dashen Bank.
///
/// Writes the same event three ways depending on the channel it came
/// through, and states its times on a 12-hour clock, which no other provider
/// here does.
class DashenParser implements SmsParser {
  @override
  ProviderType get provider => ProviderType.dashen;

  @override
  String get version => '1.0.0';

  final _uuid = const Uuid();

  /// "has been credited with ETB 100.00", "is credited with ETB 1.00",
  /// "You have received ETB 1.00".
  static final _credited = RegExp(
    r'(?:is|has been)\s+credited with\s+ETB|received\s+ETB',
    caseSensitive: false,
  );
  static final _debited = RegExp(
    r'(?:is|has been)\s+debited with\s+ETB|(?:have|has)\s+transferred\s+ETB',
    caseSensitive: false,
  );

  /// "from Surafel Muhabaw Mulat on 28/11/2026", "from Other Bank (CBE) on".
  static final _counterparty = RegExp(
    r'from\s+(.+?)\s+on\s+\d',
    caseSensitive: false,
  );

  /// "with transaction reference: 145WDTS26332012l" and the receipt link
  /// that repeats it.
  static final _reference = RegExp(
    r'(?:transaction reference|reference)\s*:?\s*([A-Za-z0-9]{6,})',
    caseSensitive: false,
  );
  static final _receiptReference = RegExp(
    r'receipts\.dashenbanksc\.com/receipt/([A-Za-z0-9]+)',
    caseSensitive: false,
  );

  @override
  bool canParse(SmsMessage message) {
    final sender = message.sender?.toLowerCase() ?? '';
    if (sender.contains('dashen')) return true;

    final body = message.body.toLowerCase();
    return body.contains('dashen bank') ||
        body.contains('dashenbanksc.com') ||
        body.contains('dashensuperapp');
  }

  @override
  ParseResult parse(SmsMessage message) {
    final text = NormalizationUtils.normalizeText(message.body);

    final isCredit = _credited.hasMatch(text);
    final isDebit = _debited.hasMatch(text);
    if (!isCredit && !isDebit) {
      return ParseResult.unrecognized(
        provider: provider,
        parserVersion: version,
        warnings: ['Unrecognized Dashen Bank template format'],
      );
    }

    final amountMinor = isCredit
        ? (TxPatterns.amountAfter(text, 'credited with') ??
              TxPatterns.amountAfter(text, 'received'))
        : (TxPatterns.amountAfter(text, 'debited with') ??
              TxPatterns.amountAfter(text, 'transferred'));

    if (amountMinor == null) {
      return ParseResult.unrecognized(
        provider: provider,
        parserVersion: version,
        warnings: ['Could not read the amount from this Dashen message.'],
      );
    }

    final occurredAt = TxPatterns.occurredAtOrBareIn(text);
    final reference = _reference.firstMatch(text)?.group(1) ??
        _receiptReference.firstMatch(text)?.group(1);
    final balanceMinor = TxPatterns.amountMatching(text, TxPatterns.balance);

    final assessment = assessTransactionFields(
      occurredAt: occurredAt,
      reference: reference,
      reportedBalanceMinor: balanceMinor,
    );

    final transaction = ParsedTransaction(
      id: _uuid.v4(),
      messageId: message.id,
      provider: provider,
      transactionDirection: isCredit
          ? TransactionDirection.incoming
          : TransactionDirection.outgoing,
      amountMinor: amountMinor,
      currency: 'ETB',
      counterpartyName: isCredit
          ? _counterparty.firstMatch(text)?.group(1)?.trim()
          : null,
      accountRef: TxPatterns.accountIn(text),
      reportedBalanceMinor: balanceMinor,
      transactionAt: occurredAt,
      reference: reference,
      createdAt: DateTime.now().toUtc(),
    );

    return ParseResult(
      status: assessment.status,
      provider: provider,
      category: MessageCategory.financial,
      messageType: isCredit ? MessageType.moneyReceived : MessageType.moneySent,
      parserVersion: version,
      transaction: transaction,
      warnings: assessment.warnings,
      parsedAt: DateTime.now().toUtc(),
    );
  }
}
