import 'package:drift/drift.dart';

import '../../../features/parsing/domain/parser_result.dart';
import '../converters.dart';

/// Sender addresses the user has told the app to trust.
///
/// The built-in list cannot be complete: providers use different short codes
/// per market and per service, and people bank with institutions this app has
/// never heard of. Rather than guessing from message wording — which would
/// let anyone fabricate a bank record — the user names the address and says
/// who sends from it.
///
/// Addresses are stored normalised, so "+251 994", "251994" and "994" are one
/// row rather than three.
@TableIndex(name: 'idx_trusted_senders_provider', columns: {#provider})
class TrustedSenders extends Table {
  /// The normalised address. Primary key, so adding a known sender twice is
  /// simply an update.
  TextColumn get address => text()();

  TextColumn get provider => textEnum<ProviderType>()();

  /// What the user called it, for the list in settings.
  TextColumn get label => text().nullable()();

  IntColumn get createdAt => integer().map(const DateTimeMillisConverter())();

  @override
  Set<Column<Object>> get primaryKey => {address};
}
