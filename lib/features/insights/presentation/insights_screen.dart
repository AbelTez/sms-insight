import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatting/formatters.dart';
import '../../../core/state/app_providers.dart';
import '../../../shared/theme/app_icons.dart';
import '../../../shared/theme/app_tokens.dart';
import '../../../shared/theme/app_typography.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/async_view.dart';
import '../../../shared/widgets/screen_header.dart';
import '../../advice/presentation/advice_card.dart';
import '../../categories/presentation/category_visuals.dart';
import '../domain/monthly_insights.dart';

/// Where the month's money went.
class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> {
  late DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  bool get _isCurrentMonth {
    final now = DateTime.now();
    return _month.year == now.year && _month.month == now.month;
  }

  void _shift(int months) {
    setState(() => _month = DateTime(_month.year, _month.month + months));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.only(bottom: Gap.xl * 2),
      children: [
        ScreenHeader(
          title: 'Insights',
          subtitle: 'Where your money went',
          onBack: widget.onBack,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.screen),
          child: Row(
            children: [
              IconButton(
                onPressed: () => _shift(-1),
                icon: const Icon(AppIcons.back),
                tooltip: 'Previous month',
              ),
              Expanded(
                child: Text(
                  formatMonthLabel(_month),
                  textAlign: TextAlign.center,
                  style: AppText.display(18, color: theme.colorScheme.onSurface),
                ),
              ),
              IconButton(
                // Nothing has happened in the future, so there is nowhere
                // forward to go from this month.
                onPressed: _isCurrentMonth ? null : () => _shift(1),
                icon: const Icon(AppIcons.forward),
                tooltip: 'Next month',
              ),
            ],
          ),
        ),
        AsyncView(
          value: ref.watch(monthlyInsightsProvider(_month)),
          builder: (insights) => _Body(insights: insights),
        ),
      ],
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.insights});

  final MonthlyInsights insights;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.tokens;

    if (insights.isEmpty) {
      return const EmptyState(
        icon: AppIcons.money,
        title: 'Nothing recorded this month',
        message: 'Summaries are built from messages received from a verified '
            'provider address.',
      );
    }

    final change = insights.sentChange;
    final mostFrequent = insights.mostFrequent;
    final largest = insights.largest;

    return Column(
      children: [
        AppCard(
          margin: const EdgeInsets.symmetric(horizontal: Gap.screen),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _Figure(
                      label: 'Received',
                      amount: insights.received,
                      tone: tokens.success,
                    ),
                  ),
                  Expanded(
                    child: _Figure(
                      label: 'Sent & debited',
                      amount: insights.sent,
                      tone: theme.colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Gap.lg),
              Divider(height: 1, color: tokens.border),
              const SizedBox(height: Gap.md),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${insights.transactionCount} transaction'
                      '${insights.transactionCount == 1 ? '' : 's'}',
                      style: AppText.xs.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Text(
                    '${insights.net >= 0 ? '+' : '−'}'
                    '${formatEtb(insights.net.abs())} net',
                    style: AppText.number(
                      14,
                      color: insights.net >= 0 ? tokens.success : tokens.danger,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (change != null) ...[
          const SizedBox(height: Gap.md),
          _Note(
            icon: change > 0 ? AppIcons.outgoing : AppIcons.incoming,
            tone: change > 0 ? tokens.warning : tokens.success,
            text: change > 0
                ? 'You spent ${(change * 100).abs().round()}% more than last month.'
                : 'You spent ${(change * 100).abs().round()}% less than last month.',
          ),
        ],
        if (mostFrequent != null && mostFrequent.count > 1) ...[
          const SizedBox(height: Gap.sm),
          _Note(
            icon: AppIcons.money,
            tone: theme.colorScheme.primary,
            text: '${mostFrequent.name} is who you dealt with most — '
                '${mostFrequent.count} times.',
          ),
        ],
        if (largest != null) ...[
          const SizedBox(height: Gap.sm),
          _Note(
            icon: AppIcons.alerts,
            tone: theme.colorScheme.primary,
            text: 'Largest single movement: '
                '${formatEtb(largest.total)} '
                '${largest.received > 0 ? 'from' : 'to'} ${largest.name}.',
          ),
        ],
        // Before who the money went to: the question is what it was spent
        // on, and a name answers that only when you already remember who
        // the name is.
        // Last month, read before this month's detail: the detail answers
        // "what happened", and this answers "so what".
        const SectionTitle(title: 'Last month'),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: Gap.screen),
          child: AdviceCard(),
        ),
        if (insights.categories.isNotEmpty) ...[
          const SectionTitle(title: 'What it went on'),
          AppCard.flush(
            margin: const EdgeInsets.symmetric(horizontal: Gap.screen),
            child: DividedColumn(
              children: [
                for (final category in insights.categories)
                  _CategoryRow(category: category, monthTotal: insights.sent),
              ],
            ),
          ),
          if (insights.uncategorisedShare > 0.2)
            Padding(
              padding: const EdgeInsets.only(
                left: Gap.screen,
                right: Gap.screen,
                top: Gap.sm,
              ),
              child: Text(
                '${(insights.uncategorisedShare * 100).round()}% of this '
                'month has not been filed yet, so the shares above describe '
                'only part of it. Long press a transaction to say what it '
                'was for.',
                style: AppText.xs.copyWith(
                  height: 1.5,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
        if (insights.counterparties.isNotEmpty) ...[
          const SectionTitle(title: 'Who you dealt with'),
          AppCard.flush(
            margin: const EdgeInsets.symmetric(horizontal: Gap.screen),
            child: DividedColumn(
              children: [
                for (final party in insights.counterparties.take(6))
                  _BreakdownRow(
                    title: party.name,
                    subtitle: '${party.count} transaction'
                        '${party.count == 1 ? '' : 's'}',
                    amount: party.total,
                    share: party.total /
                        insights.counterparties.first.total.clamp(0.01, double.infinity),
                  ),
              ],
            ),
          ),
        ],
        const SectionTitle(title: 'By provider'),
        AppCard.flush(
          margin: const EdgeInsets.symmetric(horizontal: Gap.screen),
          child: DividedColumn(
            children: [
              for (final provider in insights.providers)
                _BreakdownRow(
                  title: provider.provider,
                  subtitle: '${provider.count} transaction'
                      '${provider.count == 1 ? '' : 's'}',
                  amount: provider.sent + provider.received,
                  share: (provider.sent + provider.received) /
                      (insights.providers.first.sent + insights.providers.first.received)
                          .clamp(0.01, double.infinity),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(Gap.screen),
          child: Text(
            'Built from messages your providers sent. A transaction whose '
            'message never arrived is not counted here.',
            style: AppText.xs.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.amount, required this.tone});

  final String label;
  final double amount;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppText.xs.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: Gap.xs),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(formatEtb(amount), style: AppText.number(22, color: tone)),
        ),
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.tone, required this.text});

  final IconData icon;
  final Color tone;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Gap.screen),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 15, color: tone),
          ),
          const SizedBox(width: Gap.sm),
          Expanded(
            child: Text(
              text,
              style: AppText.xs.copyWith(
                height: 1.4,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.share,
  });

  final String title;
  final String subtitle;
  final double amount;

  /// Relative to the largest row, so the bars compare within the list.
  final double share;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Gap.lg, vertical: 12),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.sm.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              Text(
                formatEtb(amount),
                style: AppText.number(14, color: theme.colorScheme.onSurface),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: const BorderRadius.all(Radius.circular(999)),
                  child: LinearProgressIndicator(
                    value: share.clamp(0.0, 1.0),
                    minHeight: 4,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(width: Gap.sm),
              Text(
                subtitle,
                style: AppText.micro.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One category's line in the month's breakdown.
///
/// Carries its share of the month and its movement against last month,
/// because a figure on its own answers nothing: 1,200 birr on transport is
/// only worth reading next to what it usually is.
class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.category, required this.monthTotal});

  final CategorySpend category;
  final double monthTotal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.tokens;
    final colour = Color(category.colorValue);
    final share = monthTotal <= 0 ? 0.0 : category.spent / monthTotal;
    final change = category.change;

    final (String? note, Color noteColour) = switch (change) {
      null when category.isNew => ('New this month', theme.colorScheme.onSurfaceVariant),
      null => (null, theme.colorScheme.onSurfaceVariant),
      final value when value > 0.01 => (
        'Up ${(value * 100).round()}%',
        tokens.danger,
      ),
      final value when value < -0.01 => (
        'Down ${(value.abs() * 100).round()}%',
        tokens.success,
      ),
      _ => ('About the same', theme.colorScheme.onSurfaceVariant),
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Gap.lg, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(iconForCategory(category.iconKey), size: 16, color: colour),
              const SizedBox(width: Gap.sm),
              Expanded(
                child: Text(
                  category.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.sm.copyWith(
                    fontWeight: FontWeight.w600,
                    fontStyle: category.isUncategorised
                        ? FontStyle.italic
                        : FontStyle.normal,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              Text(
                formatEtb(category.spent),
                style: AppText.number(14, color: theme.colorScheme.onSurface),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: AppRadius.pill,
            child: LinearProgressIndicator(
              value: share.clamp(0, 1),
              minHeight: 5,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation(colour),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Text(
                '${(share * 100).round()}% · ${category.count} transaction'
                '${category.count == 1 ? '' : 's'}',
                style: AppText.micro.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (note != null) ...[
                const Spacer(),
                Text(
                  note,
                  style: AppText.micro.copyWith(
                    fontWeight: FontWeight.w600,
                    color: noteColour,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
