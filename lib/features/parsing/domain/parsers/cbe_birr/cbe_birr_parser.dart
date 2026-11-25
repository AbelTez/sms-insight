import 'package:uuid/uuid.dart';

import '../../../../messages/domain/sms_message.dart';
import '../../../../transactions/domain/transaction_model.dart';
import '../../normalization_utils.dart';
import '../../parser_result.dart';
import '../../transaction_patterns.dart';

/// CBE Birr, the wallet, which is not the bank account.
///
/// Its notation differs from every other provider here: amounts are written
/// "1,000.00Br." rather than "ETB 1,000.00", dates use dashes and sometimes a
/// two-digit year, and two identifiers share one field. Some notices arrive
/// in Amharic, which is not a variant to normalise away — it is how the
/// provider writes to its customers, so it is parsed as it comes.
class CbeBirrParser implements SmsParser {
  @override
  ProviderType get provider => ProviderType.cbeBirr;

  @override
  String get version => '1.0.0';

  final _uuid = const Uuid();

  /// Amounts written "1,000.00Br." rather than with a currency prefix.
  static const String _birr = r'([\d,]+(?:\.\d{1,2})?)\s*Br\.?';

  static final _transferredOut = RegExp(
    r'successfully transferred\s*' + _birr,
    caseSensitive: false,
  );
  static final _receivedEtb = RegExp(
    r'received\s+ETB\s*([\d,]+(?:\.\d{1,2})?)',
    caseSensitive: false,
  );

  /// "ገቢ አድርገዋል" is the credit notice: money was put into the wallet.
  static final _amharicCredit = RegExp(r'ገቢ\s*አድርገዋል');
  static final _amharicAmount = RegExp(r'ላይ\s*' + _birr);

  /// "Your CBEBirr account balance is 17,609.97Br." and the Amharic
  /// "አሁን ያሎት  ሂሳብ 20,059.97Br. ነዉ".
  static final _balance = RegExp(
    r'(?:balance\s*(?:is|:)?|ሂሳብ)\s*' + _birr,
    caseSensitive: false,
  );

  /// "Txn ID DKO91WDTFTZ,FT26328K8H1R" holds two identifiers. The first is
  /// the wallet's own; the second belongs to the bank leg of the transfer.
  /// Only the first identifies this record.
  static final _txnId = RegExp(
    r'(?:Txn\s*ID|Trans\s*ID)\s*:?\s*([A-Za-z0-9]+)',
    caseSensitive: false,
  );

  /// "በደረሰኝ ቁጠር DKK11VX2LAX" — the same field, in Amharic.
  static final _amharicReference = RegExp(r'ቁጠር\s*([A-Za-z0-9]+)');

  /// "to 1000595564817-SAMPLE NAME on 24-11-2026": the account number is
  /// joined to the name by a dash.
  static final _recipient = RegExp(
    r'to\s+\d+-\s*([^.]+?)\s+on\s+\d',
    caseSensitive: false,
  );

  /// "from 2519****8888 on 22/11/2026": the other party, which in this
  /// template is a masked number rather than a name.
  static final _sender = RegExp(
    r'from\s+(\S+)\s+on\s+\d',
    caseSensitive: false,
  );

  static final _date = RegExp(
    r'(?:on|በቀን)\s+(\d{1,2}[-/]\d{1,2}[-/]\d{2,4}(?:\s+\d{1,2}:\d{2}(?::\d{2})?)?)',
    caseSensitive: false,
  );

  @override
  bool canParse(SmsMessage message) {
    final sender = (message.sender ?? '')
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z]'), '');
    if (sender.contains('cbebirr')) return true;

    final body = message.body.toLowerCase();
    return body.contains('cbebirr') ||
        body.contains('cbe birr') ||
        body.contains('የcbe birr');
  }

  @override
  ParseResult parse(SmsMessage message) {
    final text = NormalizationUtils.normalizeText(message.body);

    if (_transferredOut.hasMatch(text)) {
      return _parse(
        message,
        text,
        amountMinor: _minorFrom(_transferredOut.firstMatch(text)),
        direction: TransactionDirection.outgoing,
        messageType: MessageType.moneySent,
        counterparty: _recipient.firstMatch(text)?.group(1)?.trim(),
      );
    }
    if (_receivedEtb.hasMatch(text)) {
      final party = _sender.firstMatch(text)?.group(1)?.trim();
      // A masked number is a phone, not a name, and must stay in its own
      // field so the UI does not present digits as a person.
      final looksLikePhone = party != null && RegExp(r'^[\d*+]').hasMatch(party);
      return _parse(
        message,
        text,
        amountMinor: _minorFrom(_receivedEtb.firstMatch(text)),
        direction: TransactionDirection.incoming,
        messageType: MessageType.moneyReceived,
        counterparty: looksLikePhone ? null : party,
        counterpartyPhone: looksLikePhone
            ? NormalizationUtils.maskPhoneNumber(party)
            : null,
      );
    }
    if (_amharicCredit.hasMatch(text)) {
      return _parse(
        message,
        text,
        amountMinor: _minorFrom(_amharicAmount.firstMatch(text)),
        direction: TransactionDirection.incoming,
        messageType: MessageType.moneyReceived,
        counterparty: null,
      );
    }

    return ParseResult.unrecognized(
      provider: provider,
      parserVersion: version,
      warnings: ['Unrecognized CBE Birr template format'],
    );
  }

  ParseResult _parse(
    SmsMessage message,
    String text, {
    required int? amountMinor,
    required TransactionDirection direction,
    required MessageType messageType,
    required String? counterparty,
    String? counterpartyPhone,
  }) {
    if (amountMinor == null) {
      return ParseResult.unrecognized(
        provider: provider,
        parserVersion: version,
        warnings: ['Could not read the amount from this CBE Birr message.'],
      );
    }

    final reference = _txnId.firstMatch(text)?.group(1) ??
        _amharicReference.firstMatch(text)?.group(1);
    final occurredAt = NormalizationUtils.parseDateTime(
      _date.firstMatch(text)?.group(1) ?? '',
    );
    final balanceMinor = _minorFrom(_balance.firstMatch(text)) ??
        TxPatterns.amountMatching(text, TxPatterns.balance);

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

  static int? _minorFrom(RegExpMatch? match) {
    if (match == null) return null;
    return NormalizationUtils.parseAmountToMinor(match.group(1)!);
  }
}
