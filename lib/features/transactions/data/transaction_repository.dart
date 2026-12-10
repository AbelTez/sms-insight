import 'package:drift/drift.dart' as drift;

import '../../../core/database/app_database.dart';
import '../../../core/state/app_providers.dart';
import '../../parsing/domain/parser_result.dart';
import '../domain/transaction_model.dart';
import '../presentation/models/transaction_view.dart';

/// Money in and out over a window.
class MoneyFlow {
  const MoneyFlow({
    required this.received,
    required this.sent,
    required this.transactionCount,
  });

  final double received;
  final double sent;
  final int transactionCount;
}

/// A page of transactions, plus anything that could not be presented.
///
/// The count is carried rather than dropped: a row the UI cannot classify is
/// still a real transaction, and silently omitting it would make the list
/// disagree with the database.
class TransactionPage {
  const TransactionPage({required this.transactions, this.unclassifiedCount = 0});

  final List<TransactionView> transactions;
  final int unclassifiedCount;
}

/// Reads transactions for the UI.
class TransactionRepository {
  TransactionRepository(this._db);

  /// How many rows the list will render at once.
  static const int maxListRows = 300;

  final AppDatabase _db;

  /// Removes one transaction from the history and the totals.
  ///
  /// The message it was read from stays in the archive. The figure is what
  /// the user asked to be rid of; the SMS is a record of what the provider
  /// actually sent, and deleting that on their behalf would quietly destroy
  /// the evidence for every other figure read from the same message.
  Future<int> delete(String id) {
    return (_db.delete(_db.transactions)..where((row) => row.id.equals(id))).go();
  }

  /// Newest first, with the message body attached so the detail screen can
  /// show the original wording without a second query.
  Stream<TransactionPage> watchTransactions([
    TransactionQuery query = const TransactionQuery(),
  ]) {
    final select = _db.select(_db.transactions).join([
      drift.innerJoin(
        _db.messages,
        _db.messages.id.equalsExp(_db.transactions.messageId),
      ),
    ]);

    final kind = query.kind;
    if (kind != null) {
      select.where(_db.transactions.transactionType.isInValues(_directionsFor(kind)));
    }

    final provider = query.provider;
    if (provider != null) {
      select.where(_db.transactions.provider.equalsValue(provider));
    }

    final term = query.search.trim();
    if (term.isNotEmpty) {
      final pattern = '%${term.toLowerCase()}%';
      select.where(
        _db.transactions.counterpartyName.lower().like(pattern) |
            _db.transactions.reference.lower().like(pattern),
      );
    }

    // Filtered on the same expression the list orders and displays by, so a
    // transaction cannot be shown with a date that falls outside the range
    // that was asked for.
    final from = query.from;
    if (from != null) {
      select.where(
        _occurredAtExpression.isBiggerOrEqualValue(
          from.toUtc().millisecondsSinceEpoch,
        ),
      );
    }
    final to = query.to;
    if (to != null) {
      select.where(
        _occurredAtExpression.isSmallerOrEqualValue(
          to.toUtc().millisecondsSinceEpoch,
        ),
      );
    }

    final minAmount = query.minAmount;
    if (minAmount != null) {
      select.where(
        _db.transactions.amountMinor.isBiggerOrEqualValue((minAmount * 100).round()),
      );
    }
    final maxAmount = query.maxAmount;
    if (maxAmount != null) {
      select.where(
        _db.transactions.amountMinor.isSmallerOrEqualValue((maxAmount * 100).round()),
      );
    }

    select
      ..orderBy([
        drift.OrderingTerm.desc(_occurredAtExpression),
        // Tiebreak on arrival: providers batch messages with identical
        // stated times, and without this their order is whatever SQLite
        // happens to return.
        drift.OrderingTerm.desc(_db.messages.receivedAt),
      ])
      // Bounded so the screen's cost does not grow with a year of history.
      // Filters and search run in the database, so narrowing still reaches
      // everything; only the rendered page is capped.
      ..limit(maxListRows);

    return select.watch().map((rows) {
      final views = <TransactionView>[];
      var unclassified = 0;

      for (final row in rows) {
        final transaction = row.readTable(_db.transactions);
        final message = row.readTable(_db.messages);
        final view = _toView(transaction, message);
        if (view == null) {
          unclassified++;
        } else {
          views.add(view);
        }
      }

      return TransactionPage(transactions: views, unclassifiedCount: unclassified);
    });
  }

