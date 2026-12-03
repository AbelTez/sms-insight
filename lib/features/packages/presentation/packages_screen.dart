import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/state/app_providers.dart';
import '../../ingestion/domain/ussd_dialer.dart';
import '../../../shared/widgets/async_view.dart';

import '../../../core/formatting/formatters.dart';
import '../../../shared/theme/app_icons.dart';
import '../../../shared/theme/app_tokens.dart';
import '../../../shared/theme/app_typography.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/progress_ring.dart';
import '../../../shared/widgets/screen_header.dart';
import '../../../shared/widgets/soft_banner.dart';
import 'models/resource_view.dart';
import 'widgets/resource_meta.dart';

/// Every resource as its own card.
///
/// Balances are never merged across package instances, even when they share a
/// name: one balance message can describe several bundles with different
/// expiries.
class PackagesView extends StatelessWidget {
  const PackagesView({super.key, required this.resources, required this.onOpen});

  final List<ResourceView> resources;
  final ValueChanged<ResourceView> onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.only(bottom: Gap.xl),
      children: [
        const ScreenHeader(
          title: 'Packages',
          subtitle: 'Ethio Telecom · pull down to refresh',
        ),
        if (resources.isEmpty)
          const EmptyState(
            icon: AppIcons.packages,
            title: 'No package balances yet',
            message: 'Ethio Telecom balance messages appear here once the app '
                'receives them.',
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gap.screen),
            child: GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: Gap.md,
              crossAxisSpacing: Gap.md,
              childAspectRatio: 0.74,
              children: [
                for (final resource in resources)
                  _ResourceCard(resource: resource, onTap: () => onOpen(resource)),
              ],
            ),
          ),
        const SizedBox(height: Gap.screen),
        SoftBanner(
          icon: AppIcons.info,
          iconColor: theme.colorScheme.onSecondary,
          background: theme.colorScheme.secondary,
          title: "Amounts show what Ethio Telecom last reported by SMS. "
              "Usage since then isn't tracked.",
        ),
      ],
    );
  }
}

class _ResourceCard extends StatelessWidget {
  const _ResourceCard({required this.resource, required this.onTap});

  final ResourceView resource;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final expiresAt = resource.expiresAt;

    return AppCard(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ProgressRing(
            fraction: resource.fraction,
            size: 84,
            child: Icon(resourceIcon(resource.kind), size: 24, color: theme.colorScheme.primary),
          ),
          const SizedBox(height: Gap.md),
          // Scaled down rather than clipped: a five-figure MB balance is
          // wider than a two-figure one.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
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
                  style: AppText.xs.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Text(
            resource.total != null
                ? 'of ${formatQuantity(resource.total!)} ${resource.unit} · ${resource.kind.label}'
                : '${resource.kind.label} · bundle size not reported',
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppText.xs.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: Gap.sm),
          Text(
            expiresAt != null ? formatDaysLeft(expiresAt) : 'No expiry reported',
            textAlign: TextAlign.center,
            style: AppText.xxs.copyWith(
              fontWeight: FontWeight.w700,
              color: expiresAt != null
                  ? expiryTone(theme, daysUntil(expiresAt))
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}


/// Packages, read from the database.
///
/// Pulling down asks Ethio Telecom for a fresh balance by dialling *804#.
/// The reply is an SMS, so it arrives through the ordinary receiver and is
/// parsed and stored like any other message: the refresh does not produce
/// the figures, it just prompts the provider to send them.
class PackagesScreen extends ConsumerWidget {
  const PackagesScreen({super.key, required this.onOpen});

  final ValueChanged<ResourceView> onOpen;

  Future<void> _refresh(BuildContext context, WidgetRef ref) async {
    final result = await ref.read(ussdDialerProvider).dial(packageBalanceCode);
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result == UssdDialResult.dialled
              // Said plainly, because the balances do not change the moment
              // the dial completes; they change when the reply arrives.
              ? 'Asked Ethio Telecom for an update. Balances refresh when the '
                    'reply arrives.'
              : result.label,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RefreshIndicator(
      onRefresh: () => _refresh(context, ref),
      child: AsyncView(
        value: ref.watch(resourcesProvider),
        builder: (page) => PackagesView(resources: page.resources, onOpen: onOpen),
      ),
    );
  }
}
