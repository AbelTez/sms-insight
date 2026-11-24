import 'package:uuid/uuid.dart';

import '../../../../alerts/domain/alert_model.dart';
import '../../../../messages/domain/sms_message.dart';
import '../../../../transactions/domain/transaction_model.dart';
import '../../normalization_utils.dart';
import '../../parser_result.dart';
import '../../transaction_patterns.dart';

/// Telebirr templates: incoming and outgoing transfers, merchant payments,
/// airtime purchases and security codes.
class TelebirrParser implements SmsParser {
  @override
  ProviderType get provider => ProviderType.telebirr;

  @override
  String get version => '1.1.0';

  final _uuid = const Uuid();

  static final _securityCode = RegExp(
    r'verification code|\botp\b|security code',
    caseSensitive: false,
  );
  static final _received = RegExp(r'received\s+ETB', caseSensitive: false);
  static final _transferred = RegExp(r'transferred\s+ETB', caseSensitive: false);
  static final _paid = RegExp(r'paid\s+ETB', caseSensitive: false);
  static final _airtime = RegExp(r'bought\s+ETB.*airtime', caseSensitive: false);

  /// "from ABEBE KEBEDE (2519****1234)" and "from Abebe Kebede(2519****4521)".
  static final _counterpartyWithPhone = RegExp(
    r'(?:from|to)\s+([^(]+?)\s*\(([^)]+)\)',
    caseSensitive: false,
  );
  static final _counterpartyNameOnly = RegExp(
    r'(?:from|to)\s+(.+?)\s+on\s+\d',
    caseSensitive: false,
  );

  @override
  bool canParse(SmsMessage message) {
    final sender = message.sender?.toLowerCase().trim() ?? '';
    if (sender == 'telebirr' || sender == '127' || sender.contains('telebirr')) {
      return true;
    }
    final body = message.body.toLowerCase();
    return body.contains('telebirr') || body.contains('e-money account');
  }

  @override
  ParseResult parse(SmsMessage message) {
    final text = NormalizationUtils.normalizeText(message.body);

    if (_securityCode.hasMatch(text)) {
      return _parseSecurityAlert(message, text);
    }
    if (_received.hasMatch(text)) {
      return _parseTransfer(
        message,
        text,
        keyword: 'received',
        direction: TransactionDirection.incoming,
        messageType: MessageType.moneyReceived,
      );
    }
    if (_transferred.hasMatch(text)) {
      return _parseTransfer(
        message,
        text,
        keyword: 'transferred',
        direction: TransactionDirection.outgoing,
        messageType: MessageType.moneySent,
      );
    }
    if (_paid.hasMatch(text)) {
      return _parseTransfer(
        message,
        text,
        keyword: 'paid',
        direction: TransactionDirection.payment,
        messageType: MessageType.payment,
      );
    }
    if (_airtime.hasMatch(text)) {
      return _parseAirtime(message, text);
    }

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
      title: 'Telebirr security code',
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

  /// Transfers, payments and anything else shaped as
  /// `<verb> ETB <amount> <to|from> <party> on <date>`, which is every
  /// Telebirr money template.
  ParseResult _parseTransfer(
    SmsMessage message,
    String text, {
    required String keyword,
    required TransactionDirection direction,
    required MessageType messageType,
  }) {
    final amountMinor = TxPatterns.amountAfter(text, keyword);
    if (amountMinor == null) {
      return ParseResult.unrecognized(
        provider: provider,
        parserVersion: version,
        warnings: ['Could not read the amount from this Telebirr message.'],
      );
    }

    String? counterpartyName;
    String? counterpartyPhone;
    final withPhone = _counterpartyWithPhone.firstMatch(text);
    if (withPhone != null) {
      counterpartyName = withPhone.group(1)?.trim();
      counterpartyPhone = NormalizationUtils.maskPhoneNumber(withPhone.group(2)!);
    } else {
      counterpartyName = _counterpartyNameOnly.firstMatch(text)?.group(1)?.trim();
    }

    final occurredAt = TxPatterns.occurredAtIn(text);
    final reference = TxPatterns.referenceIn(text);
    final feeMinor = TxPatterns.amountMatching(text, TxPatterns.fee);
    final vatMinor = TxPatterns.amountMatching(text, TxPatterns.vat);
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
      transactionDirection: direction,
      amountMinor: amountMinor,
      currency: 'ETB',
      feeMinor: feeMinor,
      taxMinor: vatMinor,
      totalDebitMinor: _totalDebit(
        direction: direction,
        amountMinor: amountMinor,
        feeMinor: feeMinor,
        vatMinor: vatMinor,
      ),
      counterpartyName: counterpartyName,
      counterpartyPhone: counterpartyPhone,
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

  ParseResult _parseAirtime(SmsMessage message, String text) {
    final amountMinor = TxPatterns.amountAfter(text, 'bought');
    if (amountMinor == null) {
      return ParseResult.unrecognized(
        provider: provider,
        parserVersion: version,
        warnings: ['Could not read the airtime amount from this Telebirr message.'],
      );
    }

    final phoneMatch = RegExp(
      r'airtime for\s+(\S+?)\s+on\s+',
      caseSensitive: false,
    ).firstMatch(text);

    final occurredAt = TxPatterns.occurredAtIn(text);
    final reference = TxPatterns.referenceIn(text);
    final feeMinor = TxPatterns.amountMatching(text, TxPatterns.fee);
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
      transactionDirection: TransactionDirection.payment,
      amountMinor: amountMinor,
      currency: 'ETB',
      feeMinor: feeMinor,
      totalDebitMinor: _totalDebit(
        direction: TransactionDirection.payment,
        amountMinor: amountMinor,
        feeMinor: feeMinor,
        vatMinor: null,
      ),
      counterpartyName: 'Airtime recharge',
      counterpartyPhone: phoneMatch != null
          ? NormalizationUtils.maskPhoneNumber(phoneMatch.group(1)!)
          : null,
      reportedBalanceMinor: balanceMinor,
      transactionAt: occurredAt,
      reference: reference,
      createdAt: DateTime.now().toUtc(),
    );

    return ParseResult(
      status: assessment.status,
      provider: provider,
      category: MessageCategory.financial,
      messageType: MessageType.payment,
      parserVersion: version,
      transaction: transaction,
      warnings: assessment.warnings,
      parsedAt: DateTime.now().toUtc(),
    );
  }
}

/// The total actually taken from the account.
///
/// Returns null unless the message stated a fee. Adding an assumed zero fee
/// would turn "we do not know the charges" into "there were no charges", which
/// is a claim the message does not make. Incoming money has no total to state.
int? _totalDebit({
  required TransactionDirection direction,
  required int amountMinor,
  required int? feeMinor,
  required int? vatMinor,
}) {
  if (direction == TransactionDirection.incoming) return null;
  if (feeMinor == null) return null;
  return amountMinor + feeMinor + (vatMinor ?? 0);
}
