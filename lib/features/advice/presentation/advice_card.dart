import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatting/formatters.dart';
import '../../../core/state/app_providers.dart';
import '../../../shared/theme/app_icons.dart';
import '../../../shared/theme/app_tokens.dart';
import '../../../shared/theme/app_typography.dart';
import '../../../shared/widgets/app_card.dart';
import '../domain/monthly_advice.dart';

/// What the finished month looked like, in a few sentences.
///
/// Every figure here was computed from the user's own transactions and can
/// be checked against the month's breakdown on the same screen. Nothing is
/// inferred, and nothing leaves the phone to produce it.
class AdviceCard extends ConsumerWidget {
  const AdviceCard({super.key, this.showWhenEmpty = true});

  /// The dashboard shows this only in the days after a month turns, and has
  /// nothing to say in the meantime; the insights screen says why instead.
  final bool showWhenEmpty;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final advice = ref.watch(monthlyAdviceProvider).value;
    final hidden = ref.watch(amountsHiddenProvider);

    if (advice == null) return const SizedBox.shrink();

    if (!advice.hasAdvice) {
      if (!showWhenEmpty) return const SizedBox.shrink();
      return AppCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              AppIcons.insights,
              size: 18,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: Gap.md),
            Expanded(
              child: Text(
                switch (advice.gap) {
                  AdviceGap.needsAnotherMonth =>
                    'Everything here is a comparison, and there is only one '
                        'month recorded so far. Next month this will have '
                        'something to say.',
                  AdviceGap.noHistory || null =>
                    'Nothing was recorded last month, so there is nothing to '
                        'compare this one against yet.',
                },
                style: AppText.xs.copyWith(
                  height: 1.5,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(AppIcons.insights, size: 16, color: theme.colorScheme.primary),
              const SizedBox(width: Gap.sm),
              Expanded(
                child: Text(
                  '${formatMonthLabel(advice.month)} in money',
                  style: AppText.sm.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.md),
          for (final note in advice.notes) ...[
            _Note(note: note, hidden: hidden),
            if (note != advice.notes.last) const SizedBox(height: Gap.sm),
          ],
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.note, required this.hidden});

  final AdviceNote note;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.tokens;

    final colour = switch (note.tone) {
      AdviceTone.good => tokens.success,
      AdviceTone.warning => tokens.warning,
      AdviceTone.caveat => theme.colorScheme.onSurfaceVariant,
      AdviceTone.neutral => theme.colorScheme.onSurface,
    };

    final amount = note.amount;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: colour, shape: BoxShape.circle),
          ),
        ),
        const SizedBox(width: Gap.sm),
        Expanded(
          child: Text.rich(
            TextSpan(
              text: note.text,
              style: AppText.xs.copyWith(
                height: 1.5,
                color: note.tone == AdviceTone.caveat
                    ? theme.colorScheme.onSurfaceVariant
                    : theme.colorScheme.onSurface,
              ),
              children: [
                if (amount != null)
                  TextSpan(
                    // Covered by the same eye as every other figure: the
                    // amount travels beside the sentence rather than inside
                    // it, exactly so this is possible.
                    text: ' ${hidden ? hiddenMoney : formatEtb(amount)} ETB.',
                    style: AppText.number(13, color: colour),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
