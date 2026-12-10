import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatting/formatters.dart';
import '../../../core/state/app_providers.dart';
import '../../../shared/theme/app_icons.dart';
import '../../../shared/theme/app_tokens.dart';
import '../../../shared/theme/app_typography.dart';
import '../../../core/database/app_database.dart';
import '../../categories/presentation/transaction_actions_sheet.dart';
import '../../../shared/widgets/card_list_sliver.dart';
import '../../../shared/widgets/async_view.dart';
import '../../../shared/widgets/filter_chip_row.dart';
import '../../../shared/widgets/screen_header.dart';
import '../../../shared/widgets/soft_banner.dart';
import '../data/transaction_repository.dart';
import 'widgets/transaction_filter_sheet.dart';
import 'models/transaction_view.dart';
import 'widgets/transaction_row.dart';

/// Transactions list with search and a type filter.
///
/// Filtering and search run as SQL rather than over a loaded list, so the
/// screen stays responsive as history grows. The doc also specifies provider,
/// date-range and amount-range filters; those are not built yet.
class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key, required this.onOpen});

  final ValueChanged<TransactionView> onOpen;

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  final TextEditingController _search = TextEditingController();

  TransactionQuery _query = const TransactionQuery();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _openFilters() async {
    final updated = await showModalBottomSheet<TransactionQuery>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => TransactionFilterSheet(query: _query),
    );
    if (updated == null) return;
    setState(() => _query = updated.copyWith(search: _search.text));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final query = _query.copyWith(search: _search.text);
    final page = ref.watch(transactionsProvider(query));

    // A sliver list rather than a column of rows: a long history would
    // otherwise build and lay out every row before the first frame.
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: ScreenHeader(
            title: 'Transactions',
            subtitle: _providerSubtitle(page.value?.transactions),
            trailing: IconButton(
              onPressed: _openFilters,
              tooltip: 'Filters',
              icon: Badge(
                isLabelVisible: query.activeCount > 0,
                label: Text('${query.activeCount}'),
                child: const Icon(AppIcons.filter),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gap.screen),
            child: _SearchField(
              controller: _search,
              onChanged: (_) => setState(() {}),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: Gap.md)),
        SliverToBoxAdapter(
          child: FilterChipRow<TxKind?>(
            options: const [null, ...TxKind.values],
            selected: query.kind,
            onSelected: (value) => setState(
              () => _query = value == null
                  ? _query.copyWith(clearKind: true)
                  : _query.copyWith(kind: value),
            ),
            labelOf: (value) => value?.label ?? 'All',
          ),
        ),
        if (query.activeCount > 0)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(
                left: Gap.screen,
                right: Gap.screen,
                top: Gap.md,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _describeFilters(query),
                      style: AppText.xs.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        setState(() => _query = const TransactionQuery()),
                    child: Text(
                      'Clear',
                      style: AppText.xs.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        SliverAsyncView(
          value: page,
          builder: (data) => _Results(
            page: data,
            hasQuery: !query.isUnfiltered,
            onOpen: widget.onOpen,
            // Looked up once for the whole list rather than per row.
            categories: {
              for (final category
                  in ref.watch(categoriesProvider).value ?? const <Category>[])
                category.id: category,
            },
            onLongPress: (tx) => showTransactionActions(context, ref, tx),
            theme: theme,
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: Gap.xl)),
      ],
    );
  }

  /// Spells out what is narrowing the list, so an empty result is never a
  /// mystery.
  String _describeFilters(TransactionQuery query) {
    final parts = <String>[];
    if (query.provider != null) parts.add(providerLabel(query.provider!));
    if (query.from != null || query.to != null) {
      final from = query.from;
      final to = query.to;
      parts.add(
        from != null && to != null
            ? '${formatSmsDate(from)} to ${formatSmsDate(to)}'
            : from != null
            ? 'from ${formatSmsDate(from)}'
            : 'until ${formatSmsDate(to!)}',
      );
    }
    if (query.minAmount != null || query.maxAmount != null) {
      final min = query.minAmount;
      final max = query.maxAmount;
      parts.add(
        min != null && max != null
            ? '${formatEtb(min)}–${formatEtb(max)} ETB'
            : min != null
            ? 'over ${formatEtb(min)} ETB'
            : 'under ${formatEtb(max!)} ETB',
      );
    }
    return parts.join(' · ');
  }

  /// Named from what is actually stored rather than hardcoded, so it cannot
  /// claim a provider the user has no messages from.
  String? _providerSubtitle(List<TransactionView>? transactions) {
    if (transactions == null || transactions.isEmpty) return null;
    final providers = transactions.map((tx) => tx.provider).toSet().toList()..sort();
    return providers.join(' · ');
  }
}

class _Results extends StatelessWidget {
  const _Results({
    required this.page,
    required this.hasQuery,
    required this.onOpen,
    required this.categories,
    required this.onLongPress,
    required this.theme,
  });

  final TransactionPage page;
  final bool hasQuery;
  final ValueChanged<TransactionView> onOpen;
  final Map<String, Category> categories;
  final ValueChanged<TransactionView> onLongPress;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final list = page.transactions;

    if (list.isEmpty) {
      return SliverToBoxAdapter(
        child: EmptyState(
          icon: AppIcons.money,
          title: hasQuery ? 'No matching transactions' : 'No transactions yet',
          message: hasQuery
              ? 'Try a different type or search term.'
              : 'Transactions appear here once the app receives messages from '
                    'a verified provider address.',
        ),
      );
    }

    // Grouped so the banner and the month label scroll with the list while
    // staying separate slivers.
    return SliverMainAxisGroup(
      slivers: [
        // Rows the UI cannot classify are reported rather than hidden, so the
        // list can never quietly disagree with what is stored.
        if (page.unclassifiedCount > 0)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: Gap.lg),
              child: SoftBanner(
                icon: AppIcons.warning,
                iconColor: theme.tokens.warning,
                background: theme.tokens.warningSoft,
                title: '${page.unclassifiedCount} transaction'
                    '${page.unclassifiedCount == 1 ? '' : 's'} could not be '
                    'classified',
                subtitle: 'They are stored, but not shown in this list.',
              ),
            ),
          ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(
              left: Gap.screen,
              right: Gap.screen,
              top: Gap.screen,
              bottom: Gap.sm,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                formatMonthLabel(list.first.occurredAt).toUpperCase(),
                style: AppText.xs.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
        CardListSliver(
          itemCount: list.length,
          itemBuilder: (context, index) {
            final tx = list[index];
            return TransactionRow(
              transaction: tx,
              category: categories[tx.categoryId],
              showCategory: true,
              onTap: () => onOpen(tx),
              onLongPress: () => onLongPress(tx),
            );
          },
        ),
      ],
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: AppText.sm.copyWith(color: theme.colorScheme.onSurface),
      decoration: InputDecoration(
        hintText: 'Search name or reference',
        hintStyle: AppText.sm.copyWith(color: theme.colorScheme.onSurfaceVariant),
        prefixIcon: Icon(AppIcons.search, size: 18, color: theme.colorScheme.onSurfaceVariant),
        filled: true,
        fillColor: theme.colorScheme.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: Gap.lg, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: AppRadius.card,
          borderSide: BorderSide(color: theme.tokens.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.card,
          borderSide: BorderSide(color: theme.tokens.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.card,
          borderSide: BorderSide(color: theme.colorScheme.primary),
        ),
      ),
    );
  }
}
