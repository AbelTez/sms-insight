import 'package:material_ui/material_ui.dart';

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
class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key, required this.alerts});

  final List<AlertView> alerts;

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  late List<AlertView> _alerts = List.of(widget.alerts);
  _AlertFilter _filter = _AlertFilter.all;

  int get _unreadCount => _alerts.where((alert) => !alert.isRead).length;

  void _toggleRead(AlertView alert) {
    setState(() {
      _alerts = [
        for (final item in _alerts)
          if (item.id == alert.id) item.copyWith(isRead: !item.isRead) else item,
      ];
    });
  }

  void _markAllRead() {
    setState(() {
      _alerts = [for (final item in _alerts) item.copyWith(isRead: true)];
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final visible = _filter == _AlertFilter.all
        ? _alerts
        : _alerts.where((alert) => !alert.isRead).toList();

    return ListView(
      padding: const EdgeInsets.only(bottom: Gap.xl),
      children: [
        ScreenHeader(
          title: 'Alerts',
          trailing: TextButton(
            onPressed: _unreadCount == 0 ? null : _markAllRead,
            child: Text(
              'Mark all read',
              style: AppText.xs.copyWith(
                fontWeight: FontWeight.w600,
                color: _unreadCount == 0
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
              value == _AlertFilter.unread ? _unreadCount.toString() : null,
        ),
        const SizedBox(height: Gap.md),
        if (visible.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Center(
              child: Text(
                "You're all caught up",
                style: AppText.sm.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
          )
        else
          for (final alert in visible)
            Padding(
              padding: const EdgeInsets.only(
                left: Gap.screen,
                right: Gap.screen,
                bottom: 10,
              ),
              child: _AlertCard(alert: alert, onTap: () => _toggleRead(alert)),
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
