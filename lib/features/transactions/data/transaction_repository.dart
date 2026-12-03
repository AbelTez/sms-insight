import 'package:drift/drift.dart' as drift;

import '../../../core/database/app_database.dart';
import '../../../core/state/app_providers.dart';
import '../../parsing/domain/parser_result.dart';
import '../domain/transaction_model.dart';
import '../presentation/models/transaction_view.dart';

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

  final AppDatabase _db;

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

    select.orderBy([
      drift.OrderingTerm.desc(_occurredAtExpression),
      // Tiebreak on arrival: providers batch messages with identical stated
      // times, and without this their order is whatever SQLite happens to
      // return.
      drift.OrderingTerm.desc(_db.messages.receivedAt),
    ]);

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

  /// The latest balance for every account the user holds.
  ///
  /// Grouped by account rather than by provider, because people hold several
  /// accounts at one bank and a single figure per bank would flip between
  /// them depending on which message arrived last. A wallet that never names
  /// an account is its own group.
  Stream<List<AccountBalance>> watchAccountBalances() {
    final query = _db.select(_db.transactions).join([
      drift.innerJoin(
        _db.messages,
        _db.messages.id.equalsExp(_db.transactions.messageId),
      ),
    ])
      ..where(_db.transactions.reportedBalanceMinor.isNotNull())
      ..orderBy([
        drift.OrderingTerm.desc(_occurredAtExpression),
        // Two messages can state the same transaction time; the one that
        // arrived later carries the newer balance.
        drift.OrderingTerm.desc(_db.messages.receivedAt),
      ]);

    return query.watch().map((rows) {
      // Rows arrive newest first, so the first sighting of an account is its
      // current balance and later ones are history.
      final latest = <String, AccountBalance>{};

      for (final row in rows) {
        final transaction = row.readTable(_db.transactions);
        final message = row.readTable(_db.messages);
        final key = '${transaction.provider.name}|${transaction.accountRef ?? ''}';
        if (latest.containsKey(key)) continue;

        latest[key] = AccountBalance(
          provider: _providerLabel(transaction.provider),
          accountRef: transaction.accountRef,
          amount: transaction.reportedBalanceMinor! / 100,
          reportedAt: transaction.transactionAt ?? message.receivedAt,
        );
      }

      final balances = latest.values.toList()
        ..sort((a, b) => b.reportedAt.compareTo(a.reportedAt));
      return balances;
    });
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
