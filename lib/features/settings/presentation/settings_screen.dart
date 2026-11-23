import 'package:material_ui/material_ui.dart';

import '../../../shared/theme/app_icons.dart';
import '../../../shared/theme/app_tokens.dart';
import '../../../shared/theme/app_typography.dart';
import '../../../shared/widgets/app_buttons.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/screen_header.dart';
import '../../../shared/widgets/soft_banner.dart';

/// Settings.
///
/// The switches hold their state in the widget for now; they are bound to
/// stored preferences once persistence exists, and the rows that open their
/// own screens say so rather than silently doing nothing.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.onOpenMessages,
    required this.onClearData,
  });

  final VoidCallback onOpenMessages;
  final VoidCallback onClearData;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _appLock = true;
  bool _hideAmounts = true;
  bool _transactionAlerts = true;
  bool _expiryReminders = true;

  void _notYet(String what) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(what)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.tokens;

    return ListView(
      padding: const EdgeInsets.only(bottom: Gap.xl),
      children: [
        const ScreenHeader(title: 'Settings'),
        SoftBanner(
          icon: AppIcons.shieldCheck,
          iconColor: tokens.success,
          background: tokens.successSoft,
          title: 'All data stays on this phone',
          subtitle: 'No account · No cloud sync',
        ),
        const SectionTitle(title: 'Privacy & security'),
        AppCard.flush(
          margin: const EdgeInsets.symmetric(horizontal: Gap.screen),
          child: DividedColumn(
            children: [
              _SettingsRow(
                icon: AppIcons.lock,
                label: 'App lock',
                subtitle: 'Fingerprint or PIN',
                trailing: AppToggle(
                  value: _appLock,
                  onChanged: (value) => setState(() => _appLock = value),
                ),
              ),
              _SettingsRow(
                icon: AppIcons.hideAmounts,
                label: 'Hide amounts on lock screen',
                trailing: AppToggle(
                  value: _hideAmounts,
                  onChanged: (value) => setState(() => _hideAmounts = value),
                ),
              ),
            ],
          ),
        ),
        const SectionTitle(title: 'Notifications'),
        AppCard.flush(
          margin: const EdgeInsets.symmetric(horizontal: Gap.screen),
          child: DividedColumn(
            children: [
              _SettingsRow(
                icon: AppIcons.alerts,
                label: 'Transaction alerts',
                trailing: AppToggle(
                  value: _transactionAlerts,
                  onChanged: (value) => setState(() => _transactionAlerts = value),
                ),
              ),
              _SettingsRow(
                icon: AppIcons.packages,
                label: 'Package expiry reminders',
                trailing: AppToggle(
                  value: _expiryReminders,
                  onChanged: (value) => setState(() => _expiryReminders = value),
                ),
              ),
              _SettingsRow(
                icon: AppIcons.quietHours,
                label: 'Quiet hours',
                subtitle: '22:00 – 07:00',
                onTap: () => _notYet('Quiet hours arrive with notifications.'),
                trailing: const _Chevron(),
              ),
            ],
          ),
        ),
        const SectionTitle(title: 'Messages'),
        AppCard.flush(
          margin: const EdgeInsets.symmetric(horizontal: Gap.screen),
          child: DividedColumn(
            children: [
              _SettingsRow(
                icon: AppIcons.provider,
                label: 'Providers',
                subtitle: 'CBE, Telebirr, Ethio Telecom',
                onTap: () => _notYet('Per-provider settings are not built yet.'),
                trailing: const _Chevron(),
              ),
              _SettingsRow(
                icon: AppIcons.device,
                label: 'Import method',
                subtitle: 'Paste & share',
                onTap: () => _notYet(
                  'Paste and share-to-app are the only ingestion methods in this release.',
                ),
                trailing: const _Chevron(),
              ),
              _SettingsRow(
                icon: AppIcons.archive,
                label: 'Original messages',
                onTap: widget.onOpenMessages,
                trailing: const _Chevron(),
              ),
            ],
          ),
        ),
        const SectionTitle(title: 'Data'),
        AppCard.flush(
          margin: const EdgeInsets.symmetric(horizontal: Gap.screen),
          child: _SettingsRow(
            icon: AppIcons.delete,
            label: 'Clear all local data',
            isDestructive: true,
            onTap: widget.onClearData,
          ),
        ),
        const SizedBox(height: Gap.xl),
        Center(
          child: Text(
            'SMS Insight v1.0 · Privacy policy · Support',
            style: AppText.xs.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.label,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.isDestructive = false,
  });

  final IconData icon;
  final String label;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tone = isDestructive ? theme.tokens.danger : theme.colorScheme.primary;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Gap.lg, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 20, color: tone),
            const SizedBox(width: Gap.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: AppText.sm.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isDestructive ? theme.tokens.danger : theme.colorScheme.onSurface,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: AppText.xs.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

class _Chevron extends StatelessWidget {
  const _Chevron();

  @override
  Widget build(BuildContext context) {
    return Icon(
      AppIcons.forward,
      size: 18,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
  }
}
