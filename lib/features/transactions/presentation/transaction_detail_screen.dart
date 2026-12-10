import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatting/formatters.dart';
import '../../../core/database/app_database.dart';
import '../../../core/state/app_providers.dart';
import '../../categories/presentation/category_visuals.dart';
import '../../categories/presentation/transaction_actions_sheet.dart';
import '../../../shared/theme/app_icons.dart';
import '../../../shared/theme/app_tokens.dart';
import '../../../shared/theme/app_typography.dart';
import '../../../shared/widgets/app_buttons.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/detail_row.dart';
import '../../../shared/widgets/screen_header.dart';
import '../../../shared/widgets/status_pill.dart';
import 'models/transaction_view.dart';
import 'widgets/transaction_row.dart';

/// Full field breakdown for one transaction, with the original SMS one tap
/// away so every value can be checked against its source.
class TransactionDetailScreen extends ConsumerStatefulWidget {
  const TransactionDetailScreen({super.key, required this.transaction, this.onBack});

  final TransactionView transaction;
  final VoidCallback? onBack;

  @override
  ConsumerState<TransactionDetailScreen> createState() =>
      _TransactionDetailScreenState();
}

class _TransactionDetailScreenState extends ConsumerState<TransactionDetailScreen> {
  bool _showSms = false;

