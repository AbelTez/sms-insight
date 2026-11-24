import '../../../core/database/app_database.dart';

/// Destructive data operations the user controls.
class DataManagementRepository {
  DataManagementRepository(this._db);

  final AppDatabase _db;

  /// Deletes everything.
  ///
  /// Only the message table is cleared: foreign keys cascade to transactions,
  /// balances, alerts and parse attempts, so one statement cannot leave
  /// figures behind without the messages that justified them. Package
  /// instances are not owned by a message, so they are cleared explicitly.
  Future<void> clearAllLocalData() {
    return _db.transaction(() async {
      await _db.delete(_db.messages).go();
      await _db.delete(_db.packageInstances).go();
    });
  }

  /// Row counts, so the UI can say what is about to be deleted instead of
  /// asking the user to confirm an unknown.
  Future<StoredDataSummary> summarise() async {
    final messages = await _db.select(_db.messages).get();
    final transactions = await _db.select(_db.transactions).get();
    final balances = await _db.select(_db.packageBalances).get();
    final alerts = await _db.select(_db.alerts).get();

    return StoredDataSummary(
      messageCount: messages.length,
      transactionCount: transactions.length,
      balanceCount: balances.length,
      alertCount: alerts.length,
    );
  }
}

class StoredDataSummary {
  const StoredDataSummary({
    required this.messageCount,
    required this.transactionCount,
    required this.balanceCount,
    required this.alertCount,
  });

  final int messageCount;
  final int transactionCount;
  final int balanceCount;
  final int alertCount;

  bool get isEmpty =>
      messageCount == 0 && transactionCount == 0 && balanceCount == 0 && alertCount == 0;
}
