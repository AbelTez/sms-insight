import '../../messages/domain/sms_message.dart';
import '../../parsing/domain/parser_registry.dart';
import '../../parsing/domain/parser_result.dart';
import 'message_store.dart';

/// Takes in one message: parse it, decide whether it may be recorded, and
/// persist it.
///
/// This is the only way anything reaches the database, which is what makes the
/// trust rule enforceable in one place: a message that did not arrive through
/// the receiver is refused here, before parsing is even attempted, so no code
/// path can accidentally record figures from text a person supplied.
/// Supplies the sender addresses the user has vouched for.
typedef TrustedSenderLookup = Future<Map<String, ProviderType>> Function();

class IngestMessageUseCase {
  IngestMessageUseCase({
    required this.store,
    ParserRegistry? registry,
    this.trustedSenders,
  }) : _registry = registry ?? ParserRegistry();

  final MessageStore store;
  final ParserRegistry _registry;

  /// Null means built-in addresses only.
  final TrustedSenderLookup? trustedSenders;

  Future<IngestReport> call(SmsMessage incoming) async {
    if (!incoming.source.isTrustedForAnalytics) {
      return const IngestReport(IngestOutcome.refused);
    }

    // Read per message rather than cached, so adding an address takes effect
    // on the next message without restarting the app.
    final trusted = await trustedSenders?.call() ?? const <String, ProviderType>{};
    final result = _registry.parse(incoming, trustedSenders: trusted);

    // Derived records require a verified provider address as well as a
    // trusted source; an unrecognised message is kept but yields nothing.
    final includeDerived = result.mayEnterAnalytics;

    final wrote = await store.writeIngest(
      message: incoming,
      result: result,
      includeDerived: includeDerived,
    );

    if (!wrote) {
      return IngestReport(IngestOutcome.duplicate, messageId: incoming.id, result: result);
    }

    return IngestReport(
      includeDerived ? IngestOutcome.recorded : IngestOutcome.storedOnly,
      messageId: incoming.id,
      result: result,
    );
  }
}
