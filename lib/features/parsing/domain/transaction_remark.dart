/// Reads back the note the user attached when they made the transfer.
///
/// Several providers let you type a reason at the ATM or in the app, and
/// echo it in the confirmation SMS. Where they do, it is the best category
/// signal the app will ever get: it was written by the person who knows what
/// the money was for, at the moment they spent it.
///
/// Extracted from the message body here rather than in each parser. The
/// wording of the surrounding receipt differs by bank, but a labelled note
/// does not, and seven parsers each growing their own copy of this would
/// drift apart within a month.
///
/// The labels below are the ones in common use. Which providers actually
/// echo a remark has not been confirmed against real messages yet — when it
/// is, adding a label is one line here rather than a change to a parser.
abstract final class TransactionRemark {
  const TransactionRemark._();

  /// Label, then the note up to the end of the sentence or line.
  ///
  /// Stops at a full stop followed by a space or the end, so "Reason: school
  /// fee. Your balance is..." keeps the reason and drops the receipt. A bare
  /// full stop is not a terminator, or an amount inside a note would cut it.
  static final RegExp _labelled = RegExp(
    r'\b(?:reason|remark|remarks|note|narrative|purpose|description|memo)'
    r'\s*[:\-]\s*'
    r'(.+?)'
    r'(?=\s*(?:[\r\n]|\.\s|\.$|$))',
    caseSensitive: false,
  );

  /// Noise some providers put in the field when the user left it empty.
  static const _empty = {'n/a', 'na', 'none', 'nil', '-', '--', 'null', 'no reason'};

  /// The note, or null when the message carried none.
  static String? extract(String body) {
    final match = _labelled.firstMatch(body);
    if (match == null) return null;

    final raw = match.group(1);
    if (raw == null) return null;

    final cleaned = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (cleaned.isEmpty) return null;
    if (_empty.contains(cleaned.toLowerCase())) return null;

    // A "reason" the length of a paragraph is the parser having matched the
    // rest of the receipt, not something a person typed on a keypad.
    if (cleaned.length > 80) return null;

    return cleaned;
  }
}
