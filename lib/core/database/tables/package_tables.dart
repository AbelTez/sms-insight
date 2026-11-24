import 'package:drift/drift.dart';

import '../../../features/packages/domain/package_model.dart';
import '../../../features/parsing/domain/parser_result.dart';
import '../converters.dart';
import 'message_tables.dart';

/// A bundle the user holds, as far as messages have revealed it.
///
/// Instances are deliberately separate from balances: one balance message can
/// describe several bundles with different expiries, and two bundles can share
/// a name while being entirely different purchases.
@TableIndex(name: 'idx_package_instances_expiry', columns: {#expiresAt})
class PackageInstances extends Table {
  TextColumn get id => text()();

  TextColumn get provider => textEnum<ProviderType>()();

  /// Only set when a message identified the package reliably.
  TextColumn get packageName => text().nullable()();

  IntColumn get activatedAt =>
      integer().map(const DateTimeMillisConverter()).nullable()();
  IntColumn get expiresAt =>
      integer().map(const DateTimeMillisConverter()).nullable()();

  TextColumn get status => textEnum<PackageStatus>()();

  /// The bundle size as first reported, in thousandths of [unit], or null when
  /// no message ever stated it. The progress rings need this as a denominator
  /// and must degrade without it rather than assume a total.
  IntColumn get initialAmountThousandths => integer().nullable()();
  TextColumn get unit => text().nullable()();

  IntColumn get createdAt => integer().map(const DateTimeMillisConverter())();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// One reading of one resource, from one message.
///
/// Quantities are stored as integer thousandths of the unit the provider used,
/// rather than as a double or converted between MB and GB. Providers are not
/// consistent about whether a gigabyte is 1000 or 1024 megabytes, so
/// converting would silently invent precision; keeping the figure and its unit
/// exactly as reported cannot.
@TableIndex(name: 'idx_package_balances_type_observed', columns: {#resourceType, #observedAt})
@TableIndex(name: 'idx_package_balances_expiry', columns: {#expiresAt})
class PackageBalances extends Table {
  TextColumn get id => text()();

  /// Null when the reading could not be tied to a known bundle with
  /// confidence.
  TextColumn get packageInstanceId =>
      text().references(PackageInstances, #id, onDelete: KeyAction.setNull).nullable()();

  TextColumn get messageId =>
      text().references(Messages, #id, onDelete: KeyAction.cascade)();

  TextColumn get resourceType => textEnum<ResourceType>()();

  /// Remaining quantity in thousandths of [unit]; 3.4 GB is stored as 3400.
  IntColumn get remainingThousandths => integer()();
  TextColumn get unit => text()();

  IntColumn get observedAt => integer().map(const DateTimeMillisConverter())();
  IntColumn get expiresAt =>
      integer().map(const DateTimeMillisConverter()).nullable()();

  IntColumn get createdAt => integer().map(const DateTimeMillisConverter())();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
