import '../../parsing/domain/message_source.dart';
import '../../parsing/domain/parser_result.dart';

/// Represents a raw SMS message received on the device
class SmsMessage {
  final String id;
  final String? sender;
  final String body;
  final DateTime receivedAt;
  final ProviderType provider;
  final MessageCategory category;
  final MessageType messageType;
  final ParseStatus processingStatus;
  final String? parserVersion;
  final String fingerprint;
  final DateTime createdAt;

  /// How this message arrived. Defaults to the untrusted case so a message
  /// can only become trusted by being explicitly marked as received.
  final MessageSource source;

  const SmsMessage({
    required this.id,
    this.sender,
    required this.body,
    required this.receivedAt,
    this.provider = ProviderType.unknown,
    this.category = MessageCategory.unknown,
    this.messageType = MessageType.unknown,
    this.processingStatus = ParseStatus.unrecognized,
    this.parserVersion,
    required this.fingerprint,
    required this.createdAt,
    this.source = MessageSource.manualImport,
  });

  SmsMessage copyWith({
    String? id,
    String? sender,
    String? body,
    DateTime? receivedAt,
    ProviderType? provider,
    MessageCategory? category,
    MessageType? messageType,
    ParseStatus? processingStatus,
    String? parserVersion,
    String? fingerprint,
    DateTime? createdAt,
    MessageSource? source,
  }) {
    return SmsMessage(
      id: id ?? this.id,
      sender: sender ?? this.sender,
      body: body ?? this.body,
      receivedAt: receivedAt ?? this.receivedAt,
      provider: provider ?? this.provider,
      category: category ?? this.category,
      messageType: messageType ?? this.messageType,
      processingStatus: processingStatus ?? this.processingStatus,
      parserVersion: parserVersion ?? this.parserVersion,
      fingerprint: fingerprint ?? this.fingerprint,
      createdAt: createdAt ?? this.createdAt,
      source: source ?? this.source,
    );
  }
}
