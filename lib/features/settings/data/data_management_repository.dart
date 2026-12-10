import '../../../core/database/app_database.dart';

/// Destructive data operations the user controls.
class DataManagementRepository {
  DataManagementRepository(this._db);

  final AppDatabase _db;

  /// Deletes everything, including who the user is.
  ///
  /// Foreign keys cascade from messages to transactions, balances, alerts and
  /// parse attempts, so one statement cannot leave figures behind without the
  /// messages that justified them. Package instances and the profile are not
  /// owned by a message, so they are cleared explicitly; leaving the profile
  /// would return the user to a half-configured app rather than a fresh one.
  Future<void> clearAllLocalData() {
    return _db.transaction(() async {
      await _db.delete(_db.messages).go();
      await _db.delete(_db.packageInstances).go();
      await _db.delete(_db.profiles).go();
    });
  }

  /// Row counts, so the UI can say what is about to be deleted instead of
  /// asking the user to confirm an unknown.
  /// Counted by the database rather than by reading every row into memory
  /// and asking how long the list is — which is what this did, on a screen
  /// whose whole purpose is to say how much there is.
  Future<StoredDataSummary> summarise() async {
    final row = await _db.customSelect(
      'SELECT '
      '(SELECT COUNT(*) FROM messages) AS messages, '
      '(SELECT COUNT(*) FROM transactions) AS transactions, '
      '(SELECT COUNT(*) FROM package_balances) AS balances, '
      '(SELECT COUNT(*) FROM alerts) AS alerts',
      readsFrom: {_db.messages, _db.transactions, _db.packageBalances, _db.alerts},
    ).getSingle();

    return StoredDataSummary(
      messageCount: row.read<int>('messages'),
      transactionCount: row.read<int>('transactions'),
      balanceCount: row.read<int>('balances'),
      alertCount: row.read<int>('alerts'),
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
