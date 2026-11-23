import 'package:material_ui/material_ui.dart';

import '../../../core/formatting/formatters.dart';
import '../../../shared/theme/app_icons.dart';
import '../../../shared/theme/app_tokens.dart';
import '../../../shared/theme/app_typography.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/filter_chip_row.dart';
import '../../../shared/widgets/screen_header.dart';
import 'models/transaction_view.dart';
import 'widgets/transaction_row.dart';

/// Transactions list with search and a type filter.
///
/// The doc also specifies provider, date-range and amount-range filters; those
/// arrive with the query layer, since filtering sample data in memory would
/// not exercise them meaningfully.
class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({
    super.key,
    required this.transactions,
    required this.onOpen,
  });

  final List<TransactionView> transactions;
  final ValueChanged<TransactionView> onOpen;

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final TextEditingController _search = TextEditingController();

  /// Null means "All".
  TxKind? _kind;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<TransactionView> get _filtered {
    final query = _search.text.trim().toLowerCase();
    return widget.transactions.where((tx) {
      if (_kind != null && tx.kind != _kind) return false;
      if (query.isEmpty) return true;
      final haystack = '${tx.counterpartyLabel} ${tx.reference}'.toLowerCase();
      return haystack.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final list = _filtered;
    final providers = widget.transactions.map((tx) => tx.provider).toSet().toList()..sort();

    return ListView(
      padding: const EdgeInsets.only(bottom: Gap.xl),
      children: [
        ScreenHeader(
          title: 'Transactions',
          subtitle: providers.isEmpty ? null : providers.join(' · '),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.screen),
          child: _SearchField(
            controller: _search,
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(height: Gap.md),
        FilterChipRow<TxKind?>(
          options: const [null, ...TxKind.values],
          selected: _kind,
          onSelected: (value) => setState(() => _kind = value),
          labelOf: (value) => value?.label ?? 'All',
        ),
        if (list.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(
              left: Gap.screen,
              right: Gap.screen,
              top: Gap.screen,
              bottom: Gap.sm,
            ),
            child: Text(
              formatMonthLabel(list.first.occurredAt).toUpperCase(),
              style: AppText.xs.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else
          const SizedBox(height: Gap.screen),
        AppCard.flush(
          margin: const EdgeInsets.symmetric(horizontal: Gap.screen),
          child: list.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(Gap.xl),
                  child: Center(
                    child: Text(
                      'No matching transactions',
                      style: AppText.sm.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ),
                )
              : DividedColumn(
                  children: [
                    for (final tx in list)
                      TransactionRow(transaction: tx, onTap: () => widget.onOpen(tx)),
                  ],
                ),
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
