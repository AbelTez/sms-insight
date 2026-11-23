/// Parse outcome shown in the message archive.
///
/// Unrecognized messages are kept and listed: the doc requires they never be
/// silently discarded.
enum MessageParseState {
  parsed('Parsed'),
  partial('Partial'),
  unrecognized('Unrecognized');

  const MessageParseState(this.label);

  final String label;

  bool get isRecognized => this != MessageParseState.unrecognized;
}

class MessageView {
  const MessageView({
    required this.id,
    required this.sender,
    required this.provider,
    required this.state,
    required this.category,
    required this.receivedAt,
    required this.body,
  });

  final String id;
  final String sender;
  final String provider;
  final MessageParseState state;
  final String category;
  final DateTime receivedAt;
  final String body;
}
