import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/state/app_providers.dart';
import '../../../shared/widgets/async_view.dart';

import '../../../core/formatting/formatters.dart';
import '../../../shared/theme/app_icons.dart';
import '../../../shared/theme/app_tokens.dart';
import '../../../shared/theme/app_typography.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/filter_chip_row.dart';
import '../../../shared/widgets/screen_header.dart';
import '../../../shared/widgets/status_pill.dart';
import 'models/alert_view.dart';

enum _AlertFilter {
  all('All'),
  unread('Unread');

  const _AlertFilter(this.label);

  final String label;
}

/// In-app alert centre.
///
/// Read state is written straight to the database, so it survives restarts
/// and stays consistent with the unread badge on the tab bar.
class AlertsScreen extends ConsumerStatefulWidget {
  const AlertsScreen({super.key});

  @override
  ConsumerState<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends ConsumerState<AlertsScreen> {
  _AlertFilter _filter = _AlertFilter.all;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final repository = ref.read(alertRepositoryProvider);
    final unreadCount = ref.watch(unreadAlertCountProvider).value ?? 0;
    final alerts = ref.watch(alertsProvider(_filter == _AlertFilter.unread));

    return ListView(
      padding: const EdgeInsets.only(bottom: Gap.xl),
      children: [
        ScreenHeader(
          title: 'Alerts',
          trailing: TextButton(
            onPressed: unreadCount == 0 ? null : repository.markAllRead,
            child: Text(
              'Mark all read',
              style: AppText.xs.copyWith(
                fontWeight: FontWeight.w600,
                color: unreadCount == 0
                    ? theme.colorScheme.onSurfaceVariant
                    : theme.colorScheme.primary,
              ),
            ),
          ),
        ),
        FilterChipRow<_AlertFilter>(
          options: _AlertFilter.values,
          selected: _filter,
          onSelected: (value) => setState(() => _filter = value),
          labelOf: (value) => value.label,
          badgeOf: (value) =>
              value == _AlertFilter.unread ? unreadCount.toString() : null,
        ),
        const SizedBox(height: Gap.md),
        AsyncView(
          value: alerts,
          builder: (visible) => Column(
            children: [
              if (visible.isEmpty)
                EmptyState(
                  icon: AppIcons.alerts,
                  title: _filter == _AlertFilter.unread
                      ? "You're all caught up"
                      : 'No alerts yet',
                  message: _filter == _AlertFilter.unread
                      ? 'Nothing unread.'
                      : 'Transactions, expiring packages and security notices '
                            'appear here once messages are received.',
                )
              else
                for (final alert in visible)
                  Padding(
                    padding: const EdgeInsets.only(
                      left: Gap.screen,
                      right: Gap.screen,
                      bottom: 10,
                    ),
                    child: _AlertCard(
                      alert: alert,
                      onTap: () => repository.setRead(alert.id, isRead: !alert.isRead),
                    ),
                  ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({required this.alert, required this.onTap});

  final AlertView alert;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.tokens;

    final (icon, foreground, background) = switch (alert.severity) {
      AlertSeverity.critical => (AppIcons.critical, tokens.danger, tokens.dangerSoft),
      AlertSeverity.warning => (AppIcons.warning, tokens.warning, tokens.warningSoft),
      AlertSeverity.info => (AppIcons.info, tokens.success, tokens.successSoft),
    };

    return Opacity(
      opacity: alert.isRead ? 0.7 : 1,
      child: AppCard(
        onTap: onTap,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconTile(icon: icon, foreground: foreground, background: background),
            const SizedBox(width: Gap.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          alert.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.sm.copyWith(
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                      if (!alert.isRead)
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.only(left: Gap.sm),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                    ],
                  ),
                  Text(
                    alert.body,
                    style: AppText.xs.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: Gap.xs),
                  Text(
                    '${alert.severity.label.toUpperCase()} · '
                    '${formatSmsDate(alert.createdAt)}',
                    style: AppText.micro.copyWith(
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
