import 'package:material_ui/material_ui.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../shared/theme/app_icons.dart';
import '../../../../shared/theme/app_tokens.dart';
import '../../../../shared/theme/app_typography.dart';
import '../../../../shared/widgets/status_pill.dart';
import '../models/transaction_view.dart';

/// Icon and tone for each transaction type.
({IconData icon, bool isIncoming}) transactionMeta(TxKind kind) {
  return switch (kind) {
    TxKind.received => (icon: AppIcons.incoming, isIncoming: true),
    TxKind.sent => (icon: AppIcons.outgoing, isIncoming: false),
    TxKind.debit => (icon: AppIcons.outgoing, isIncoming: false),
    TxKind.payment => (icon: AppIcons.payment, isIncoming: false),
  };
}

/// A single transaction in a list: direction icon, counterparty, the type and
/// provider, and the signed amount.
class TransactionRow extends StatelessWidget {
  const TransactionRow({
    super.key,
    required this.transaction,
    required this.onTap,
    this.hideAmount = false,
  });

  final TransactionView transaction;
  final VoidCallback onTap;

  /// Covers the figure, for the dashboard's eye. Off by default, so the
  /// transactions list the user has deliberately opened still reads normally.
  final bool hideAmount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.tokens;
    final meta = transactionMeta(transaction.kind);
    final isIncoming = meta.isIncoming;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Gap.lg, vertical: Gap.md),
        child: Row(
          children: [
            IconTile(
              icon: meta.icon,
              foreground: isIncoming ? tokens.success : tokens.danger,
              background: isIncoming ? tokens.successSoft : tokens.dangerSoft,
            ),
            const SizedBox(width: Gap.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    transaction.counterpartyLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.sm.copyWith(
                      fontWeight: FontWeight.w600,
                      fontStyle: transaction.hasCounterparty ? FontStyle.normal : FontStyle.italic,
                      color: transaction.hasCounterparty
                          ? theme.colorScheme.onSurface
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    '${transaction.kind.label} · ${transaction.provider} · '
                    '${formatSmsDate(transaction.occurredAt)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.xs.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(width: Gap.sm),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  // No sign while covered: the direction is already in the
                  // icon, and "+••••••" reads as a figure rather than a
                  // deliberate blank.
                  hideAmount
                      ? hiddenMoney
                      : '${isIncoming ? '+' : '−'}${formatEtb(transaction.amount)}',
                  style: AppText.number(
                    14,
                    color: isIncoming ? tokens.success : theme.colorScheme.onSurface,
                  ),
                ),
                Text(
                  transaction.fee != null && !hideAmount
                      ? 'ETB · fee ${formatEtb(transaction.fee!)}'
                      : 'ETB',
                  style: AppText.micro.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
