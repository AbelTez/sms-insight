/// How a transaction is presented. Mirrors the five types the reference design
/// renders, which in turn match the doc's `transaction_type` column.
enum TxKind {
  received('Received'),
  sent('Sent'),
  debit('Debit'),
  payment('Payment');

  const TxKind(this.label);

  final String label;

  /// Incoming transfers are rendered in the success tone with a leading "+".
  bool get isIncoming => this == TxKind.received;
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
    this.categoryId,
    this.remark,
    this.counterparty,
    this.counterpartyPhone,
    this.senderAddress,
    this.accountRef,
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

  /// What the user filed this under, or null while nobody has said. Null is
  /// a state the UI shows rather than hides: an uncategorised transaction is
  /// one the month's breakdown cannot account for.
  final String? categoryId;

  /// The note the user attached when they made the transfer, where the
  /// provider echoed it back.
  final String? remark;

  /// Null when the message named no counterparty. The UI shows a neutral
  /// fallback instead of inventing one.
  final String? counterparty;
  final String? counterpartyPhone;

  /// The address the message arrived from, as the network reported it.
  ///
  /// Shown on the detail screen because it is the evidence behind the record:
  /// everything else was read out of a message body, but this is who sent it.
  final String? senderAddress;

  /// Which of the user's own accounts moved, as the bank masked it.
  final String? accountRef;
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
