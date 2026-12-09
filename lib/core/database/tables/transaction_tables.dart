import 'package:drift/drift.dart';

import '../../../features/parsing/domain/parser_result.dart';
import '../../../features/transactions/domain/transaction_model.dart';
import '../converters.dart';
import 'category_tables.dart';
import 'message_tables.dart';

/// Financial transactions extracted from messages.
///
/// Money is stored in minor units as integers, never as floating point: a
/// balance that drifts by a hundredth because of binary rounding is not a
/// balance. Every optional column means "the message did not state this", and
/// must never be read as zero.
@TableIndex(name: 'idx_transactions_occurred_at', columns: {#transactionAt})
@TableIndex(name: 'idx_transactions_type', columns: {#transactionType})
@TableIndex(name: 'idx_transactions_provider_reference', columns: {#provider, #reference})
@TableIndex(name: 'idx_transactions_category', columns: {#categoryId})
class Transactions extends Table {
  TextColumn get id => text()();

  TextColumn get messageId =>
      text().references(Messages, #id, onDelete: KeyAction.cascade)();

  TextColumn get provider => textEnum<ProviderType>()();
  TextColumn get transactionType => textEnum<TransactionDirection>()();

  IntColumn get amountMinor => integer()();
  TextColumn get currency => text().withDefault(const Constant('ETB'))();

  IntColumn get feeMinor => integer().nullable()();
  IntColumn get taxMinor => integer().nullable()();
  IntColumn get otherChargesMinor => integer().nullable()();

  /// Only set when the message stated the charges it is made of.
  IntColumn get totalDebitMinor => integer().nullable()();

  TextColumn get counterpartyName => text().nullable()();

  /// Kept masked exactly as the provider sent it; the app never unmasks.
  TextColumn get counterpartyPhone => text().nullable()();

  /// Which of the user's own accounts moved, as the bank masked it. People
  /// hold several accounts at one bank, and a balance belongs to one of them.
  TextColumn get accountRef => text().nullable()();

  /// The balance the provider reported in this message. Not a live balance.
  IntColumn get reportedBalanceMinor => integer().nullable()();

  IntColumn get transactionAt =>
      integer().map(const DateTimeMillisConverter()).nullable()();

  TextColumn get reference => text().nullable()();

  /// What the money was for, as the user decided. Null means nobody has said
  /// yet — which is a real state the UI has to show, not a zero.
  ///
  /// Set to null rather than cascading if the category is deleted: losing a
  /// label is not a reason to lose the transaction.
  TextColumn get categoryId =>
      text().references(Categories, #id, onDelete: KeyAction.setNull).nullable()();

  /// The note the user attached when they made the transfer, where the
  /// provider echoed it back. The best category signal there is: written by
  /// the person who knew what the money was for, as they spent it.
  TextColumn get remark => text().nullable()();

  IntColumn get createdAt => integer().map(const DateTimeMillisConverter())();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
