import 'package:drift/drift.dart' as drift;

import '../../../core/database/app_database.dart';
import '../../transactions/domain/transaction_model.dart';
import '../domain/spending_pace.dart';

/// The monthly limit, and how the month is going against it.
class BudgetRepository {
  BudgetRepository(this._db);

  final AppDatabase _db;
  static const int _singletonId = 1;

  Future<double?> limit() async {
    final row = await _read();
    final minor = row?.monthlyLimitMinor;
    return minor == null ? null : minor / 100;
  }

  Stream<double?> watchLimit() {
    return (_db.select(_db.preferences)..limit(1)).watchSingleOrNull().map((row) {
      final minor = row?.monthlyLimitMinor;
      return minor == null ? null : minor / 100;
    });
  }

  /// Sets the limit, or clears it when given null.
  ///
  /// Writes only this field: the preferences row also holds the app lock and
  /// the notification watermark, and rewriting the whole row would wipe them.
  Future<void> setLimit(double? amount) async {
    final companion = PreferencesCompanion(
      monthlyLimitMinor: drift.Value(
        amount == null ? null : (amount * 100).round(),
      ),
    );

    final updated = await (_db.update(_db.preferences)
          ..where((row) => row.id.equals(_singletonId)))
        .write(companion);

    if (updated == 0) {
      await _db.into(_db.preferences).insert(
        companion.copyWith(id: const drift.Value(_singletonId)),
      );
    }
  }

  /// How the month containing [now] is going.
  ///
  /// Summed by the database over the month alone. The dashboard reads this
  /// on every rebuild, and a pace that cost a scan of the whole history
  /// would be a worse problem than the one it solves.
  Stream<SpendingPace> watchPace({DateTime? now}) {
    final at = now ?? DateTime.now();
    final start = DateTime(at.year, at.month);
    final end = DateTime(at.year, at.month + 1);

    final occurredAt = drift.coalesce([
      _db.transactions.transactionAt,
      _db.messages.receivedAt,
    ]);
    final total = _db.transactions.amountMinor.sum();

    final query = _db.selectOnly(_db.transactions).join([
      drift.innerJoin(
        _db.messages,
        _db.messages.id.equalsExp(_db.transactions.messageId),
        useColumns: false,
      ),
    ])
      ..addColumns([total])
      ..where(
        // Everything that is not money arriving. A bank debit and a merchant
        // payment are stored as their own directions, and counting only
        // "outgoing" would quietly leave every card payment and every CBE
        // debit out of the figure the limit is measured against. This is the
        // same rule the dashboard's money flow uses, so the two can never
        // disagree about what the month has cost.
        _db.transactions.transactionType.equalsValue(
              TransactionDirection.incoming,
            ).not() &
            occurredAt.isBetweenValues(
              start.toUtc().millisecondsSinceEpoch,
              end.toUtc().millisecondsSinceEpoch - 1,
            ),
      );

    return query.watchSingleOrNull().asyncMap((row) async {
      final minor = row?.read(total) ?? 0;
      return SpendingPace(spent: minor / 100, limit: await limit(), now: at);
    });
  }

  Future<Preference?> _read() =>
      (_db.select(_db.preferences)..limit(1)).getSingleOrNull();
}
