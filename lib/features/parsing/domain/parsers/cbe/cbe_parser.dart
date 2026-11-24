import 'package:uuid/uuid.dart';

import '../../../../messages/domain/sms_message.dart';
import '../../../../transactions/domain/transaction_model.dart';
import '../../normalization_utils.dart';
import '../../parser_result.dart';
import '../../transaction_patterns.dart';

/// Commercial Bank of Ethiopia templates, including CBEBirr.
///
/// CBE wording varies across channels: some messages name the counterparty,
/// some carry a reference, and the account-debit template often states neither.
/// Each field is read independently so a message missing one still yields the
/// others, and the result is marked partial rather than reported as complete.
class CbeParser implements SmsParser {
  @override
  ProviderType get provider => ProviderType.cbe;

  @override
  String get version => '1.1.0';

  final _uuid = const Uuid();

  static final _cbeBirr = RegExp(r'cbebirr', caseSensitive: false);
  static final _credited = RegExp(r'credited with\s+ETB', caseSensitive: false);
  static final _debited = RegExp(r'debited with\s+ETB', caseSensitive: false);
  static final _forTransferTo = RegExp(r'for transfer to', caseSensitive: false);
  static final _paid = RegExp(r'(?:you have |)paid\s+ETB', caseSensitive: false);

  /// "A debit transaction of ETB 500.00 has occurred on your account".
  static final _debitTransaction = RegExp(
    r'debit transaction of\s+ETB',
    caseSensitive: false,
  );

  /// "You have successfully transferred ETB 300.00 from account A to account B".
  static final _transferredOut = RegExp(
    r'successfully transferred\s+ETB',
    caseSensitive: false,
  );

  /// "You have received ETB 600.00 from account 19688 (Name)".
  static final _receivedIn = RegExp(r'received\s+ETB', caseSensitive: false);

  /// CBE names the other party in brackets after the account number.
  static final _bracketedParty = RegExp(r'\(\s*([A-Za-z][^)]{2,})\)');

  /// Neither template carries a "Ref:" field, but both link to a receipt
  /// whose identifier is the provider's own reference, which is what
  /// deduplication needs.
  static final _receiptReference = RegExp(
    r'(?:BranchReceipt/|mbreciept\.cbe\.com\.et/)([A-Za-z0-9-]{6,})',
    caseSensitive: false,
  );

  /// "by ABEBE BIKILA.", "from Hanna Girma on 21/11/2026".
  static final _creditedFrom = RegExp(
    r'(?:\bby|\bfrom)\s+([A-Za-z][^.]*?)(?:\s+on\s+\d|\.|$)',
    caseSensitive: false,
  );

  /// "for transfer to KEBEDE DERESSE.", "to Shoa Supermarket on 22/11/2026".
  static final _debitedTo = RegExp(
    r'\bto\s+([A-Za-z][^.]*?)(?:\s+on\s+\d|\.|$)',
    caseSensitive: false,
  );

  /// Where a card or cash debit happened: "at ATM-BOLE-01", "at POS MERKATO".
  /// Anchored on a letter so the time in "at 16:05:10" cannot be mistaken for
  /// a location.
  static final _debitedAt = RegExp(
    r'\bat\s+([A-Za-z][A-Za-z0-9\-]*(?:[ ][A-Za-z0-9\-]+)*)',
  );

  @override
  bool canParse(SmsMessage message) {
    final sender = message.sender?.toLowerCase().trim() ?? '';
    if (sender == 'cbe' || sender == 'cbebirr' || sender.contains('commercial bank')) {
      return true;
    }
    // Wording is only consulted when there is no sender to trust, and the
    // registry records that the provider was not verified.
    final body = message.body.toLowerCase();
    return body.contains('commercial bank of ethiopia') ||
        body.contains('banking with cbe') ||
        body.contains('cbebirr') ||
        body.contains('cbe account');
  }

  @override
  ParseResult parse(SmsMessage message) {
    final text = NormalizationUtils.normalizeText(message.body);

    if (_cbeBirr.hasMatch(text) ||
        (message.sender?.toLowerCase().contains('cbebirr') ?? false)) {
      return _parseCbeBirr(message, text);
    }
    if (_credited.hasMatch(text)) {
      return _parseMovement(
        message,
        text,
        amountKeyword: 'credited with',
        direction: TransactionDirection.incoming,
        messageType: MessageType.moneyReceived,
      );
    }
    if (_receivedIn.hasMatch(text)) {
      return _parseMovement(
        message,
        text,
        amountKeyword: 'received',
        direction: TransactionDirection.incoming,
        messageType: MessageType.moneyReceived,
      );
    }
    if (_transferredOut.hasMatch(text)) {
      return _parseMovement(
        message,
        text,
        amountKeyword: 'successfully transferred',
        direction: TransactionDirection.outgoing,
        messageType: MessageType.moneySent,
      );
    }
    // Checked before the generic debit branch: this template says "debit
    // transaction of", never "debited with".
    if (_debitTransaction.hasMatch(text)) {
      return _parseMovement(
        message,
        text,
        amountKeyword: 'debit transaction of',
        direction: TransactionDirection.debit,
        messageType: MessageType.accountDebit,
      );
    }
    if (_debited.hasMatch(text) && _forTransferTo.hasMatch(text)) {
      return _parseMovement(
        message,
        text,
        amountKeyword: 'debited with',
        direction: TransactionDirection.outgoing,
        messageType: MessageType.moneySent,
      );
    }
    if (_debited.hasMatch(text)) {
      return _parseMovement(
        message,
        text,
        amountKeyword: 'debited with',
        direction: TransactionDirection.debit,
        messageType: MessageType.accountDebit,
      );
    }
    if (_paid.hasMatch(text)) {
      return _parseMovement(
        message,
        text,
        amountKeyword: 'paid',
        direction: TransactionDirection.payment,
        messageType: MessageType.payment,
      );
    }

    return ParseResult.unrecognized(
      provider: provider,
      parserVersion: version,
      warnings: ['Unrecognized CBE template format'],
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
        warnings: ['Could not read the amount from this CBE message.'],
      );
    }

