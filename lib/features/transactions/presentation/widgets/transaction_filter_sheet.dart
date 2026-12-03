import 'package:material_ui/material_ui.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/state/app_providers.dart';
import '../../../../shared/theme/app_tokens.dart';
import '../../../../shared/theme/app_typography.dart';
import '../../../../shared/widgets/app_buttons.dart';
import '../../../parsing/domain/parser_result.dart';

/// Human name for a provider, shared by the filter UI.
String providerLabel(ProviderType provider) {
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

/// Narrows the transactions list by provider, date and amount.
///
/// Edited on a copy and returned on apply, so abandoning the sheet leaves
/// the list exactly as it was rather than having quietly changed underneath.
class TransactionFilterSheet extends StatefulWidget {
  const TransactionFilterSheet({super.key, required this.query});

  final TransactionQuery query;

  @override
  State<TransactionFilterSheet> createState() => _TransactionFilterSheetState();
}

class _TransactionFilterSheetState extends State<TransactionFilterSheet> {
  late TransactionQuery _draft = widget.query;
  late final TextEditingController _min = TextEditingController(
    text: _draft.minAmount == null ? '' : formatEtb(_draft.minAmount!),
  );
  late final TextEditingController _max = TextEditingController(
    text: _draft.maxAmount == null ? '' : formatEtb(_draft.maxAmount!),
  );

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  Future<void> _pickDates() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
      initialDateRange: _draft.from != null && _draft.to != null
          ? DateTimeRange(start: _draft.from!, end: _draft.to!)
          : null,
    );
    if (picked == null) return;

    setState(() {
      _draft = _draft.copyWith(
        from: DateTime(picked.start.year, picked.start.month, picked.start.day),
        // The end of the chosen day, so a range ending today includes today.
        to: DateTime(picked.end.year, picked.end.month, picked.end.day, 23, 59, 59),
      );
    });
  }

  TransactionQuery get _applied {
    final min = double.tryParse(_min.text.replaceAll(',', '').trim());
    final max = double.tryParse(_max.text.replaceAll(',', '').trim());

    return _draft.copyWith(
      clearAmounts: true,
    ).copyWith(minAmount: min, maxAmount: max);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(
        left: Gap.screen,
        right: Gap.screen,
        bottom: MediaQuery.of(context).viewInsets.bottom + Gap.screen,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Filters', style: AppText.display(20, color: theme.colorScheme.onSurface)),
            const SizedBox(height: Gap.lg),

            Text('Provider', style: AppText.sm.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: Gap.sm),
            Wrap(
              spacing: Gap.sm,
              runSpacing: Gap.sm,
              children: [
                for (final provider in const [
                  ProviderType.telebirr,
                  ProviderType.cbe,
                  ProviderType.cbeBirr,
                  ProviderType.boa,
                  ProviderType.dashen,
                  ProviderType.enat,
                  ProviderType.ethioTelecom,
                ])
                  ChoiceChip(
                    label: Text(providerLabel(provider), style: AppText.xs),
                    selected: _draft.provider == provider,
                    onSelected: (selected) => setState(
                      () => _draft = selected
                          ? _draft.copyWith(provider: provider)
                          : _draft.copyWith(clearProvider: true),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: Gap.xl),
            Text('When', style: AppText.sm.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: Gap.sm),
            OutlineAction(
              icon: Icons.date_range_rounded,
              label: _draft.from == null
                  ? 'Any date'
                  : '${formatSmsDate(_draft.from!)} — ${formatSmsDate(_draft.to!)}',
              onPressed: _pickDates,
              trailing: _draft.from == null
                  ? null
                  : IconButton(
                      onPressed: () =>
                          setState(() => _draft = _draft.copyWith(clearDates: true)),
                      icon: const Icon(Icons.close_rounded, size: 18),
                      tooltip: 'Clear dates',
                    ),
            ),

            const SizedBox(height: Gap.xl),
            Text('Amount', style: AppText.sm.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: Gap.sm),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _min,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'From', prefixText: 'ETB '),
                  ),
                ),
                const SizedBox(width: Gap.md),
                Expanded(
                  child: TextField(
                    controller: _max,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'To', prefixText: 'ETB '),
                  ),
                ),
              ],
            ),

            const SizedBox(height: Gap.xl),
            Row(
              children: [
                Expanded(
                  child: OutlineAction(
                    icon: Icons.restart_alt_rounded,
                    label: 'Clear all',
                    onPressed: () =>
                        Navigator.of(context).pop(const TransactionQuery()),
                  ),
                ),
                const SizedBox(width: Gap.md),
                Expanded(
                  child: PrimaryButton(
                    label: 'Apply',
                    onPressed: () => Navigator.of(context).pop(_applied),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