  /// Falls back to arrival time, matching what the row shows.
  drift.Expression<int> get _occurredAtExpression => drift.coalesce([
    _db.transactions.transactionAt,
    _db.messages.receivedAt,
  ]);

  /// The most recent balance any message reported, and who reported it.
  ///
  /// This is the latest figure a provider stated, not a live account balance.
  Stream<ReportedBalance?> watchLatestReportedBalance() {
    final query = _db.select(_db.transactions).join([
      drift.innerJoin(
        _db.messages,
        _db.messages.id.equalsExp(_db.transactions.messageId),
      ),
    ])
      ..where(_db.transactions.reportedBalanceMinor.isNotNull())
      ..orderBy([drift.OrderingTerm.desc(_db.messages.receivedAt)])
      ..limit(1);

    return query.watchSingleOrNull().map((row) {
      if (row == null) return null;
      final transaction = row.readTable(_db.transactions);
      final message = row.readTable(_db.messages);
      return ReportedBalance(
        amount: transaction.reportedBalanceMinor! / 100,
        provider: _providerLabel(transaction.provider),
        reportedAt: message.receivedAt,
      );
    });
  }

  /// The most recent transactions, for the dashboard.
  ///
  /// A separate query because the dashboard shows four rows: reusing the
  /// full list meant loading every transaction ever recorded, mapping all of
  /// them, and discarding all but four, on every write to the table.
  Stream<List<TransactionView>> watchRecent({int limit = 5}) {
    final select = _db.select(_db.transactions).join([
      drift.innerJoin(
        _db.messages,
        _db.messages.id.equalsExp(_db.transactions.messageId),
      ),
    ])
      ..orderBy([
        drift.OrderingTerm.desc(_occurredAtExpression),
        drift.OrderingTerm.desc(_db.messages.receivedAt),
      ])
      ..limit(limit);

    return select.watch().map(
      (rows) => rows
          .map(
            (row) => _toView(
              row.readTable(_db.transactions),
              row.readTable(_db.messages),
            ),
          )
          .nonNulls
          .toList(),
    );
  }

  /// Money in and out over a window, totalled by the database.
  ///
  /// Summing in Dart meant reading every transaction into memory to add up
  /// two numbers, and doing it again on every rebuild.
  Stream<MoneyFlow> watchMoneyFlow(DateTime since) {
    final cutoff = since.toUtc().millisecondsSinceEpoch;

    return _db
        .customSelect(
          'SELECT t.transaction_type AS direction, '
          'SUM(t.amount_minor) AS total, COUNT(*) AS count '
          'FROM transactions t '
          'INNER JOIN messages m ON m.id = t.message_id '
          'WHERE COALESCE(t.transaction_at, m.received_at) >= ?1 '
          'GROUP BY t.transaction_type',
          variables: [drift.Variable<int>(cutoff)],
          readsFrom: {_db.transactions, _db.messages},
        )
        .watch()
        .map((rows) {
          var received = 0;
          var sent = 0;
          var count = 0;

          for (final row in rows) {
            final direction = row.read<String>('direction');
            final total = row.read<int?>('total') ?? 0;
            count += row.read<int?>('count') ?? 0;
            if (direction == TransactionDirection.incoming.name) {
              received += total;
            } else {
              sent += total;
            }
          }

          return MoneyFlow(
            received: received / 100,
            sent: sent / 100,
            transactionCount: count,
          );
        });
  }