  /// Removes this one transaction, leaving the rest of the history alone.
  ///
  /// Until now the only way to get rid of anything was to clear everything,
  /// which is not a choice between keeping and removing one row — it is a
  /// choice between the app and nothing.
  Future<void> _delete() async {
    final tx = widget.transaction;
    // Taken before the dialog: afterwards this screen is on its way out, and
    // looking the messenger up through a context being disposed is reaching
    // through a widget that is already gone.
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this transaction?'),
        content: Text(
          'It comes out of your history and your totals. The original SMS '
          'stays in Messages, so you can still read what '
          '${tx.provider} sent.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep it'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await ref.read(transactionRepositoryProvider).delete(tx.id);
    if (!mounted) return;

    // Back to the list, because this screen is now showing something that no
    // longer exists.
    widget.onBack?.call();
    messenger.showSnackBar(
      const SnackBar(content: Text('Transaction deleted.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.tokens;
    final tx = widget.transaction;
    final meta = transactionMeta(tx.kind);
    final isIncoming = meta.isIncoming;
    final totalDebited = tx.totalDebited;

    return ListView(
      padding: const EdgeInsets.only(bottom: Gap.xl * 2),
      children: [
        ScreenHeader(title: '', onBack: widget.onBack),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.screen),
          child: Column(
            children: [
              IconTile(
                icon: meta.icon,
                size: 56,
                foreground: isIncoming ? tokens.success : tokens.danger,
                background: isIncoming ? tokens.successSoft : tokens.dangerSoft,
              ),
              const SizedBox(height: Gap.md),
              Text(
                '${tx.kind.label} ${isIncoming ? 'from' : 'to'} ${tx.counterpartyLabel}',
                textAlign: TextAlign.center,
                style: AppText.sm.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Gap.xs),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '${isIncoming ? '+' : '−'}${formatEtb(tx.amount)}',
                      style: AppText.number(36, color: theme.colorScheme.onSurface),
                    ),
                    const SizedBox(width: Gap.sm),
                    Text(
                      'ETB',
                      style: AppText.base.copyWith(
                        fontSize: 18,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Gap.md),
              StatusPill(
                icon: tx.parseState == ParseState.parsed ? AppIcons.parsed : AppIcons.partial,
                label: tx.parseState.label,
                foreground: tx.parseState == ParseState.parsed ? tokens.success : tokens.warning,
                background: tx.parseState == ParseState.parsed
                    ? tokens.successSoft
                    : tokens.warningSoft,
              ),
            ],
          ),
        ),
        const SizedBox(height: Gap.xl),
        AppCard.flush(
          margin: const EdgeInsets.symmetric(horizontal: Gap.screen),
          child: DividedColumn(
            children: [
              DetailRow(
                label: 'Counterparty',
                value: tx.counterpartyLabel,
                isUnstated: !tx.hasCounterparty,
              ),
              if (tx.counterpartyPhone != null)
                DetailRow(
                  label: 'Phone',
                  value: tx.counterpartyPhone!,
                  isSensitive: true,
                ),
              if (tx.accountRef != null)
                DetailRow(
                  label: 'Your account',
                  value: tx.accountRef!,
                  isSensitive: true,
                ),
              DetailRow(label: 'Provider', value: tx.provider),
              // The one field not read out of the message body.
              DetailRow(
                label: 'Sent from',
                value: tx.senderAddress ?? 'No address',
                isUnstated: tx.senderAddress == null,
                isSensitive: true,
              ),
              DetailRow(label: 'Date & time', value: formatSmsDate(tx.occurredAt)),
              DetailRow(label: 'Reference', value: tx.reference),
            ],
          ),
        ),
        const SizedBox(height: Gap.md),
        AppCard.flush(
          margin: const EdgeInsets.symmetric(horizontal: Gap.screen),
          child: DividedColumn(
            children: [
              DetailRow(label: 'Transfer amount', value: '${formatEtb(tx.amount)} ETB'),
              DetailRow(
                label: 'Service fee',
                value: tx.fee != null ? '${formatEtb(tx.fee!)} ETB' : 'Not stated',
                isUnstated: tx.fee == null,
              ),
              DetailRow(
                label: 'VAT',
                value: tx.vat != null ? '${formatEtb(tx.vat!)} ETB' : 'Not stated',
                isUnstated: tx.vat == null,
              ),
              // Shown only when the message stated the components it is made
              // of, never as a guess at what was really taken.
              if (totalDebited != null)
                DetailRow(
                  label: 'Total debited',
                  value: '${formatEtb(totalDebited)} ETB',
                  isStrong: true,
                ),
              DetailRow(
                label: 'Reported balance',
                value: tx.reportedBalance != null
                    ? '${formatEtb(tx.reportedBalance!)} ETB'
                    : 'Not stated',
                isUnstated: tx.reportedBalance == null,
              ),
            ],
          ),
        ),
        const SizedBox(height: Gap.md),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.screen),
          child: OutlineAction(
            icon: AppIcons.sourceMessage,
            label: tx.rawSms.isEmpty
                ? 'Original SMS was deleted'
                : '${_showSms ? 'Hide' : 'View'} original SMS',
            // Said plainly rather than shown as an empty panel: the figures
            // on this screen were read from a message that is no longer
            // there to check them against, and that is worth knowing.
            onPressed: tx.rawSms.isEmpty
                ? null
                : () => setState(() => _showSms = !_showSms),
            trailing: Icon(
              _showSms ? Icons.expand_less_rounded : AppIcons.forward,
              size: 18,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        if (_showSms && tx.rawSms.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(
              left: Gap.screen,
              right: Gap.screen,
              top: Gap.sm,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: AppRadius.card,
              ),
              child: Padding(
                padding: const EdgeInsets.all(Gap.lg),
                child: Text(
                  tx.rawSms,
                  style: AppText.xs.copyWith(
                    fontFamily: 'monospace',
                    height: 1.6,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: Gap.lg),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.screen),
          child: Row(
            children: [
              Text(
                'Category',
                style: AppText.sm.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              CategoryChip(
                category: (ref.watch(categoriesProvider).value ??
                        const <Category>[])
                    .where((category) => category.id == tx.categoryId)
                    .firstOrNull,
                onTap: () => showCategoryPicker(context, ref, tx),
              ),
            ],
          ),
        ),
        const SizedBox(height: Gap.xl),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.screen),
          child: DangerAction(
            label: 'Delete this transaction',
            onPressed: _delete,
          ),
        ),
      ],
    );
  }
}
