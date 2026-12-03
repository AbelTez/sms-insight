import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/state/app_providers.dart';
import '../../../core/formatting/formatters.dart';
import '../../ingestion/domain/sms_gateway.dart';
import '../../notifications/domain/notification_preferences.dart';
import '../data/data_management_repository.dart';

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
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({
    super.key,
    required this.onOpenMessages,
    required this.onOpenSources,
  });

  final VoidCallback onOpenMessages;
  final VoidCallback onOpenSources;

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  Future<void> _update(NotificationPreferences next) {
    return ref.read(preferencesRepositoryProvider).save(next);
  }

  /// Asks for one end of the quiet window.
  Future<void> _pickQuietHour(
    NotificationPreferences preferences, {
    required bool isStart,
  }) async {
    final current = isStart
        ? preferences.quietHoursStartMinute
        : preferences.quietHoursEndMinute;

    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
    );
    if (picked == null) return;

    final minutes = picked.hour * 60 + picked.minute;
    await _update(
      isStart
          ? preferences.copyWith(quietHoursStartMinute: minutes)
          : preferences.copyWith(quietHoursEndMinute: minutes),
    );
  }

  void _notYet(String what) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(what)));
  }

  /// Deletes everything, after stating exactly what will go.
  ///
  /// The counts are read first so the confirmation names real quantities
  /// instead of asking the user to approve an unknown.
  Future<void> _confirmClearAll() async {
    final repository = ref.read(dataManagementRepositoryProvider);
    final summary = await repository.summarise();
    if (!mounted) return;

    if (summary.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('There is nothing stored to delete.')),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear all local data?'),
        content: Text(_describe(summary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).tokens.danger,
            ),
            child: const Text('Delete everything'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    await repository.clearAllLocalData();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('All local data deleted.')),
    );
  }

  String _describe(StoredDataSummary summary) {
    final parts = <String>[
      '${summary.messageCount} message${summary.messageCount == 1 ? '' : 's'}',
      '${summary.transactionCount} transaction'
          '${summary.transactionCount == 1 ? '' : 's'}',
      '${summary.balanceCount} package reading'
          '${summary.balanceCount == 1 ? '' : 's'}',
      '${summary.alertCount} alert${summary.alertCount == 1 ? '' : 's'}',
    ];
    return 'This deletes ${parts.join(', ')}. It cannot be undone.';
  }

  /// Asks for the permission, then re-reads the capability so the row and
  /// any prompt elsewhere update together.
  Future<void> _requestReception() async {
    final result = await ref.read(smsGatewayProvider).requestPermission();
    // Asked together, because reading messages the user is never told about
    // is not what they turned this on for.
    if (result == IngestionCapability.active) {
      await ref.read(notificationServiceProvider).requestPermission();
    }
    ref.invalidate(ingestionCapabilityProvider);
    if (!mounted) return;
    if (result == IngestionCapability.active) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Messages will now be read as they arrive.')),
      );
    }
  }

  void _explainReception(IngestionCapability capability) {
    _notYet(switch (capability) {
      IngestionCapability.active =>
        'Messages from supported providers are read as they arrive.',
      IngestionCapability.permissionPermanentlyDenied =>
        'Permission was denied. Enable SMS access for SMS Insight in Android '
            'settings to build history.',
      IngestionCapability.unsupported =>
        'This device cannot hand messages to the app, so history stays empty.',
      IngestionCapability.permissionRequired => 'Permission is needed first.',
    });
  }

  String _receptionSubtitle(IngestionCapability capability) {
    return switch (capability) {
      IngestionCapability.active => 'On · verified provider addresses only',
      IngestionCapability.permissionRequired => 'Off · tap to allow',
      IngestionCapability.permissionPermanentlyDenied =>
        'Blocked in Android settings',
      IngestionCapability.unsupported => 'Not available on this device',
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.tokens;
    final capability = ref.watch(ingestionCapabilityProvider).value ??
        IngestionCapability.unsupported;
    final preferences =
        ref.watch(preferencesProvider).value ?? const NotificationPreferences();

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
              // No switch until there is a lock behind it: a control that
              // claims a protection the app does not provide is worse than
              // none at all.
              _SettingsRow(
                icon: AppIcons.lock,
                label: 'App lock',
                subtitle: 'Not set up yet',
                onTap: () => _notYet(
                  'Locking the app with a fingerprint or PIN is not built yet.',
                ),
                trailing: const _Chevron(),
              ),
              _SettingsRow(
                icon: AppIcons.hideAmounts,
                label: 'Hide amounts in notifications',
                subtitle: preferences.hideAmounts
                    ? 'Notifications say what happened, not how much'
                    : 'Notifications may show amounts and names',
                trailing: AppToggle(
                  value: preferences.hideAmounts,
                  onChanged: (value) =>
                      _update(preferences.copyWith(hideAmounts: value)),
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
                  value: preferences.transactionAlerts,
                  onChanged: (value) =>
                      _update(preferences.copyWith(transactionAlerts: value)),
                ),
              ),
              _SettingsRow(
                icon: AppIcons.packages,
                label: 'Package expiry reminders',
                trailing: AppToggle(
                  value: preferences.expiryReminders,
                  onChanged: (value) =>
                      _update(preferences.copyWith(expiryReminders: value)),
                ),
              ),
              _SettingsRow(
                icon: AppIcons.quietHours,
                label: 'Quiet hours',
                subtitle: preferences.quietHoursEnabled
                    ? '${formatMinuteOfDay(preferences.quietHoursStartMinute)} – '
                          '${formatMinuteOfDay(preferences.quietHoursEndMinute)}'
                    : 'Off',
                trailing: AppToggle(
                  value: preferences.quietHoursEnabled,
                  onChanged: (value) =>
                      _update(preferences.copyWith(quietHoursEnabled: value)),
                ),
              ),
              if (preferences.quietHoursEnabled) ...[
                _SettingsRow(
                  icon: AppIcons.quietHours,
                  label: 'Quiet from',
                  subtitle: formatMinuteOfDay(preferences.quietHoursStartMinute),
                  onTap: () => _pickQuietHour(preferences, isStart: true),
                  trailing: const _Chevron(),
                ),
                _SettingsRow(
                  icon: AppIcons.quietHours,
                  label: 'Quiet until',
                  subtitle: formatMinuteOfDay(preferences.quietHoursEndMinute),
                  onTap: () => _pickQuietHour(preferences, isStart: false),
                  trailing: const _Chevron(),
                ),
              ],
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
                label: 'Message sources',
                subtitle: 'Which senders count towards your history',
                onTap: widget.onOpenSources,
                trailing: const _Chevron(),
              ),
              _SettingsRow(
                icon: AppIcons.device,
                label: 'Message reception',
                subtitle: _receptionSubtitle(capability),
                onTap: capability == IngestionCapability.permissionRequired
                    ? _requestReception
                    : () => _explainReception(capability),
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
            onTap: _confirmClearAll,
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
