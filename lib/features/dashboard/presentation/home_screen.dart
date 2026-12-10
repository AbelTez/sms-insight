import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/state/app_providers.dart';
import '../../advice/domain/generate_month_start_alert_use_case.dart';
import '../../advice/presentation/advice_card.dart';
import '../../budget/domain/spending_pace.dart';
import '../../categories/presentation/transaction_actions_sheet.dart';
import '../../../shared/widgets/async_view.dart';
import '../../ingestion/domain/sms_gateway.dart';
import '../../transactions/data/transaction_repository.dart';

import '../../../core/formatting/formatters.dart';
import '../../../shared/theme/app_icons.dart';
import '../../../shared/theme/app_tokens.dart';
import '../../../shared/theme/app_typography.dart';
import '../../../shared/widgets/app_buttons.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/masked_text.dart';
import '../../../shared/widgets/progress_ring.dart';
import '../../../shared/widgets/screen_header.dart';
import '../../../shared/widgets/soft_banner.dart';
import '../../packages/presentation/models/resource_view.dart';
import '../../packages/presentation/widgets/resource_meta.dart';
import '../../transactions/presentation/models/transaction_view.dart';
import '../../transactions/presentation/widgets/transaction_row.dart';
import 'money_flow.dart';

/// Home: money in and out, the packages closest to running out, anything that
/// needs attention, and the most recent activity.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({
    super.key,
    required this.onOpenTransaction,
    required this.onOpenResource,
    required this.onSeeAllTransactions,
    required this.onSeeAllPackages,
    required this.onSeeAlerts,
    required this.onOpenInsights,
    required this.onImport,
    required this.onOpenMessages,
  });

  final ValueChanged<TransactionView> onOpenTransaction;
  final ValueChanged<ResourceView> onOpenResource;
  final VoidCallback onSeeAllTransactions;
  final VoidCallback onSeeAllPackages;
  final VoidCallback onSeeAlerts;
  final VoidCallback onOpenInsights;
  final VoidCallback onImport;
  final VoidCallback onOpenMessages;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  FlowPeriod _period = FlowPeriod.week;

  /// The resource expiring soonest, if it expires within three days.
  ResourceView? _expiringSoon(List<ResourceView> resources) {
    ResourceView? soonest;
    for (final resource in resources) {
      final expiresAt = resource.expiresAt;
      if (expiresAt == null) continue;
      if (daysUntil(expiresAt) > 3) continue;
      if (soonest == null || expiresAt.isBefore(soonest.expiresAt!)) {
        soonest = resource;
      }
    }
    return soonest;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.tokens;

    final recentAsync = ref.watch(recentTransactionsProvider);
    final flowAsync = ref.watch(moneyFlowProvider(_period));
    final resourcesAsync = ref.watch(resourcesProvider);
    final balances = ref.watch(accountBalancesProvider).value ?? const [];
    final capability = ref.watch(ingestionCapabilityProvider).value;
    final profile = ref.watch(userProfileProvider).value;
    final hidden = ref.watch(amountsHiddenProvider);
    final pace = ref.watch(spendingPaceProvider).value;

    // One spinner until the first read lands, so an empty dashboard is never
    // mistaken for one that is still loading.
    if (recentAsync.isLoading && resourcesAsync.isLoading) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2));
    }

    final resources = resourcesAsync.value?.resources ?? const <ResourceView>[];
    // Totalled by the database over the chosen window, rather than by
    // reading every transaction into memory on each rebuild.
    final flow = flowAsync.value ?? const MoneyFlow(received: 0, sent: 0, transactionCount: 0);
    final recent = recentAsync.value ?? const <TransactionView>[];
    final carousel = resources.take(3).toList();
    final expiring = _expiringSoon(resources);

    return ListView(
      padding: const EdgeInsets.only(bottom: Gap.xl),
      children: [
        ScreenHeader(
          subtitle: formatHeaderDate(DateTime.now()),
          // Greets by first name where one was given; the profile is always
          // present by the time this screen is reachable.
          title: profile == null ? 'Selam' : 'Selam, ${profile.greetingName}',
          // The eye governs every figure on this screen, so it belongs in
          // the screen's own header rather than beside any one of them.
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: () => ref.read(amountsHiddenProvider.notifier).toggle(),
                icon: Icon(hidden ? AppIcons.reveal : AppIcons.conceal),
                tooltip: hidden ? 'Show amounts' : 'Hide amounts',
                style: IconButton.styleFrom(
                  foregroundColor: theme.colorScheme.onSurfaceVariant,
                  minimumSize: const Size.square(40),
                  shape: const CircleBorder(),
                ),
              ),
              const SizedBox(width: Gap.xs),
              IconButton(
                onPressed: widget.onImport,
                icon: const Icon(AppIcons.add),
                tooltip: 'Import SMS',
                style: IconButton.styleFrom(
                  backgroundColor: theme.colorScheme.secondary,
                  foregroundColor: theme.colorScheme.primary,
                  minimumSize: const Size.square(40),
                  shape: const CircleBorder(),
                ),
              ),
            ],
          ),
        ),
        // Without reception there is nothing to summarise, so the prompt
        // comes before the figures rather than buried in settings.
        if (capability == IngestionCapability.permissionRequired) ...[
          SoftBanner(
            icon: AppIcons.alerts,
            iconColor: tokens.warning,
            background: tokens.warningSoft,
            title: 'Turn on message reading to build your history',
            subtitle: 'Only messages from CBE, Telebirr and Ethio Telecom '
                'addresses are recorded.',
            onTap: () async {
              final result = await ref.read(smsGatewayProvider).requestPermission();
              if (result == IngestionCapability.active) {
                await ref.read(notificationServiceProvider).requestPermission();
              }
              ref.invalidate(ingestionCapabilityProvider);
            },
          ),
          const SizedBox(height: Gap.lg),
        ],
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.screen),
          child: _MoneyFlowCard(
            flow: flow,
            hidden: hidden,
            accountCount: balances.length,
            period: _period,
            onPeriodChanged: (value) => setState(() => _period = value),
          ),
        ),
        // Only in the days after a month turns. A summary of last month is
        // worth reading on the second of the month and is clutter on the
        // twenty-fourth, by which time the pace card above is the thing
        // that matters.
        if (DateTime.now().day <=
            GenerateMonthStartAlertUseCase.withinDays) ...[
          const SizedBox(height: Gap.md),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: Gap.screen),
            child: AdviceCard(showWhenEmpty: false),
          ),
        ],
        if (pace != null && pace.verdict != PaceVerdict.noLimit) ...[
          const SizedBox(height: Gap.md),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gap.screen),
            child: _PaceCard(pace: pace, hidden: hidden),
          ),
        ],
        if (balances.isNotEmpty) ...[
          const SectionTitle(title: 'Balances'),
          AppCard.flush(
            margin: const EdgeInsets.symmetric(horizontal: Gap.screen),
            child: DividedColumn(
              children: [
                for (final balance in balances)
                  _BalanceRow(balance: balance, hidden: hidden),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(
              left: Gap.screen,
              right: Gap.screen,
              top: Gap.sm,
            ),
            child: Text(
              'Each figure is what that provider last reported by SMS, not a '
              'live balance.',
              style: AppText.xs.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
        ],
        SectionTitle(
          title: 'This month',
          actionLabel: 'See insights',
          onAction: widget.onOpenInsights,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.screen),
          child: OutlineAction(
            icon: AppIcons.money,
            label: 'Where your money went',
            onPressed: widget.onOpenInsights,
            trailing: Icon(
              AppIcons.forward,
              size: 18,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        SectionTitle(
          title: 'Packages',
          actionLabel: 'All packages',
          onAction: widget.onSeeAllPackages,
        ),
        if (carousel.isEmpty)
          const EmptyState(
            icon: AppIcons.packages,
            title: 'No package balances yet',
            message: 'Ethio Telecom balance messages appear here once received.',
          )
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: Gap.screen),
            child: Row(
              children: [
                for (final resource in carousel) ...[
                  _ResourceMiniCard(
                    resource: resource,
                    onTap: () => widget.onOpenResource(resource),
                  ),
                  if (resource != carousel.last) const SizedBox(width: Gap.md),
                ],
              ],
            ),
          ),
        if (expiring != null) ...[
          const SizedBox(height: Gap.lg),
          SoftBanner(
            icon: AppIcons.warning,
            iconColor: tokens.warning,
            background: tokens.warningSoft,
            title: '${expiring.name ?? expiring.kind.label} · '
                '${formatDaysLeft(expiring.expiresAt!).toLowerCase()}',
            subtitle: '${formatQuantity(expiring.remaining)} ${expiring.unit} left · '
                '${formatExpiry(expiring.expiresAt!)}',
            onTap: widget.onSeeAlerts,
          ),
        ],
        SectionTitle(
          title: 'Recent activity',
          actionLabel: 'See all',
          onAction: widget.onSeeAllTransactions,
        ),
        AppCard.flush(
          margin: const EdgeInsets.symmetric(horizontal: Gap.screen),
          child: recent.isEmpty
              ? const EmptyState(
                  icon: AppIcons.money,
                  title: 'No transactions yet',
                  message: 'History is built from messages received from a '
                      'verified provider address.',
                )
              : DividedColumn(
                  children: [
                    for (final tx in recent)
                      TransactionRow(
                        transaction: tx,
                        hideAmount: hidden,
                        onTap: () => widget.onOpenTransaction(tx),
                        onLongPress: () =>
                            showTransactionActions(context, ref, tx),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: Gap.lg),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.screen),
          child: Row(
            children: [
              Expanded(
                child: OutlineAction(
                  icon: AppIcons.paste,
                  label: 'Paste SMS',
                  dashedAccent: true,
                  onPressed: widget.onImport,
                ),
              ),
              const SizedBox(width: Gap.md),
              Expanded(
                child: OutlineAction(
                  icon: AppIcons.archive,
                  label: 'All messages',
                  onPressed: widget.onOpenMessages,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The dark feature card: totals for the selected period and the last balance
/// any message reported.
class _MoneyFlowCard extends StatelessWidget {
  const _MoneyFlowCard({
    required this.flow,
    required this.hidden,
    required this.accountCount,
    required this.period,
    required this.onPeriodChanged,
  });

  final MoneyFlow flow;
  final bool hidden;
  final int accountCount;
  final FlowPeriod period;
  final ValueChanged<FlowPeriod> onPeriodChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).tokens;
    final onInk = tokens.inkForeground;

    return Container(
      decoration: BoxDecoration(
        gradient: tokens.inkGradient,
        borderRadius: AppRadius.feature,
        boxShadow: tokens.cardShadow,
      ),
      padding: const EdgeInsets.all(Gap.screen),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Money flow',
                  style: AppText.xs.copyWith(
                    fontWeight: FontWeight.w500,
                    color: onInk.withValues(alpha: 0.7),
                  ),
                ),
              ),
              _PeriodToggle(
                period: period,
                onChanged: onPeriodChanged,
                onInk: onInk,
                ink: tokens.ink,
              ),
            ],
          ),
          const SizedBox(height: Gap.lg),
          Row(
            children: [
              Expanded(
                child: _FlowTotal(
                  icon: AppIcons.incoming,
                  label: 'Received',
                  amount: flow.received,
                  hidden: hidden,
                  onInk: onInk,
                ),
              ),
              const SizedBox(width: Gap.lg),
              Expanded(
                child: _FlowTotal(
                  icon: AppIcons.outgoing,
                  label: 'Sent & debited',
                  amount: flow.sent,
                  hidden: hidden,
                  onInk: onInk,
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.lg),
          Divider(height: 1, thickness: 1, color: onInk.withValues(alpha: 0.15)),
          const SizedBox(height: Gap.md),
          // One combined balance would be a figure the user does not have,
          // so the card counts accounts and the balances themselves are
          // listed separately, each attributed.
          Text(
            accountCount == 0
                ? 'No balance reported yet'
                : '$accountCount account${accountCount == 1 ? '' : 's'} reporting '
                      'below',
            style: AppText.xs.copyWith(color: onInk.withValues(alpha: 0.7)),
          ),
        ],
      ),
    );
  }
}

class _FlowTotal extends StatelessWidget {
  const _FlowTotal({
    required this.icon,
    required this.label,
    required this.amount,
    required this.hidden,
    required this.onInk,
  });

  final IconData icon;
  final String label;
  final double amount;
  final bool hidden;
  final Color onInk;

  @override
  Widget build(BuildContext context) {
    final formatted = formatEtb(amount);
    final split = formatted.lastIndexOf('.');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: onInk.withValues(alpha: 0.7)),
            const SizedBox(width: Gap.xs),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.xs.copyWith(color: onInk.withValues(alpha: 0.7)),
              ),
            ),
          ],
        ),
        const SizedBox(height: Gap.xs),
        if (hidden)
          Text(
            hiddenMoney,
            maxLines: 1,
            style: AppText.number(24, color: onInk),
          )
        else
          Text.rich(
            TextSpan(
              text: formatted.substring(0, split),
              style: AppText.number(24, color: onInk),
              children: [
                TextSpan(
                  text: formatted.substring(split),
                  style: AppText.number(
                    14,
                    color: onInk.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
            maxLines: 1,
          ),
      ],
    );
  }
}

class _PeriodToggle extends StatelessWidget {
  const _PeriodToggle({
    required this.period,
    required this.onChanged,
    required this.onInk,
    required this.ink,
  });

  final FlowPeriod period;
  final ValueChanged<FlowPeriod> onChanged;
  final Color onInk;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: onInk.withValues(alpha: 0.1),
        borderRadius: AppRadius.pill,
      ),
      padding: const EdgeInsets.all(2),
      child: Row(
        children: [
          for (final option in FlowPeriod.values)
            Semantics(
              button: true,
              selected: option == period,
              child: Material(
                color: option == period ? onInk : Colors.transparent,
                shape: const RoundedRectangleBorder(borderRadius: AppRadius.pill),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onChanged(option),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    child: Text(
                      option.label,
                      style: AppText.xxs.copyWith(
                        fontWeight: FontWeight.w600,
                        color: option == period ? ink : onInk,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Compact package card for the home carousel.
class _ResourceMiniCard extends StatelessWidget {
  const _ResourceMiniCard({required this.resource, required this.onTap});

  final ResourceView resource;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final expiresAt = resource.expiresAt;

    return SizedBox(
      width: 144,
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(resourceIcon(resource.kind), size: 16, color: theme.colorScheme.primary),
                const Spacer(),
                Text(
                  expiresAt != null ? formatDaysLeftShort(expiresAt) : 'No expiry',
                  style: AppText.micro.copyWith(
                    fontWeight: FontWeight.w700,
                    color: expiresAt != null
                        ? expiryTone(theme, daysUntil(expiresAt))
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: Gap.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  formatQuantity(resource.remaining),
                  style: AppText.number(24, color: theme.colorScheme.onSurface),
                ),
                const SizedBox(width: 2),
                Text(
                  resource.unit,
                  style: AppText.xs.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            Text(
              '${resource.kind.label} remaining',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.xxs.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: Gap.sm),
            ProgressBar(fraction: resource.fraction),
          ],
        ),
      ),
    );
  }
}


/// One account and what it last reported.
class _BalanceRow extends StatelessWidget {
  const _BalanceRow({required this.balance, required this.hidden});

  final AccountBalance balance;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Gap.lg, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  balance.provider,
                  style: AppText.sm.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                if (balance.accountRef == null)
                  Text(
                    'Reported ${formatSmsDate(balance.reportedAt)}',
                    style: AppText.xs.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  )
                else
                  Row(
                    children: [
                      MaskedText(
                        value: balance.accountRef!,
                        style: AppText.xs.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Flexible(
                        child: Text(
                          '· ${formatSmsDate(balance.reportedAt)}',
                          overflow: TextOverflow.ellipsis,
                          style: AppText.xs.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          Text(
            hidden ? 'ETB $hiddenMoney' : 'ETB ${formatEtb(balance.amount)}',
            style: AppText.number(15, color: theme.colorScheme.onSurface),
          ),
        ],
      ),
    );
  }
}

/// How the month is going against the limit the user set.
///
/// Says it in days rather than percentages. "Day 18, and the spending is at
/// day 26" is a sentence somebody can act on; "you have used 84% of your
/// budget" is a statistic about the past.
class _PaceCard extends StatelessWidget {
  const _PaceCard({required this.pace, required this.hidden});

  final SpendingPace pace;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.tokens;

    final (Color tone, String headline) = switch (pace.verdict) {
      PaceVerdict.over => (tokens.danger, 'Over your limit'),
      PaceVerdict.ahead => (tokens.warning, 'Spending faster than the month'),
      PaceVerdict.onTrack => (tokens.success, 'On track'),
      PaceVerdict.comfortable => (tokens.success, 'Comfortably under'),
      PaceVerdict.noLimit => (theme.colorScheme.onSurfaceVariant, ''),
    };

    final asDays = pace.spentAsDays?.round();
    final daysLeft = pace.daysInMonth - pace.dayOfMonth;
    final remaining = pace.remaining ?? 0;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                pace.verdict == PaceVerdict.over
                    ? AppIcons.warning
                    : AppIcons.money,
                size: 16,
                color: tone,
              ),
              const SizedBox(width: Gap.sm),
              Expanded(
                child: Text(
                  headline,
                  style: AppText.sm.copyWith(
                    fontWeight: FontWeight.w700,
                    color: tone,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.sm),
          ClipRRect(
            borderRadius: AppRadius.pill,
            child: LinearProgressIndicator(
              value: (pace.shareOfLimit ?? 0).clamp(0, 1),
              minHeight: 6,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation(tone),
            ),
          ),
          const SizedBox(height: Gap.sm),
          Text(
            // The eye covers these too: a limit and what is left of it say
            // as much about someone's money as a balance does.
            hidden
                ? '$hiddenMoney of $hiddenMoney ETB'
                : '${formatEtb(pace.spent)} of ${formatEtb(pace.limit!)} ETB',
            style: AppText.number(16, color: theme.colorScheme.onSurface),
          ),
          const SizedBox(height: 2),
          Text(
            switch (pace.verdict) {
              PaceVerdict.over when daysLeft > 0 => hidden
                  ? '$daysLeft day${daysLeft == 1 ? '' : 's'} of the month left.'
                  : '${formatEtb(-remaining)} ETB over, with $daysLeft '
                        'day${daysLeft == 1 ? '' : 's'} still to go.',
              PaceVerdict.over => 'The month is done.',
              _ when asDays != null =>
                'Day ${pace.dayOfMonth} of the month, and the spending is at '
                    'day $asDays.',
              _ => '',
            },
            style: AppText.xs.copyWith(
              height: 1.4,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
