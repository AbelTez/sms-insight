import 'package:drift/drift.dart';

import '../../../features/parsing/domain/message_source.dart';
import '../../../features/parsing/domain/parser_result.dart';
import '../../../features/parsing/domain/provider_directory.dart';
import '../converters.dart';

/// Every message the app has taken in, kept verbatim.
///
/// The body is stored exactly as it arrived so any derived figure can be
/// checked against its source, and unrecognised messages stay here rather than
/// being discarded: they are the queue of templates the parsers have yet to
/// learn.
@TableIndex(name: 'idx_messages_received_at', columns: {#receivedAt})
@TableIndex(name: 'idx_messages_provider_category', columns: {#provider, #category})
@TableIndex(name: 'idx_messages_processing_status', columns: {#processingStatus})
class Messages extends Table {
  TextColumn get id => text()();

  /// The originating address as the platform reported it. Null for anything
  /// that did not arrive through the receiver.
  TextColumn get sender => text().nullable()();

  TextColumn get body => text()();

  IntColumn get receivedAt => integer().map(const DateTimeMillisConverter())();

  TextColumn get provider => textEnum<ProviderType>()();
  TextColumn get category => textEnum<MessageCategory>()();
  TextColumn get messageType => textEnum<MessageType>()();
  TextColumn get processingStatus => textEnum<ParseStatus>()();

  /// How the message arrived, and how firmly the provider was established.
  /// Stored, not recomputed, so a record can always be audited for why it was
  /// trusted.
  TextColumn get source => textEnum<MessageSource>()();
  TextColumn get providerConfidence => textEnum<ProviderConfidence>()();

  /// When the user deleted the text of this message, if they did.
  ///
  /// The row survives its body. Two reasons, both of which a plain DELETE
  /// would break: a transaction is anchored to the message it was read from,
  /// and deleting the row would take the figure with it — which is exactly
  /// what the user does not want when clearing out their inbox. And the
  /// fingerprint here is what stops the same SMS being imported again from
  /// the platform's staging queue; drop it and the message comes back.
  ///
  /// The body is emptied, so the storage it took is genuinely returned: the
  /// text is almost all of a message row's weight.
  IntColumn get bodyDeletedAt =>
      integer().map(const DateTimeMillisConverter()).nullable()();

  TextColumn get parserVersion => text().nullable()();

  /// Unique: the same message must never be recorded twice.
  TextColumn get fingerprint => text().unique()();

  IntColumn get createdAt => integer().map(const DateTimeMillisConverter())();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// One row per parse attempt, including the ones that failed.
///
/// This is the audit trail: which parser version looked at a message, what it
/// concluded, and what it warned about. Without it, a reprocessing run after a
/// parser fix has no way to explain why a record changed.
@TableIndex(name: 'idx_parse_attempts_message', columns: {#messageId})
class ParseAttempts extends Table {
  TextColumn get id => text()();

  TextColumn get messageId =>
      text().references(Messages, #id, onDelete: KeyAction.cascade)();

  TextColumn get parserName => text()();
  TextColumn get parserVersion => text()();
  TextColumn get status => textEnum<ParseStatus>()();

  TextColumn get warnings =>
      text().map(const StringListConverter()).withDefault(const Constant('[]'))();

  IntColumn get attemptedAt => integer().map(const DateTimeMillisConverter())();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