  /// The latest balance for every account the user holds.
  ///
  /// Grouped by account rather than by provider, because people hold several
  /// accounts at one bank and a single figure per bank would flip between
  /// them depending on which message arrived last. A wallet that never names
  /// an account is its own group.
  Stream<List<AccountBalance>> watchAccountBalances() {
    // Picked by the database rather than by reading every transaction that
    // ever reported a balance and folding them in Dart.
    //
    // Ranked rather than grouped with MAX: providers batch messages stating
    // the same time, and MAX leaves SQLite free to return any row from the
    // tie. The ordering here is explicit, and matches the lists: stated time
    // first, then arrival.
    return _db
        .customSelect(
          'SELECT provider, account_ref, balance, reported_at FROM ('
          'SELECT t.provider AS provider, t.account_ref AS account_ref, '
          't.reported_balance_minor AS balance, '
          'COALESCE(t.transaction_at, m.received_at) AS reported_at, '
          'ROW_NUMBER() OVER ('
          "PARTITION BY t.provider, COALESCE(t.account_ref, '') "
          'ORDER BY COALESCE(t.transaction_at, m.received_at) DESC, '
          'm.received_at DESC) AS rank '
          'FROM transactions t '
          'INNER JOIN messages m ON m.id = t.message_id '
          'WHERE t.reported_balance_minor IS NOT NULL'
          ') WHERE rank = 1 ORDER BY reported_at DESC',
          readsFrom: {_db.transactions, _db.messages},
        )
        .watch()
        .map(
          (rows) => rows.map((row) {
            final provider = ProviderType.values.firstWhere(
              (value) => value.name == row.read<String>('provider'),
              orElse: () => ProviderType.unknown,
            );
            return AccountBalance(
              provider: _providerLabel(provider),
              accountRef: row.read<String?>('account_ref'),
              amount: (row.read<int?>('balance') ?? 0) / 100,
              reportedAt: DateTime.fromMillisecondsSinceEpoch(
                row.read<int>('reported_at'),
                isUtc: true,
              ),
            );
          }).toList(),
        );
  }

  static List<TransactionDirection> _directionsFor(TxKind kind) {
    return switch (kind) {
      TxKind.received => [TransactionDirection.incoming],
      TxKind.sent => [TransactionDirection.outgoing],
      TxKind.debit => [TransactionDirection.debit],
      TxKind.payment => [TransactionDirection.payment],
    };
  }

  /// Returns null when the stored direction has no presentation, which keeps
  /// the caller honest about the row existing.
  static TransactionView? _toView(Transaction transaction, Message message) {
    final kind = switch (transaction.transactionType) {
      TransactionDirection.incoming => TxKind.received,
      TransactionDirection.outgoing => TxKind.sent,
      TransactionDirection.debit => TxKind.debit,
      TransactionDirection.payment => TxKind.payment,
      TransactionDirection.unknown => null,
    };
    if (kind == null) return null;

    return TransactionView(
      id: transaction.id,
      kind: kind,
      amount: transaction.amountMinor / 100,
      provider: _providerLabel(transaction.provider),
      // Falls back to arrival time so a transaction is never undated in the
      // UI; the detail screen distinguishes the two.
      occurredAt: transaction.transactionAt ?? message.receivedAt,
      reference: transaction.reference ?? 'Not stated',
      parseState: message.processingStatus == ParseStatus.parsed
          ? ParseState.parsed
          : ParseState.partial,
      rawSms: message.body,
      categoryId: transaction.categoryId,
      remark: transaction.remark,
      counterparty: transaction.counterpartyName,
      counterpartyPhone: transaction.counterpartyPhone,
      senderAddress: message.sender,
      accountRef: transaction.accountRef,
      fee: transaction.feeMinor == null ? null : transaction.feeMinor! / 100,
      vat: transaction.taxMinor == null ? null : transaction.taxMinor! / 100,
      reportedBalance: transaction.reportedBalanceMinor == null
          ? null
          : transaction.reportedBalanceMinor! / 100,
    );
  }
}

/// The latest balance stated for one account.
class AccountBalance {
  const AccountBalance({
    required this.provider,
    required this.amount,
    required this.reportedAt,
    this.accountRef,
  });

  final String provider;

  /// As the bank masked it ("5138**011"), or null for a wallet that holds
  /// one balance and never names an account.
  final String? accountRef;

  final double amount;
  final DateTime reportedAt;

  /// Distinguishes two accounts at the same bank.
  String get label => accountRef == null ? provider : '$provider · $accountRef';
}

/// The latest balance a provider stated in a message.
class ReportedBalance {
  const ReportedBalance({
    required this.amount,
    required this.provider,
    required this.reportedAt,
  });

  final double amount;
  final String provider;
  final DateTime reportedAt;
}

String _providerLabel(ProviderType provider) {
  return switch (provider) {
    ProviderType.cbe => 'CBE',
    ProviderType.cbeBirr => 'CBE Birr',
    ProviderType.telebirr => 'Telebirr',
    ProviderType.ethioTelecom => 'Ethio Telecom',
    ProviderType.boa => 'Bank of Abyssinia',
    ProviderType.dashen => 'Dashen Bank',
    ProviderType.enat => 'Enat Bank',
    ProviderType.unknown => 'Unknown provider',
  };
}
