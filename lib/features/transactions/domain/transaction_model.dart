import '../../parsing/domain/parser_result.dart';

/// Direction / role of transaction
enum TransactionDirection {
  incoming,
  outgoing,
  debit,
  payment,
  refund,
  unknown;

  static TransactionDirection fromString(String? value) {
    if (value == null) return TransactionDirection.unknown;
    switch (value.toLowerCase().trim()) {
      case 'incoming':
      case 'received':
        return TransactionDirection.incoming;
      case 'outgoing':
      case 'sent':
      case 'transferred':
        return TransactionDirection.outgoing;
      case 'debit':
      case 'debited':
        return TransactionDirection.debit;
      case 'payment':
      case 'paid':
        return TransactionDirection.payment;
      case 'refund':
        return TransactionDirection.refund;
      default:
        return TransactionDirection.unknown;
    }
  }
}

/// Represents an extracted financial transaction
class ParsedTransaction {
  final String id;
  final String messageId;
  final ProviderType provider;
  final TransactionDirection transactionDirection;
  final int amountMinor; // Stored in minor currency units (e.g. 100 ETB = 10000)
  final String currency; // e.g. "ETB"
  final int? feeMinor;
  final int? taxMinor;
  final int? otherChargesMinor;
  final int? totalDebitMinor;
  final String? counterpartyName;
  final String? counterpartyPhone; // Masked phone number (e.g. +2519****1234)
  final int? reportedBalanceMinor;
  final DateTime? transactionAt;
  final String? reference;
  final DateTime createdAt;

  const ParsedTransaction({
    required this.id,
    required this.messageId,
    required this.provider,
    required this.transactionDirection,
    required this.amountMinor,
    this.currency = 'ETB',
    this.feeMinor,
    this.taxMinor,
    this.otherChargesMinor,
    this.totalDebitMinor,
    this.counterpartyName,
    this.counterpartyPhone,
    this.reportedBalanceMinor,
    this.transactionAt,
    this.reference,
    required this.createdAt,
  });

  /// Helper conversions to major units (decimal)
  double get amount => amountMinor / 100.0;
  double? get fee => feeMinor != null ? feeMinor! / 100.0 : null;
  double? get tax => taxMinor != null ? taxMinor! / 100.0 : null;
  double? get totalDebit =>
      totalDebitMinor != null ? totalDebitMinor! / 100.0 : null;
  double? get reportedBalance =>
      reportedBalanceMinor != null ? reportedBalanceMinor! / 100.0 : null;

  ParsedTransaction copyWith({
    String? id,
    String? messageId,
    ProviderType? provider,
    TransactionDirection? transactionDirection,
    int? amountMinor,
    String? currency,
    int? feeMinor,
    int? taxMinor,
    int? otherChargesMinor,
    int? totalDebitMinor,
    String? counterpartyName,
    String? counterpartyPhone,
    int? reportedBalanceMinor,
    DateTime? transactionAt,
    String? reference,
    DateTime? createdAt,
  }) {
    return ParsedTransaction(
      id: id ?? this.id,
      messageId: messageId ?? this.messageId,
      provider: provider ?? this.provider,
      transactionDirection: transactionDirection ?? this.transactionDirection,
      amountMinor: amountMinor ?? this.amountMinor,
      currency: currency ?? this.currency,
      feeMinor: feeMinor ?? this.feeMinor,
      taxMinor: taxMinor ?? this.taxMinor,
      otherChargesMinor: otherChargesMinor ?? this.otherChargesMinor,
      totalDebitMinor: totalDebitMinor ?? this.totalDebitMinor,
      counterpartyName: counterpartyName ?? this.counterpartyName,
      counterpartyPhone: counterpartyPhone ?? this.counterpartyPhone,
      reportedBalanceMinor: reportedBalanceMinor ?? this.reportedBalanceMinor,
      transactionAt: transactionAt ?? this.transactionAt,
      reference: reference ?? this.reference,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
