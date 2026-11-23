import 'package:material_ui/material_ui.dart';

import '../../../core/formatting/formatters.dart';
import '../../../shared/theme/app_icons.dart';
import '../../../shared/theme/app_tokens.dart';
import '../../../shared/theme/app_typography.dart';
import '../../../shared/widgets/app_buttons.dart';
import '../../../shared/widgets/app_card.dart';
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
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.transactions,
    required this.resources,
    required this.onOpenTransaction,
    required this.onOpenResource,
    required this.onSeeAllTransactions,
    required this.onSeeAllPackages,
    required this.onSeeAlerts,
    required this.onImport,
    required this.onOpenMessages,
  });

  final List<TransactionView> transactions;
  final List<ResourceView> resources;
  final ValueChanged<TransactionView> onOpenTransaction;
  final ValueChanged<ResourceView> onOpenResource;
  final VoidCallback onSeeAllTransactions;
  final VoidCallback onSeeAllPackages;
  final VoidCallback onSeeAlerts;
  final VoidCallback onImport;
  final VoidCallback onOpenMessages;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  FlowPeriod _period = FlowPeriod.week;

  /// The resource expiring soonest, if it expires within three days.
  ResourceView? get _expiringSoon {
    ResourceView? soonest;
    for (final resource in widget.resources) {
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
    final summary = MoneyFlowSummary.from(widget.transactions, _period);
    final recent = widget.transactions.take(4).toList();
    final carousel = widget.resources.take(3).toList();
    final expiring = _expiringSoon;

    return ListView(
      padding: const EdgeInsets.only(bottom: Gap.xl),
      children: [
        ScreenHeader(
          subtitle: formatHeaderDate(DateTime.now()),
          title: 'Selam',
          trailing: IconButton(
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
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.screen),
          child: _MoneyFlowCard(
            summary: summary,
            period: _period,
            onPeriodChanged: (value) => setState(() => _period = value),
          ),
        ),
        SectionTitle(
          title: 'Packages',
          actionLabel: 'All packages',
          onAction: widget.onSeeAllPackages,
        ),
        if (carousel.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gap.screen),
            child: AppCard(
              child: Text(
                'No package balances reported yet',
                style: AppText.sm.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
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
            title: '${expiring.name ?? expiring.kind.label} '
                '${daysUntil(expiring.expiresAt!) <= 1 ? 'expires tomorrow' : 'expires soon'}',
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
              ? Padding(
                  padding: const EdgeInsets.all(Gap.xl),
                  child: Center(
                    child: Text(
                      'Nothing imported yet',
                      style: AppText.sm.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ),
                )
              : DividedColumn(
                  children: [
                    for (final tx in recent)
                      TransactionRow(
                        transaction: tx,
                        onTap: () => widget.onOpenTransaction(tx),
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
    required this.summary,
    required this.period,
    required this.onPeriodChanged,
  });

  final MoneyFlowSummary summary;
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
                  amount: summary.received,
                  onInk: onInk,
                ),
              ),
              const SizedBox(width: Gap.lg),
              Expanded(
                child: _FlowTotal(
                  icon: AppIcons.outgoing,
                  label: 'Sent & debited',
                  amount: summary.sentAndDebited,
                  onInk: onInk,
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.lg),
          Divider(height: 1, thickness: 1, color: onInk.withValues(alpha: 0.15)),
          const SizedBox(height: Gap.md),
          if (summary.latestBalance != null) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Last reported balance · ${summary.latestBalanceProvider}',
                    style: AppText.xs.copyWith(color: onInk.withValues(alpha: 0.7)),
                  ),
                ),
                Text(
                  'ETB ${formatEtb(summary.latestBalance!)}',
                  style: AppText.number(13, weight: FontWeight.w600, color: onInk),
                ),
              ],
            ),
            const SizedBox(height: 2),
            // Stated plainly, because a stale SMS figure must never read as a
            // live account balance.
            Text(
              'From latest SMS, not a live balance',
              style: AppText.micro.copyWith(color: onInk.withValues(alpha: 0.5)),
            ),
          ] else
            Text(
              'No balance reported yet',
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
    required this.onInk,
  });

  final IconData icon;
  final String label;
  final double amount;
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
                  expiresAt != null ? '${daysUntil(expiresAt)}d left' : 'No expiry',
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
