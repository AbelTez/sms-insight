import 'package:drift/drift.dart' as drift;

import '../../../core/database/app_database.dart';
import '../../parsing/domain/parser_result.dart';
import '../../transactions/domain/transaction_model.dart';
import '../domain/monthly_insights.dart';

/// Summarises a month of recorded transactions.
class InsightsRepository {
  InsightsRepository(this._db);

  final AppDatabase _db;

  /// Recomputed whenever the underlying data changes, so the screen does not
  /// drift out of date while it is open.
  Stream<MonthlyInsights> watchMonth(DateTime month) {
    final start = DateTime(month.year, month.month);
    final end = DateTime(month.year, month.month + 1);
    final previousStart = DateTime(month.year, month.month - 1);

    final occurredAt = drift.coalesce([
      _db.transactions.transactionAt,
      _db.messages.receivedAt,
    ]);

    // Only the month being shown and the one before it, which is all the
    // comparison needs. Reading the whole history to summarise thirty days
    // is what made this screen slow to open.
    final query = _db.select(_db.transactions).join([
      drift.innerJoin(
        _db.messages,
        _db.messages.id.equalsExp(_db.transactions.messageId),
      ),
      // Outer, because most transactions have no category until somebody
      // files them, and those are the ones worth counting.
      drift.leftOuterJoin(
        _db.categories,
        _db.categories.id.equalsExp(_db.transactions.categoryId),
      ),
    ])..where(
      occurredAt.isBetweenValues(
        previousStart.toUtc().millisecondsSinceEpoch,
        end.toUtc().millisecondsSinceEpoch - 1,
      ),
    );

    return query.watch().map((rows) {
      final inMonth = <_Movement>[];
      var previousSent = 0.0;
      var previousReceived = 0.0;
      var sawPrevious = false;

      // Spending per category, this month and last, accumulated in one pass
      // over rows that were read for the totals anyway.
      final byCategory = <String?, _CategoryTally>{};
      final previousByCategory = <String?, double>{};

      for (final row in rows) {
        final transaction = row.readTable(_db.transactions);
        final message = row.readTable(_db.messages);
        final category = row.readTableOrNull(_db.categories);
        // The same fallback the lists use, so a transaction appears in the
        // month the user sees it dated.
        final at = (transaction.transactionAt ?? message.receivedAt).toLocal();

        final movement = _Movement(
          at: at,
          amount: transaction.amountMinor / 100,
          isIncoming:
              transaction.transactionType == TransactionDirection.incoming,
          counterparty: transaction.counterpartyName,
          provider: transaction.provider,
        );

        if (!at.isBefore(start) && at.isBefore(end)) {
          inMonth.add(movement);
          if (!movement.isIncoming) {
            final key = category?.id;
            final tally = byCategory[key];
            byCategory[key] = _CategoryTally(
              name: category?.name ?? 'Uncategorised',
              colorValue: category?.colorValue ?? _uncategorisedColor,
              iconKey: category?.iconKey ?? 'other',
              spent: (tally?.spent ?? 0) + movement.amount,
              count: (tally?.count ?? 0) + 1,
            );
          }
        } else if (!at.isBefore(previousStart) && at.isBefore(start)) {
          sawPrevious = true;
          if (movement.isIncoming) {
            previousReceived += movement.amount;
          } else {
            previousSent += movement.amount;
            previousByCategory.update(
              category?.id,
              (total) => total + movement.amount,
              ifAbsent: () => movement.amount,
            );
          }
        }
      }

      return _summarise(
        month: start,
        movements: inMonth,
        previousSent: sawPrevious ? previousSent : null,
        previousReceived: sawPrevious ? previousReceived : null,
        categories: _rankCategories(
          byCategory,
          previousByCategory,
          // Null when there is no earlier month to read, which the UI has to
          // tell apart from a category that simply spent nothing then.
          hasPrevious: sawPrevious,
        ),
      );
    });
  }

