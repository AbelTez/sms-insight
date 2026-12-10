import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/state/app_providers.dart';
import '../../../shared/widgets/async_view.dart';

import '../../../core/formatting/formatters.dart';
import '../../../shared/theme/app_icons.dart';
import '../../../shared/theme/app_tokens.dart';
import '../../../shared/theme/app_typography.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/screen_header.dart';
import '../../../shared/widgets/status_pill.dart';
import 'models/alert_view.dart';

/// In-app alert centre.
///
/// An inbox rather than a log: reading an alert takes it off the list. What
/// is left is what still needs attention, which is the only reason to open
/// this screen, and it means the badge on the tab is exactly the length of
/// what is shown here.
///
/// The rows themselves are kept. The sweeps that raise expiry and budget
/// warnings avoid repeating themselves by checking for an alert with the
/// same id, so deleting a read one would bring the same warning back on the
/// next launch, and the next.
///
/// Read state is written straight to the database, so it survives restarts.
class AlertsScreen extends ConsumerStatefulWidget {
  const AlertsScreen({super.key});

  @override
  ConsumerState<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends ConsumerState<AlertsScreen> {
  /// Marks one alert read, and offers to put it back.
  ///
  /// Reading an alert removes it from the list, so a mistaken tap loses
  /// something. Undo costs one line and makes the gesture safe to use.
  Future<void> _dismiss(String id) async {
    final messenger = ScaffoldMessenger.of(context);
    final repository = ref.read(alertRepositoryProvider);
    await repository.setRead(id, isRead: true);

    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: const Text('Marked as read.'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => repository.restoreUnread([id]),
        ),
      ),
    );
  }

  Future<void> _dismissAll() async {
    final messenger = ScaffoldMessenger.of(context);
    final repository = ref.read(alertRepositoryProvider);
    final cleared = await repository.markAllRead();
    if (cleared.isEmpty) return;

    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          cleared.length == 1
              ? 'Marked as read.'
              : '${cleared.length} marked as read.',
        ),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => repository.restoreUnread(cleared),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final unreadCount = ref.watch(unreadAlertCountProvider).value ?? 0;
    // Unread only: this is a list of what still needs attention.
    final alerts = ref.watch(alertsProvider(true));

    return ListView(
      padding: const EdgeInsets.only(bottom: Gap.xl),
      children: [
        ScreenHeader(
          title: 'Alerts',
          trailing: TextButton(
            onPressed: unreadCount == 0 ? null : _dismissAll,
            child: Text(
              'Clear all',
              style: AppText.xs.copyWith(
                fontWeight: FontWeight.w600,
                color: unreadCount == 0
                    ? theme.colorScheme.onSurfaceVariant
                    : theme.colorScheme.primary,
              ),
            ),
          ),
        ),
        const SizedBox(height: Gap.sm),
        AsyncView(
          value: alerts,
          builder: (visible) => Column(
            children: [
              if (visible.isEmpty)
                const EmptyState(
                  icon: AppIcons.alerts,
                  title: "You're all caught up",
                  message:
                      'Transactions, expiring packages, spending '
                      'warnings and security notices appear here. Reading '
                      'one takes it off the list.',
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
                      onTap: () => _dismiss(alert.id),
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
      AlertSeverity.critical => (
        AppIcons.critical,
        tokens.danger,
        tokens.dangerSoft,
      ),
      AlertSeverity.warning => (
        AppIcons.warning,
        tokens.warning,
        tokens.warningSoft,
      ),
      AlertSeverity.info => (AppIcons.info, tokens.success, tokens.successSoft),
    };

    return AppCard(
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
                Text(
                  alert.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.sm.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                Text(
                  alert.body,
                  style: AppText.xs.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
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
    );
  }
}
