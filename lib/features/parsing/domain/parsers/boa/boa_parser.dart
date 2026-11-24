import 'package:uuid/uuid.dart';

import '../../../../alerts/domain/alert_model.dart';
import '../../../../messages/domain/sms_message.dart';
import '../../../../transactions/domain/transaction_model.dart';
import '../../normalization_utils.dart';
import '../../parser_result.dart';
import '../../transaction_patterns.dart';

/// Bank of Abyssinia.
///
/// Its templates are terse: an account, a direction, an amount, the balance
/// left, and a receipt link. Notably they carry no transaction date, so these
/// parse as partial by design rather than by oversight.
class BoaParser implements SmsParser {
  @override
  ProviderType get provider => ProviderType.boa;

  @override
  String get version => '1.0.0';

  final _uuid = const Uuid();

  static final _credited = RegExp(r'was credited with\s+ETB', caseSensitive: false);
  static final _debited = RegExp(r'was debited with\s+ETB', caseSensitive: false);
  static final _activationCode = RegExp(
    r'activation code|has been reset',
    caseSensitive: false,
  );

  /// "by Cash Deposit-SOMEBODY." and "by  Somebody ." — the trailing spacing
  /// varies, and the clause ends at the next sentence.
  static final _creditedBy = RegExp(
    r'\bby\s+(.+?)\s*\.(?:\s|$)',
    caseSensitive: false,
  );

  /// The receipt link carries the bank's own identifier. Anchored on
  /// "Receipt:" because the feedback link that follows holds a different,
  /// prefixed id, and taking the wrong one would break deduplication.
  static final _receiptReference = RegExp(
    r'Receipt:\s*\S*?trx=([A-Za-z0-9]+)',
    caseSensitive: false,
  );

  @override
  bool canParse(SmsMessage message) {
    final sender = message.sender?.toLowerCase().trim() ?? '';
    if (sender == 'boa' || sender.contains('abyssinia')) return true;

    final body = message.body.toLowerCase();
    return body.contains('bank of abyssinia') ||
        body.contains('bankofabyssinia.com') ||
        body.contains('boa mobile banking');
  }

  @override
  ParseResult parse(SmsMessage message) {
    final text = NormalizationUtils.normalizeText(message.body);

    // Checked first: an activation code is a security matter, and it also
    // contains digits that must never be read as money.
    if (_activationCode.hasMatch(text)) {
      return _parseSecurityNotice(message, text);
    }
    if (_credited.hasMatch(text)) {
      return _parseMovement(
        message,
        text,
        amountKeyword: 'was credited with',
        direction: TransactionDirection.incoming,
        messageType: MessageType.moneyReceived,
      );
    }
    if (_debited.hasMatch(text)) {
      return _parseMovement(
        message,
        text,
        amountKeyword: 'was debited with',
        direction: TransactionDirection.debit,
        messageType: MessageType.accountDebit,
      );
    }

    return ParseResult.unrecognized(
      provider: provider,
      parserVersion: version,
      warnings: ['Unrecognized Bank of Abyssinia template format'],
    );
  }

  ParseResult _parseMovement(
    SmsMessage message,
    String text, {
    required String amountKeyword,
    required TransactionDirection direction,
    required MessageType messageType,
  }) {
    final amountMinor = TxPatterns.amountAfter(text, amountKeyword);
    if (amountMinor == null) {
      return ParseResult.unrecognized(
        provider: provider,
        parserVersion: version,
        warnings: ['Could not read the amount from this Abyssinia message.'],
      );
    }

    final balanceMinor = TxPatterns.amountMatching(text, TxPatterns.balance);
    final reference =
        _receiptReference.firstMatch(text)?.group(1) ?? TxPatterns.referenceIn(text);
    final occurredAt = TxPatterns.occurredAtIn(text);

    // Only a credit names the other party; a debit notice states none, and
    // inventing one from the account holder's own name would be wrong.
    final counterparty = direction == TransactionDirection.incoming
        ? _cleanParty(_creditedBy.firstMatch(text)?.group(1))
        : null;

    final assessment = assessTransactionFields(
      occurredAt: occurredAt,
      reference: reference,
      reportedBalanceMinor: balanceMinor,
    );

    final transaction = ParsedTransaction(
      id: _uuid.v4(),
      messageId: message.id,
      provider: provider,
      transactionDirection: direction,
      amountMinor: amountMinor,
      currency: 'ETB',
      counterpartyName: counterparty,
      reportedBalanceMinor: balanceMinor,
      transactionAt: occurredAt,
      reference: reference,
      createdAt: DateTime.now().toUtc(),
    );

    return ParseResult(
      status: assessment.status,
      provider: provider,
      category: MessageCategory.financial,
      messageType: messageType,
      parserVersion: version,
      transaction: transaction,
      warnings: assessment.warnings,
      parsedAt: DateTime.now().toUtc(),
    );
  }

  ParseResult _parseSecurityNotice(SmsMessage message, String text) {
    final alert = AlertRecord(
      id: _uuid.v4(),
      messageId: message.id,
      alertType: AlertType.security,
      title: 'Bank of Abyssinia security notice',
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

  String? _cleanParty(String? value) {
    if (value == null) return null;
    final cleaned = value.replaceAll(RegExp(r'\s+'), ' ').trim();
    return cleaned.isEmpty ? null : cleaned;
  }
}
