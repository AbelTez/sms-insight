/// How a transaction is presented. Mirrors the five types the reference design
/// renders, which in turn match the doc's `transaction_type` column.
enum TxKind {
  received('Received'),
  refund('Refund'),
  sent('Sent'),
  debit('Debit'),
  payment('Payment');

  const TxKind(this.label);

  final String label;

  /// Incoming types are rendered in the success tone with a leading "+".
  bool get isIncoming => this == TxKind.received || this == TxKind.refund;
}

/// Whether the parser filled every field it expected to, or only some.
enum ParseState {
  parsed('Fully parsed'),
  partial('Partially parsed');

  const ParseState(this.label);

  final String label;
}

/// A transaction as the UI needs it.
///
/// Phase 1 builds these from sample data; from Phase 4 they are mapped from
/// `ParsedTransaction` rows. Nullable fields mean "the message did not state
/// this" and must render as "Not stated" rather than as zero.
class TransactionView {
  const TransactionView({
    required this.id,
    required this.kind,
    required this.amount,
    required this.provider,
    required this.occurredAt,
    required this.reference,
    required this.parseState,
    required this.rawSms,
    this.counterparty,
    this.counterpartyPhone,
    this.fee,
    this.vat,
    this.reportedBalance,
  });

  final String id;
  final TxKind kind;
  final double amount;
  final String provider;
  final DateTime occurredAt;
  final String reference;
  final ParseState parseState;
  final String rawSms;

  /// Null when the message named no counterparty. The UI shows a neutral
  /// fallback instead of inventing one.
  final String? counterparty;
  final String? counterpartyPhone;
  final double? fee;
  final double? vat;
  final double? reportedBalance;

  bool get hasCounterparty => counterparty != null && counterparty!.isNotEmpty;

  String get counterpartyLabel => hasCounterparty ? counterparty! : 'Unknown counterparty';

  /// Only computed for outgoing transactions that actually stated a fee.
  ///
  /// The doc is explicit that fees must never be added to a transfer amount
  /// and labelled a total unless the message supports it, so this stays null
  /// whenever the fee is unknown.
  double? get totalDebited {
    if (kind.isIncoming || fee == null) return null;
    return amount + fee! + (vat ?? 0);
  }
}
