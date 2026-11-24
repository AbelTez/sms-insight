import '../../messages/domain/sms_message.dart';
import '../../parsing/domain/parser_result.dart';

/// What happened to a message the app took in.
enum IngestOutcome {
  /// Stored, and its transaction, balances or alerts were recorded.
  recorded,

  /// Stored verbatim, but nothing was derived from it: either no parser
  /// understood it, or its origin does not permit recording. It stays
  /// available to read and to reprocess after a parser improves.
  storedOnly,

  /// Already present. Nothing was written, so no figure is counted twice.
  duplicate,

  /// Not stored at all, because it did not come from the receiver. Pasted and
  /// shared messages are inspected, never recorded.
  refused,
}

class IngestReport {
  const IngestReport(this.outcome, {this.messageId, this.result});

  final IngestOutcome outcome;
  final String? messageId;
  final ParseResult? result;

  bool get didRecord => outcome == IngestOutcome.recorded;
}

/// Persistence boundary for ingestion.
///
/// Declared here, in the domain, so the ingestion rules can be tested without
/// a database, and so the rules do not depend on how storage happens to work.
abstract interface class MessageStore {
  /// Writes a message and, when [includeDerived] is true, the records parsed
  /// from it — all within one transaction.
  ///
  /// Returns false when the message's fingerprint is already present, in which
  /// case nothing is written. The check happens inside the transaction, so two
  /// deliveries of the same message racing each other cannot both get through.
  Future<bool> writeIngest({
    required SmsMessage message,
    required ParseResult result,
    required bool includeDerived,
  });
}
