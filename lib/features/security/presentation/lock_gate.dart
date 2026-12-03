import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/state/app_providers.dart';
import '../../../shared/theme/app_icons.dart';
import '../../../shared/theme/app_tokens.dart';
import '../../../shared/theme/app_typography.dart';
import '../../../shared/widgets/app_buttons.dart';

/// Covers the app until the PIN is entered.
///
/// Placed inside the importer rather than around it, so messages keep
/// arriving and being recorded while the screen is locked. Locking is about
/// what someone holding the phone can read, not about pausing the app.
class LockGate extends ConsumerStatefulWidget {
  const LockGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<LockGate> createState() => _LockGateState();
}

class _LockGateState extends ConsumerState<LockGate> with WidgetsBindingObserver {
  bool _locked = false;
  DateTime? _leftAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _lockIfEnabled();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      _leftAt = DateTime.now();
      return;
    }
    if (state != AppLifecycleState.resumed) return;

    // A short absence does not re-prompt. Locking every time the user
    // glances at a notification would train them to resent the lock.
    final leftAt = _leftAt;
    _leftAt = null;
    if (leftAt == null) return;

    unawaited(() async {
      final grace = await ref.read(appLockRepositoryProvider).gracePeriod();
      if (DateTime.now().difference(leftAt) < grace) return;
      await _lockIfEnabled();
    }());
  }

  Future<void> _lockIfEnabled() async {
    final enabled = await ref.read(appLockRepositoryProvider).isEnabled();
    if (!mounted || !enabled) return;
    setState(() => _locked = true);
  }

  @override
  Widget build(BuildContext context) {
    if (!_locked) return widget.child;

    return _PinPrompt(
      onUnlocked: () => setState(() => _locked = false),
    );
  }
}

class _PinPrompt extends ConsumerStatefulWidget {
  const _PinPrompt({required this.onUnlocked});

  final VoidCallback onUnlocked;

  @override
  ConsumerState<_PinPrompt> createState() => _PinPromptState();
}

class _PinPromptState extends ConsumerState<_PinPrompt> {
  final TextEditingController _pin = TextEditingController();
  String? _error;
  bool _checking = false;

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_checking) return;

    // The field is read here rather than used to decide in advance whether
    // the button should work. It used to be disabled until a rebuild noticed
    // that something had been typed, and when that rebuild did not happen the
    // app could not be unlocked at all. Nothing about unlocking now depends on
    // a rebuild having run: the button is always pressable, and an empty field
    // is answered rather than ignored.
    final pin = _pin.text;
    if (pin.isEmpty) {
      setState(() => _error = 'Enter your PIN');
      return;
    }

    setState(() {
      _checking = true;
      _error = null;
    });

    try {
      final ok = await ref.read(appLockRepositoryProvider).verify(pin);
      if (!mounted) return;

      if (ok) {
        widget.onUnlocked();
        return;
      }
      setState(() {
        _error = 'That PIN is not right';
        _checking = false;
        _pin.clear();
      });
    } catch (error) {
      // Without this, a failed read left the screen mid-check for good: the
      // button stayed disabled, no message appeared, and the only way into the
      // app was to reinstall it.
      if (!mounted) return;
      setState(() {
        _error = 'Could not check your PIN. $error';
        _checking = false;
      });
    }
  }

  /// There is no way to recover a forgotten PIN, so the screen says so and
  /// offers the only honest alternative.
  ///
  /// Only a salted hash is stored, by design: the PIN cannot be read back or
  /// sent to anyone. That leaves starting over, which is what reinstalling the
  /// app would do anyway — this way the user is told, rather than left tapping
  /// a screen that will never open.
  Future<void> _forgotten() async {
    final erase = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Forgotten PIN'),
        content: const Text(
          'Your PIN is not stored, only a scrambled form of it, so it cannot '
          'be recovered or shown to you.\n\n'
          'You can start over: this removes the lock and erases the messages, '
          'transactions and balances stored on this phone. The SMS in your '
          'inbox are not touched, so what is still there can be read again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep trying'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Erase and start over'),
          ),
        ],
      ),
    );
    if (erase != true || !mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Erase stored data?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Erase'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await ref.read(dataManagementRepositoryProvider).clearAllLocalData();
    await ref.read(appLockRepositoryProvider).clearPin();
    if (!mounted) return;
    widget.onUnlocked();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.tokens;

    // The field is focused on arrival, so the keyboard covers the lower half
    // of the screen almost immediately. On a small phone that is enough to
    // push the button below the fold, where it looks like it is missing or
    // refusing to be tapped. The decoration gives up its space first.
    final keyboardUp = MediaQuery.viewInsetsOf(context).bottom > 0;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Gap.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!keyboardUp) ...[
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      gradient: tokens.inkGradient,
                      borderRadius: AppRadius.feature,
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      AppIcons.lock,
                      size: 30,
                      color: tokens.inkForeground,
                    ),
                  ),
                  const SizedBox(height: Gap.xl),
                ],
                Text(
                  'SMS Insight is locked',
                  style: AppText.display(22, color: theme.colorScheme.onSurface),
                ),
                const SizedBox(height: Gap.sm),
                Text(
                  'Enter your PIN to see your messages and balances.',
                  textAlign: TextAlign.center,
                  style: AppText.sm.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: Gap.xl),
                TextField(
                  controller: _pin,
                  autofocus: true,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  textAlign: TextAlign.center,
                  enabled: !_checking,
                  onChanged: (_) {
                    if (_error == null) return;
                    setState(() => _error = null);
                  },
                  onSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    labelText: 'PIN',
                    errorText: _error,
                  ),
                ),
                const SizedBox(height: Gap.xl),
                PrimaryButton(
                  label: _checking ? 'Checking…' : 'Unlock',
                  onPressed: _checking ? null : _submit,
                ),
                const SizedBox(height: Gap.sm),
                TextButton(
                  onPressed: _checking ? null : _forgotten,
                  child: Text(
                    'Forgotten your PIN?',
                    style: AppText.sm.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
