import 'package:drift/drift.dart' as drift;

import '../../../core/database/app_database.dart';
import '../../parsing/domain/parser_result.dart';
import '../../parsing/domain/provider_directory.dart';

/// A sender address the user has vouched for.
class TrustedSenderEntry {
  const TrustedSenderEntry({
    required this.address,
    required this.provider,
    this.label,
  });

  final String address;
  final ProviderType provider;
  final String? label;
}

/// An address that has actually sent messages but is not trusted.
///
/// Offered to the user because it is concrete evidence rather than a guess:
/// these addresses really did write to this phone.
class UnknownSenderEntry {
  const UnknownSenderEntry({
    required this.address,
    required this.messageCount,
    this.suggestedProvider,
  });

  final String address;
  final int messageCount;

  /// What the message wording looked like, when it looked like anything.
  ///
  /// Only ever a suggestion for the user to confirm. Wording is not evidence
  /// of who sent a message, which is the whole reason this list exists.
  final ProviderType? suggestedProvider;
}

/// Reads and writes the user's sender allowlist.
class TrustedSenderRepository {
  TrustedSenderRepository(this._db);

  final AppDatabase _db;

  Stream<List<TrustedSenderEntry>> watchTrusted() {
    final query = _db.select(_db.trustedSenders)
      ..orderBy([(row) => drift.OrderingTerm.asc(row.address)]);
    return query.watch().map(
      (rows) => rows
          .map(
            (row) => TrustedSenderEntry(
              address: row.address,
              provider: row.provider,
              label: row.label,
            ),
          )
          .toList(),
    );
  }

  /// The map the parser needs: normalised address to provider.
  Future<Map<String, ProviderType>> lookup() async {
    final rows = await _db.select(_db.trustedSenders).get();
    return {for (final row in rows) row.address: row.provider};
  }

  /// Stores an address, normalising it first so the same sender written three
  /// ways cannot become three rows.
  Future<void> trust({
    required String address,
    required ProviderType provider,
    String? label,
  }) {
    final normalized = ProviderDirectory.normalizeSender(address);
    if (normalized.isEmpty) return Future.value();

    return _db.into(_db.trustedSenders).insertOnConflictUpdate(
      TrustedSendersCompanion.insert(
        address: normalized,
        provider: provider,
        label: drift.Value(label?.trim().isEmpty ?? true ? null : label!.trim()),
        createdAt: DateTime.now().toUtc(),
      ),
    );
  }

  Future<void> revoke(String address) {
    return (_db.delete(_db.trustedSenders)
          ..where((row) => row.address.equals(address)))
        .go();
  }

  /// Senders whose messages are not counted, most prolific first.
  ///
  /// The test is the recorded confidence, not whether a provider was named: a
  /// message whose provider was merely guessed from its wording is just as
  /// untrusted as one with no provider at all, and its sender is just as much
  /// worth offering to the user. Built from stored messages rather than a
  /// wish list, so the user is shown the addresses actually writing to this
  /// phone.
  Stream<List<UnknownSenderEntry>> watchUnknownSenders() {
    final count = _db.messages.id.count();
    final query = _db.selectOnly(_db.messages)
      ..addColumns([_db.messages.sender, _db.messages.provider, count])
      ..where(
        _db.messages.sender.isNotNull() &
            _db.messages.providerConfidence.equalsValue(
              ProviderConfidence.verifiedSender,
            ).not(),
      )
      ..groupBy([_db.messages.sender, _db.messages.provider])
      ..orderBy([drift.OrderingTerm.desc(count)]);

    return query.watch().map((rows) {
      // Grouped by sender and provider so a suggestion can be carried, then
      // merged per sender, keeping whichever guess appeared most often.
      final totals = <String, int>{};
      final suggestions = <String, ({ProviderType provider, int count})>{};

      for (final row in rows) {
        final sender = row.read(_db.messages.sender);
        if (sender == null || sender.isEmpty) continue;
        final rowCount = row.read(count) ?? 0;
        totals[sender] = (totals[sender] ?? 0) + rowCount;

        final provider = row.readWithConverter(_db.messages.provider);
        if (provider == null || provider == ProviderType.unknown) continue;
        final best = suggestions[sender];
        if (best == null || rowCount > best.count) {
          suggestions[sender] = (provider: provider, count: rowCount);
        }
      }

      final entries = totals.entries
          .map(
            (entry) => UnknownSenderEntry(
              address: entry.key,
              messageCount: entry.value,
              suggestedProvider: suggestions[entry.key]?.provider,
            ),
          )
          .toList();
      entries.sort((a, b) => b.messageCount.compareTo(a.messageCount));
      return entries;
    });
  }
}
