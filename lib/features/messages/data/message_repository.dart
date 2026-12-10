import 'package:drift/drift.dart' as drift;

import '../../../core/database/app_database.dart';
import '../../parsing/domain/parser_result.dart';
import '../presentation/models/message_view.dart';

/// Reads the original message archive.
class MessageRepository {
  MessageRepository(this._db);

  final AppDatabase _db;

  /// Newest first. Unrecognised messages are included by default: they are
  /// kept deliberately, and hiding them would hide the templates the parsers
  /// still need.
  /// How many messages the archive renders at once.
  ///
  /// Every row carries a full message body, so this is the heaviest read in
  /// the app; left unbounded it grows with every SMS the phone receives.
  static const int maxRows = 200;

  Stream<List<MessageView>> watchMessages({bool? recognizedOnly}) {
    final query = _db.select(_db.messages)
      // Deleted messages are gone from the archive. The row remains, holding
      // the fingerprint that stops the SMS being imported again and the
      // anchor its transaction hangs on, but there is nothing left to read.
      ..where((row) => row.bodyDeletedAt.isNull())
      ..orderBy([(row) => drift.OrderingTerm.desc(row.receivedAt)])
      ..limit(maxRows);

    if (recognizedOnly == true) {
      query.where(
        (row) => row.processingStatus.isInValues([ParseStatus.parsed, ParseStatus.partial]),
      );
    } else if (recognizedOnly == false) {
      query.where(
        (row) => row.processingStatus.isInValues([ParseStatus.unrecognized, ParseStatus.failed]),
      );
    }

    return query.watch().map((rows) => rows.map(_toView).toList());
  }

  /// Deletes the text of these messages, keeping what they are evidence for.
  ///
  /// A plain DELETE would cascade to the transactions read from them, which
  /// is the opposite of what someone clearing out their inbox wants, and it
  /// would drop the fingerprint that stops the same SMS arriving again.
  /// Emptying the body returns the storage — the text is almost all of a
  /// row's weight — and leaves the figures standing.
  Future<int> forget(Iterable<String> ids, {DateTime? now}) {
    final targets = ids.toList();
    if (targets.isEmpty) return Future.value(0);

    return (_db.update(_db.messages)
          ..where((row) => row.id.isIn(targets) & row.bodyDeletedAt.isNull()))
        .write(
          MessagesCompanion(
            body: const drift.Value(''),
            bodyDeletedAt: drift.Value(now ?? DateTime.now()),
          ),
        );
  }

  /// What the archive is holding, for a settings screen that would otherwise
  /// ask the user to confirm deleting an unknown quantity.
  Future<ArchiveSize> measure() async {
    final row = await _db.customSelect(
      'SELECT COUNT(*) AS kept, COALESCE(SUM(LENGTH(body)), 0) AS bytes '
      'FROM messages WHERE body_deleted_at IS NULL',
      readsFrom: {_db.messages},
    ).getSingle();

    return ArchiveSize(
      messageCount: row.read<int>('kept'),
      bodyBytes: row.read<int>('bytes'),
    );
  }

  static MessageView _toView(Message message) {
    return MessageView(
      id: message.id,
      // Only a received message has an address; anything else is shown as
      // unknown rather than attributed to someone.
      sender: message.sender ?? 'Unknown sender',
      provider: switch (message.provider) {
        ProviderType.cbe => 'CBE',
        ProviderType.cbeBirr => 'CBE Birr',
        ProviderType.telebirr => 'Telebirr',
        ProviderType.ethioTelecom => 'Ethio Telecom',
        ProviderType.boa => 'Bank of Abyssinia',
        ProviderType.dashen => 'Dashen Bank',
        ProviderType.enat => 'Enat Bank',
        ProviderType.unknown => 'Unknown',
      },
      state: switch (message.processingStatus) {
        ParseStatus.parsed => MessageParseState.parsed,
        ParseStatus.partial => MessageParseState.partial,
        // A failed parse is as unusable as an unrecognised one, and is
        // presented the same way rather than implying partial success.
        ParseStatus.unrecognized || ParseStatus.failed => MessageParseState.unrecognized,
      },
      category: switch (message.category) {
        MessageCategory.financial => 'Transaction',
        MessageCategory.telecom => 'Package',
        MessageCategory.security => 'Security',
        MessageCategory.promotional => 'Promotion',
        MessageCategory.general || MessageCategory.unknown => 'Other',
      },
      receivedAt: message.receivedAt,
      body: message.body,
    );
  }
}

/// How much the stored messages weigh.
class ArchiveSize {
  const ArchiveSize({required this.messageCount, required this.bodyBytes});

  final int messageCount;

  /// The text itself. The rest of a row is a few short fields and is not
  /// worth presenting as though the user could do something about it.
  final int bodyBytes;
}
