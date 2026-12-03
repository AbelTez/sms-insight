import 'normalization_utils.dart';
import 'parser_result.dart';

/// Field patterns shared by the financial parsers.
///
/// Providers word the same field several ways across templates, and the same
/// provider changes wording over time. Keeping the variants here means a new
/// phrasing is added once, for every parser, instead of being copied into each
/// one and drifting. Every pattern is case-insensitive: real messages are not
/// consistent about capitalisation.
abstract final class TxPatterns {
  const TxPatterns._();

  static const String _amount = r'([\d,]+(?:\.\d{1,2})?)';

  /// "Transaction number: TB123", "Your transaction number is CKN7H2LQ9P",
  /// "Trans ID: CB123456", "Ref FT26327P0QZ4".
  static final RegExp reference = RegExp(
    r'(?:transaction\s+(?:number|id)|trans\s*(?:action)?\s*id|txn\s*(?:number|id)|ref(?:erence)?(?:\s+(?:number|no\.?))?)'
    r'\s*(?:is|:|=)?\s*([A-Za-z0-9]{5,})',
    caseSensitive: false,
  );

  /// "Your current balance is ETB 1,250.50",
  /// "Your current E-Money Account balance is ETB 18,230.50",
  /// "Your Current Balance is ETB 42,110.20", "Balance: ETB 1,500.00".
  static final RegExp balance = RegExp(
    r'(?:current|new|available)?\s*(?:e-?\s?money\s+account\s+|telebirr\s+|account\s+)?'
    r'balance\s*(?:is|:|of)\s*ETB\s*'
    '$_amount',
    caseSensitive: false,
  );

  /// "Service fee: ETB 2.00", "The service fee is ETB 5.00",
  /// "Service charge of ETB 2.00", "Transaction fee: ETB 0.00".
  static final RegExp fee = RegExp(
    r'(?:service|transaction)\s+(?:fee|charge)\s*(?:is|:|of)?\s*ETB\s*'
    '$_amount',
    caseSensitive: false,
  );

  /// "VAT: ETB 0.30", "VAT(15%) of ETB 0.30",
  /// "15% VAT on the service fee is ETB 0.75".
  ///
  /// Bounded to a single sentence so it cannot reach across into an unrelated
  /// figure later in the message.
  static final RegExp vat = RegExp(
    r'vat\b[^.]{0,60}?ETB\s*'
    '$_amount',
    caseSensitive: false,
  );

  /// "Disaster Recovery(5%) of 0.50". A third charge CBE states separately,
  /// and one that often omits the currency.
  static final RegExp otherCharges = RegExp(
    r'disaster\s+recovery\s*(?:\([^)]*\))?\s*(?:is|:|of)?\s*(?:ETB\s*)?'
    '$_amount',
    caseSensitive: false,
  );

  /// "with total of ETB 512.00". When the provider states the total itself
  /// there is nothing to derive, and its figure is the authority.
  static final RegExp statedTotal = RegExp(
    r'(?:with\s+)?total\s+of\s*(?:ETB\s*)?'
    '$_amount',
    caseSensitive: false,
  );

  /// Both the ISO form providers use in newer templates and the day-first form
  /// Ethiopian banks use.
  /// CBE separates the date and time with "at", so that form is accepted too.
  /// The meridiem sits inside the capture on purpose: Dashen writes
  /// "05:31:40 PM", and a group ending at the seconds hands the parser a
  /// time that reads as early morning.
  ///
  /// The year accepts two digits as well, which CBE Birr writes.
  static final RegExp occurredAt = RegExp(
    r'on\s+((?:\d{4}-\d{1,2}-\d{1,2}|\d{1,2}[/-]\d{1,2}[/-]\d{2,4})'
    r'(?:(?:\s+at\s+|[ T])\d{1,2}:\d{2}(?::\d{2})?(?:\s*[AaPp]\.?[Mm]\.?)?)?)',
    caseSensitive: false,
  );

  /// Amounts written with the currency after them: "7,500.00 ETB".
  static final RegExp amountThenCurrency = RegExp(
    r'([\d,]+(?:\.\d{1,2})?)\s*ETB',
    caseSensitive: false,
  );

  /// A timestamp with no "on" in front of it, as Enat Bank appends:
  /// "... 2026-11-10  10:47:09 Man Ende Enat!".
  static final RegExp bareTimestamp = RegExp(
    r'(\d{4}-\d{1,2}-\d{1,2}\s+\d{1,2}:\d{2}(?::\d{2})?)',
  );

  /// The account a message is about: "'5138**011'", "0021**27113001",
  /// "1****4817". Masked by the bank, and kept masked.
  static final RegExp accountNumber = RegExp(
    r"(?:account|a/c)\s*'?([0-9][0-9*]{3,}[0-9*])'?",
    caseSensitive: false,
  );

  static String? accountIn(String text) =>
      accountNumber.firstMatch(text)?.group(1);

  /// Reads a date stated either way round.
  static DateTime? occurredAtOrBareIn(String text) {
    final stated = occurredAtIn(text);
    if (stated != null) return stated;
    final bare = bareTimestamp.firstMatch(text)?.group(1);
    return bare == null ? null : NormalizationUtils.parseDateTime(bare);
  }

  static int? amountAfter(String text, String keyword) {
    return NormalizationUtils.extractAmountWithRegex(
      text,
      RegExp('$keyword\\s+ETB\\s*$_amount', caseSensitive: false),
    );
  }

  static int? amountMatching(String text, RegExp pattern) {
    return NormalizationUtils.extractAmountWithRegex(text, pattern);
  }

  static String? referenceIn(String text) =>
      reference.firstMatch(text)?.group(1)?.trim();

  static DateTime? occurredAtIn(String text) {
    final match = occurredAt.firstMatch(text);
    if (match == null) return null;
    return NormalizationUtils.parseDateTime(match.group(1)!);
  }
}

/// The outcome of checking how complete an extracted transaction is.
class FieldAssessment {
  const FieldAssessment(this.status, this.warnings);

  final ParseStatus status;
  final List<String> warnings;
}

/// Decides whether an extracted transaction counts as fully or partly parsed.
///
/// A transaction is only [ParseStatus.parsed] when the message yielded the
/// fields the rest of the app depends on: when it happened, and the provider's
/// own reference, which is what deduplication and verification rely on.
/// Anything less is [ParseStatus.partial], and the UI marks it so, rather than
/// reporting a clean parse while quietly holding nulls.
FieldAssessment assessTransactionFields({
  required DateTime? occurredAt,
  required String? reference,
  required int? reportedBalanceMinor,
}) {
  final warnings = <String>[];
  if (occurredAt == null) warnings.add('Transaction date was not stated.');
  if (reference == null) warnings.add('Provider reference was not stated.');
  if (reportedBalanceMinor == null) {
    warnings.add('Reported balance was not stated.');
  }

  final missingEssential = occurredAt == null || reference == null;
  return FieldAssessment(
    missingEssential ? ParseStatus.partial : ParseStatus.parsed,
    warnings,
  );
}