    final String? counterparty;
    if (direction == TransactionDirection.incoming) {
      counterparty = _bracketedParty.firstMatch(text)?.group(1)?.trim() ??
          _creditedFrom.firstMatch(text)?.group(1)?.trim();
    } else {
      // A bracketed name is the clearest signal CBE gives; then a named
      // recipient, then the terminal or merchant location, which is the only
      // counterparty a cash or card debit states.
      counterparty = _bracketedParty.firstMatch(text)?.group(1)?.trim() ??
          _debitedTo.firstMatch(text)?.group(1)?.trim() ??
          _debitedAt.firstMatch(text)?.group(1)?.trim();
    }

    final occurredAt = TxPatterns.occurredAtIn(text);
    final reference =
        TxPatterns.referenceIn(text) ?? _receiptReference.firstMatch(text)?.group(1);
    final feeMinor = TxPatterns.amountMatching(text, TxPatterns.fee);
    final vatMinor = TxPatterns.amountMatching(text, TxPatterns.vat);
    final otherChargesMinor = TxPatterns.amountMatching(text, TxPatterns.otherCharges);
    final statedTotalMinor = TxPatterns.amountMatching(text, TxPatterns.statedTotal);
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
      otherChargesMinor: otherChargesMinor,
      // The provider's own total wins where it states one; otherwise a total
      // is only derived from charges it actually stated.
      totalDebitMinor: switch ((direction, statedTotalMinor, feeMinor)) {
        (TransactionDirection.incoming, _, _) => null,
        (_, final int stated, _) => stated,
        (_, _, final int fee) => amountMinor + fee + (vatMinor ?? 0) + (otherChargesMinor ?? 0),
        _ => null,
      },
      counterpartyName: _cleanCounterparty(counterparty),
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

  ParseResult _parseCbeBirr(SmsMessage message, String text) {
    final isIncoming = _credited.hasMatch(text) ||
        RegExp(r'received\s+ETB', caseSensitive: false).hasMatch(text);

    final amountMinor = TxPatterns.amountAfter(text, isIncoming ? 'received' : 'paid') ??
        TxPatterns.amountAfter(text, isIncoming ? 'credited with' : 'debited with');

    if (amountMinor == null) {
      return ParseResult.unrecognized(
        provider: provider,
        parserVersion: version,
        warnings: ['Could not read the amount from this CBEBirr message.'],
      );
    }

    final partyMatch = RegExp(
      r'(?:from|to)\s+(\S+)\s+on\s+\d',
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

    final party = partyMatch?.group(1)?.trim();
    final looksLikePhone = party != null && RegExp(r'^[\d*+]').hasMatch(party);

    final transaction = ParsedTransaction(
      id: _uuid.v4(),
      messageId: message.id,
      provider: provider,
      transactionDirection:
          isIncoming ? TransactionDirection.incoming : TransactionDirection.payment,
      amountMinor: amountMinor,
      currency: 'ETB',
      feeMinor: feeMinor,
      totalDebitMinor: isIncoming || feeMinor == null ? null : amountMinor + feeMinor,
      counterpartyName: looksLikePhone ? null : _cleanCounterparty(party),
      counterpartyPhone:
          looksLikePhone ? NormalizationUtils.maskPhoneNumber(party) : null,
      reportedBalanceMinor: balanceMinor,
      transactionAt: occurredAt,
      reference: reference,
      createdAt: DateTime.now().toUtc(),
    );

    return ParseResult(
      status: assessment.status,
      provider: provider,
      category: MessageCategory.financial,
      messageType: isIncoming ? MessageType.moneyReceived : MessageType.payment,
      parserVersion: version,
      transaction: transaction,
      warnings: assessment.warnings,
      parsedAt: DateTime.now().toUtc(),
    );
  }

  /// Drops trailing noise the capture can pick up, and treats an empty result
  /// as no counterparty rather than as a blank name.
  String? _cleanCounterparty(String? value) {
    if (value == null) return null;
    final cleaned = value
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll(RegExp(r'[,;:]+$'), '')
        .trim();
    if (cleaned.isEmpty) return null;
    // "your account", "the account" and similar are template wording, not a
    // counterparty.
    if (RegExp(r'^(your|the|a)\b', caseSensitive: false).hasMatch(cleaned)) {
      return null;
    }
    return cleaned;
  }
}
