import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/state/app_providers.dart';
import '../../../shared/theme/app_icons.dart';
import '../../../shared/theme/app_tokens.dart';
import '../../../shared/theme/app_typography.dart';
import '../../transactions/presentation/models/transaction_view.dart';
import '../domain/category_model.dart';
import 'category_visuals.dart';

/// What a long press on a transaction offers.
///
/// A long press rather than a swipe: a swipe that deletes is one careless
/// thumb away from losing a record, and the same gesture cannot also mean
/// "file this". A sheet names both actions and commits to neither.
Future<void> showTransactionActions(
  BuildContext context,
  WidgetRef ref,
  TransactionView transaction,
) async {
  final chosen = await showModalBottomSheet<_SheetResult>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => _ActionsSheet(transaction: transaction),
  );

  // The picker is opened from the screen's context, not the sheet's.
  //
  // The sheet closes itself first, and anything shown from a context that
  // has just been popped is shown from a route that no longer exists — the
  // tap did nothing at all, with no error to explain it. So the sheet
  // reports what was chosen and the caller, which is still mounted, acts.
  if (chosen != _SheetResult.categorise || !context.mounted) return;
  await showCategoryPicker(context, ref, transaction);
}

/// What the sheet was asked for. Acted on by its caller.
enum _SheetResult { categorise }

class _ActionsSheet extends ConsumerWidget {
  const _ActionsSheet({required this.transaction});

  final TransactionView transaction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final categories = ref.watch(categoriesProvider).value ?? const <Category>[];
    final current = categories
        .where((category) => category.id == transaction.categoryId)
        .firstOrNull;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Gap.screen, 0, Gap.screen, Gap.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              transaction.counterpartyLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.display(18, color: theme.colorScheme.onSurface),
            ),
            const SizedBox(height: 2),
            Text(
              '${transaction.kind.label} · ${transaction.provider}',
              style: AppText.xs.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (transaction.remark != null) ...[
              const SizedBox(height: Gap.sm),
              // Shown because it is what the user themselves wrote, and it
              // is usually the answer to "what was this for".
              Text(
                '“${transaction.remark}”',
                style: AppText.sm.copyWith(
                  fontStyle: FontStyle.italic,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: Gap.lg),
            _SheetAction(
              icon: iconForCategory(current?.iconKey),
              label: current == null
                  ? 'Add to a category'
                  : 'Change category · ${current.name}',
              onTap: () => Navigator.of(context).pop(_SheetResult.categorise),
            ),
            if (current != null)
              _SheetAction(
                icon: Icons.label_off_outlined,
                label: 'Remove from ${current.name}',
                onTap: () async {
                  await ref
                      .read(categoryRepositoryProvider)
                      .assign(transaction.id, null);
                  if (context.mounted) Navigator.of(context).pop();
                },
              ),
            _SheetAction(
              icon: AppIcons.delete,
              label: 'Delete this transaction',
              danger: true,
              onTap: () async {
                final messenger = ScaffoldMessenger.of(context);
                final navigator = Navigator.of(context);
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Delete this transaction?'),
                    content: const Text(
                      'It comes out of your history and your totals. The '
                      'original SMS stays in Messages.',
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

                await ref
                    .read(transactionRepositoryProvider)
                    .delete(transaction.id);
                navigator.pop();
                messenger.showSnackBar(
                  const SnackBar(content: Text('Transaction deleted.')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetAction extends StatelessWidget {
  const _SheetAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colour = danger ? theme.tokens.danger : theme.colorScheme.onSurface;

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.tile,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: Gap.sm),
        child: Row(
          children: [
            Icon(icon, size: 20, color: colour),
            const SizedBox(width: Gap.md),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.sm.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colour,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Picks a category, then offers to remember it for this counterparty.
///
/// The offer is the point. Filing every transaction by hand is a chore
/// nobody keeps up for more than a few weeks; being asked once per name
/// turns it into a chore that ends.
Future<void> showCategoryPicker(
  BuildContext context,
  WidgetRef ref,
  TransactionView transaction,
) async {
  final picked = await showModalBottomSheet<Category>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => const _CategoryPicker(),
  );
  if (picked == null) return;

  final repository = ref.read(categoryRepositoryProvider);
  await repository.assign(transaction.id, picked.id);

  final counterparty = transaction.counterparty;
  if (counterparty == null || !context.mounted) return;

  // Not offered when a rule already says this: being asked the same
  // question every time is its own kind of nagging.
  final existing = await repository.ruleFor(counterparty);
  if (existing == picked.id || !context.mounted) return;

  final messenger = ScaffoldMessenger.of(context);
  final always = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Always file $counterparty under ${picked.name}?'),
      content: const Text(
        'Transactions already stored under this name are filed too, except '
        'any you have categorised by hand. You can change it later.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Just this one'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Always'),
        ),
      ],
    ),
  );
  if (always != true) return;

  final filed = await repository.rememberRule(
    counterparty: counterparty,
    categoryId: picked.id,
  );
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        filed <= 1
            ? '$counterparty will be filed under ${picked.name}.'
            : '$filed transactions filed under ${picked.name}.',
      ),
    ),
  );
}

class _CategoryPicker extends ConsumerWidget {
  const _CategoryPicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final categories = ref.watch(categoriesProvider).value ?? const <Category>[];
    final expense = categories.where((c) => c.kind == CategoryKind.expense);
    final income = categories.where((c) => c.kind == CategoryKind.income);

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(Gap.screen, 0, Gap.screen, Gap.lg),
          children: [
            Text(
              'What was this for?',
              style: AppText.display(20, color: theme.colorScheme.onSurface),
            ),
            const SizedBox(height: Gap.lg),
            for (final group in [
              (label: CategoryKind.expense.label, items: expense),
              (label: CategoryKind.income.label, items: income),
            ]) ...[
              if (group.items.isNotEmpty) ...[
                Text(
                  group.label.toUpperCase(),
                  style: AppText.xs.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: Gap.sm),
                Wrap(
                  spacing: Gap.md,
                  runSpacing: Gap.md,
                  children: [
                    for (final category in group.items)
                      CategoryChip(
                        category: category,
                        size: CategoryChipSize.target,
                        onTap: () => Navigator.of(context).pop(category),
                      ),
                  ],
                ),
                const SizedBox(height: Gap.lg),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