  /// Grey, and not from the palette: uncategorised is the absence of a
  /// category rather than one more colour competing with the real ones.
  static const int _uncategorisedColor = 0xFF8C9A9B;

  static List<CategorySpend> _rankCategories(
    Map<String?, _CategoryTally> current,
    Map<String?, double> previous, {
    required bool hasPrevious,
  }) {
    final ranked = [
      for (final entry in current.entries)
        CategorySpend(
          categoryId: entry.key,
          name: entry.value.name,
          colorValue: entry.value.colorValue,
          iconKey: entry.value.iconKey,
          spent: entry.value.spent,
          count: entry.value.count,
          previousSpent: hasPrevious ? (previous[entry.key] ?? 0) : null,
        ),
    ]..sort((a, b) => b.spent.compareTo(a.spent));

    return ranked;
  }

  static MonthlyInsights _summarise({
    required DateTime month,
    required List<_Movement> movements,
    required double? previousSent,
    required double? previousReceived,
    List<CategorySpend> categories = const [],
  }) {
    var received = 0.0;
    var sent = 0.0;
    final byCounterparty = <String, CounterpartyTotal>{};
    final byProvider = <ProviderType, ProviderTotal>{};
    _Movement? largest;

    for (final movement in movements) {
      if (movement.isIncoming) {
        received += movement.amount;
      } else {
        sent += movement.amount;
      }

      if (largest == null || movement.amount > largest.amount) {
        largest = movement;
      }

      // Unnamed counterparties are left out rather than lumped together:
      // "Unknown" topping the list would say nothing useful.
      final name = movement.counterparty;
      if (name != null && name.isNotEmpty) {
        final existing = byCounterparty[name];
        byCounterparty[name] = CounterpartyTotal(
          name: name,
          sent: (existing?.sent ?? 0) + (movement.isIncoming ? 0 : movement.amount),
          received:
              (existing?.received ?? 0) + (movement.isIncoming ? movement.amount : 0),
          count: (existing?.count ?? 0) + 1,
        );
      }

      final provider = byProvider[movement.provider];
      byProvider[movement.provider] = ProviderTotal(
        provider: _providerLabel(movement.provider),
        sent: (provider?.sent ?? 0) + (movement.isIncoming ? 0 : movement.amount),
        received:
            (provider?.received ?? 0) + (movement.isIncoming ? movement.amount : 0),
        count: (provider?.count ?? 0) + 1,
      );
    }

    final counterparties = byCounterparty.values.toList()
      ..sort((a, b) => b.total.compareTo(a.total));
    final providers = byProvider.values.toList()
      ..sort((a, b) => (b.sent + b.received).compareTo(a.sent + a.received));

    return MonthlyInsights(
      month: month,
      received: received,
      sent: sent,
      categories: categories,
      transactionCount: movements.length,
      counterparties: counterparties,
      providers: providers,
      largest: largest == null
          ? null
          : CounterpartyTotal(
              name: largest.counterparty ?? 'Unknown counterparty',
              sent: largest.isIncoming ? 0 : largest.amount,
              received: largest.isIncoming ? largest.amount : 0,
              count: 1,
            ),
      previousSent: previousSent,
      previousReceived: previousReceived,
    );
  }

  static String _providerLabel(ProviderType provider) {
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
}

class _Movement {
  const _Movement({
    required this.at,
    required this.amount,
    required this.isIncoming,
    required this.counterparty,
    required this.provider,
  });

  final DateTime at;
  final double amount;
  final bool isIncoming;
  final String? counterparty;
  final ProviderType provider;
}

/// Running totals for one category while the month is being read.
class _CategoryTally {
  const _CategoryTally({
    required this.name,
    required this.colorValue,
    required this.iconKey,
    required this.spent,
    required this.count,
  });

  final String name;
  final int colorValue;
  final String iconKey;
  final double spent;
  final int count;
}
