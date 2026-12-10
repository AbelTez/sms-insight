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
  /// Asks for a PIN twice, so a typo does not lock the user out of their
  /// own records.
  /// Asks for the figure the user wants the month to stay under.
  ///
  /// Nothing is suggested. An app that proposes a number has guessed at
  /// somebody's income, their rent and their family, and will be wrong in a
  /// way that makes the whole feature feel like a lecture.
  Future<void> _setLimit(double? current) async {
    final chosen = await showDialog<double?>(
      context: context,
      builder: (context) => _LimitDialog(current: current),
    );
    // Null means the dialog was dismissed; clearing is its own result.
    if (chosen == null) return;

    await ref.read(budgetRepositoryProvider).setLimit(
      chosen.isNegative ? null : chosen,
    );
  }

  Future<void> _setPin() async {
    final pin = await showDialog<String>(
      context: context,
      builder: (context) => const _PinDialog(),
    );
    if (pin == null) return;

    await ref.read(appLockRepositoryProvider).setPin(pin);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('App lock is on.')),
    );
  }

  Future<void> _removePin() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Turn off the app lock?'),
        content: const Text(
          'Anyone who picks up your phone will be able to read your balances '
          'and messages.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep it on'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Turn off'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(appLockRepositoryProvider).clearPin();
  }

  Future<void> _pickTheme(ThemeMode current) async {
    final picked = await showDialog<ThemeMode>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Theme'),
        children: [
          for (final mode in ThemeMode.values)
            RadioGroup<ThemeMode>(
              groupValue: current,
              onChanged: (value) => Navigator.of(context).pop(value),
              child: RadioListTile<ThemeMode>(
                value: mode,
                title: Text(switch (mode) {
                  ThemeMode.system => 'Match the phone',
                  ThemeMode.light => 'Always light',
                  ThemeMode.dark => 'Always dark',
                }, style: AppText.sm),
              ),
            ),
        ],
      ),
    );
    if (picked == null) return;
    await ref.read(preferencesRepositoryProvider).setThemeMode(picked);
  }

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
    final lockEnabled = ref.watch(appLockEnabledProvider).value ?? false;
    final themeMode = ref.watch(themeModeProvider).value ?? ThemeMode.system;
    final limit = ref.watch(monthlyLimitProvider).value;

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
        const SectionTitle(title: 'Spending'),
        AppCard.flush(
          margin: const EdgeInsets.symmetric(horizontal: Gap.screen),
          child: _SettingsRow(
            icon: AppIcons.money,
            label: 'Monthly limit',
            subtitle: limit == null
                ? 'Not set · no warnings while the month runs down'
                : '${formatEtb(limit)} ETB · warned at half, four fifths '
                      'and all of it',
            onTap: () => _setLimit(limit),
            trailing: const _Chevron(),
          ),
        ),
        const SectionTitle(title: 'Appearance'),
        AppCard.flush(
          margin: const EdgeInsets.symmetric(horizontal: Gap.screen),
          child: _SettingsRow(
            icon: AppIcons.quietHours,
            label: 'Theme',
            subtitle: switch (themeMode) {
              ThemeMode.system => 'Match the phone',
              ThemeMode.light => 'Always light',
              ThemeMode.dark => 'Always dark',
            },
            onTap: () => _pickTheme(themeMode),
            trailing: const _Chevron(),
          ),
        ),
        const SectionTitle(title: 'Privacy & security'),
        AppCard.flush(
          margin: const EdgeInsets.symmetric(horizontal: Gap.screen),
          child: DividedColumn(
            children: [
              _SettingsRow(
                icon: AppIcons.lock,
                label: 'App lock',
                subtitle: lockEnabled
                    ? 'PIN required when you come back'
                    : 'Off · anyone with your phone can read this',
                trailing: AppToggle(
                  value: lockEnabled,
                  onChanged: (value) =>
                      value ? _setPin() : _removePin(),
                ),
              ),
              if (lockEnabled)
                _SettingsRow(
                  icon: AppIcons.lock,
                  label: 'Change PIN',
                  onTap: _setPin,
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


/// Collects a PIN and its confirmation.
class _PinDialog extends StatefulWidget {
  const _PinDialog();

  @override
  State<_PinDialog> createState() => _PinDialogState();
}

class _PinDialogState extends State<_PinDialog> {
  final TextEditingController _pin = TextEditingController();
  final TextEditingController _confirm = TextEditingController();

  static const int _minimumLength = 4;

  @override
  void dispose() {
    _pin.dispose();
    _confirm.dispose();
    super.dispose();
  }

  String? get _problem {
    if (_pin.text.length < _minimumLength) {
      return 'Use at least $_minimumLength digits';
    }
    if (_confirm.text.isNotEmpty && _confirm.text != _pin.text) {
      return 'The two do not match';
    }
    return null;
  }

  bool get _canSubmit =>
      _problem == null && _confirm.text == _pin.text && _pin.text.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Set a PIN'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _pin,
            autofocus: true,
            obscureText: true,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(labelText: 'PIN'),
          ),
          const SizedBox(height: Gap.md),
          TextField(
            controller: _confirm,
            obscureText: true,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'Repeat it',
              // Asked twice because a typo here locks the user out of their
              // own records, and there is no reset.
              errorText: _problem,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _canSubmit ? () => Navigator.of(context).pop(_pin.text) : null,
          child: const Text('Set PIN'),
        ),
      ],
    );
  }
}

/// Asks for a monthly limit, and offers to remove one that exists.
class _LimitDialog extends StatefulWidget {
  const _LimitDialog({required this.current});

  final double? current;

  @override
  State<_LimitDialog> createState() => _LimitDialogState();
}

class _LimitDialogState extends State<_LimitDialog> {
  late final TextEditingController _amount = TextEditingController(
    text: widget.current == null ? '' : widget.current!.round().toString(),
  );

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  double? get _parsed {
    // Thousands separators and spaces are what people actually type.
    final cleaned = _amount.text.replaceAll(RegExp(r'[,\s]'), '');
    final value = double.tryParse(cleaned);
    if (value == null || value <= 0) return null;
    return value;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: const Text('Monthly spending limit'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'What do you want to keep the month under? You will be told at '
            'half of it, at four fifths, and when it is gone — while there '
            'is still month left to do something about it.',
            style: AppText.xs.copyWith(
              height: 1.5,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.lg),
          TextField(
            controller: _amount,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Amount',
              suffixText: 'ETB',
            ),
          ),
        ],
      ),
      actions: [
        if (widget.current != null)
          TextButton(
            // A negative figure is impossible to type and is the signal to
            // clear, which keeps "dismissed" and "removed" as separate
            // answers rather than both arriving as null.
            onPressed: () => Navigator.of(context).pop(-1.0),
            child: const Text('Remove limit'),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed:
              _parsed == null ? null : () => Navigator.of(context).pop(_parsed),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
