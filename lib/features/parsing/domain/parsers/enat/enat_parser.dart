import 'package:uuid/uuid.dart';

import '../../../../messages/domain/sms_message.dart';
import '../../../../transactions/domain/transaction_model.dart';
import '../../normalization_utils.dart';
import '../../parser_result.dart';
import '../../transaction_patterns.dart';

/// Enat Bank.
///
/// Writes the currency after the amount ("7,500.00 ETB") and appends the
/// timestamp with nothing introducing it, so both the amount and the date
/// have to be read differently from every other provider here.
class EnatParser implements SmsParser {
  @override
  ProviderType get provider => ProviderType.enat;

  @override
  String get version => '1.0.0';

  final _uuid = const Uuid();

  static final _credited = RegExp(r'has been credited with', caseSensitive: false);
  static final _debited = RegExp(r'has been debited with', caseSensitive: false);

  /// "credited with 7,500.00 ETB" — the figure sits between the verb and the
  /// currency, which is the reverse of the usual order.
  static final _amount = RegExp(
    r'(?:credited|debited)\s+with\s+([\d,]+(?:\.\d{1,2})?)\s*ETB',
    caseSensitive: false,
  );

  /// "Your current balance is 15,090.66 ETB."
  static final _balance = RegExp(
    r'balance\s+is\s+([\d,]+(?:\.\d{1,2})?)\s*ETB',
    caseSensitive: false,
  );

  @override
  bool canParse(SmsMessage message) {
    final sender = message.sender?.toLowerCase() ?? '';
    if (sender.contains('enat')) return true;

    final body = message.body.toLowerCase();
    return body.contains('man ende enat') || body.contains('enat bank');
  }

  @override
  ParseResult parse(SmsMessage message) {
    final text = NormalizationUtils.normalizeText(message.body);

    final isCredit = _credited.hasMatch(text);
    if (!isCredit && !_debited.hasMatch(text)) {
      return ParseResult.unrecognized(
        provider: provider,
        parserVersion: version,
        warnings: ['Unrecognized Enat Bank template format'],
      );
    }

    final amountMinor = NormalizationUtils.extractAmountWithRegex(text, _amount);
    if (amountMinor == null) {
      return ParseResult.unrecognized(
        provider: provider,
        parserVersion: version,
        warnings: ['Could not read the amount from this Enat Bank message.'],
      );
    }

    // No "on" introduces the timestamp; it is simply appended.
    final occurredAt = TxPatterns.occurredAtOrBareIn(text);
    final balanceMinor = NormalizationUtils.extractAmountWithRegex(text, _balance);
    final reference = TxPatterns.referenceIn(text);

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
          : TransactionDirection.debit,
      amountMinor: amountMinor,
      currency: 'ETB',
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
      messageType: isCredit ? MessageType.moneyReceived : MessageType.accountDebit,
      parserVersion: version,
      transaction: transaction,
      warnings: assessment.warnings,
      parsedAt: DateTime.now().toUtc(),
    );
  }
}
