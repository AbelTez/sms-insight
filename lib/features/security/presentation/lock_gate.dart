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
  bool _wrong = false;
  bool _checking = false;

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_checking) return;
    setState(() => _checking = true);

    final ok = await ref.read(appLockRepositoryProvider).verify(_pin.text);
    if (!mounted) return;

    if (ok) {
      widget.onUnlocked();
      return;
    }
    setState(() {
      _wrong = true;
      _checking = false;
      _pin.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.tokens;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Gap.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    gradient: tokens.inkGradient,
                    borderRadius: AppRadius.feature,
                  ),
                  alignment: Alignment.center,
                  child: Icon(AppIcons.lock, size: 30, color: tokens.inkForeground),
                ),
                const SizedBox(height: Gap.xl),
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
                  textAlign: TextAlign.center,
                  // Rebuilds on every keystroke, not only when clearing an
                  // error. Without that the button's enabled state was
                  // decided by the previous build, so it stayed disabled
                  // however much was typed and the app could not be
                  // unlocked at all.
                  onChanged: (_) => setState(() => _wrong = false),
                  onSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    labelText: 'PIN',
                    errorText: _wrong ? 'That PIN is not right' : null,
                  ),
                ),
                const SizedBox(height: Gap.xl),
                PrimaryButton(
                  label: 'Unlock',
                  onPressed: _pin.text.isEmpty || _checking ? null : _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
