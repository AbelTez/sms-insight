import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/state/app_providers.dart';

import '../../../shared/theme/app_icons.dart';
import '../../../shared/theme/app_tokens.dart';
import '../../../shared/theme/app_typography.dart';
import '../../../shared/widgets/app_buttons.dart';

/// What the app does, what it supports, where the data lives, and how
/// messages get in — in that order, before anything is asked of the user.
///
/// No permission is requested here. The MVP ingests messages the user pastes
/// or shares, so there is nothing to grant up front.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  bool get _onDetailsStep => _index == _steps.length;

  bool get _canFinish => _name.text.trim().isNotEmpty;

  /// Saving the profile is what completes onboarding: its presence is the
  /// record that this was done, so there is no flag to fall out of step.
  Future<void> _finish() async {
    if (!_canFinish || _saving) return;
    setState(() => _saving = true);

    try {
      await ref.read(userProfileRepositoryProvider).save(
        name: _name.text,
        primaryPhone: _phone.text,
      );
      // The router moves on by itself once the profile exists.
    } on Object {
      // Without this the button would stay disabled for good, leaving the
      // user stuck on the last step of onboarding with no way forward.
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save that. Please try again.')),
      );
    }
  }

  static const _steps = <_OnboardingStep>[
    _OnboardingStep(
      icon: AppIcons.onboardingIntro,
      title: 'Long SMS, made clear',
      body: 'SMS Insight turns bank, Telebirr and Ethio Telecom messages into '
          'short, searchable summaries.',
    ),
    _OnboardingStep(
      icon: AppIcons.provider,
      title: 'Supported providers',
      body: 'Transfers, payments, debits and balances from CBE and Telebirr. '
          'Data, voice and SMS packages from Ethio Telecom.',
      providers: ['CBE', 'Telebirr', 'Ethio Telecom'],
    ),
    _OnboardingStep(
      icon: AppIcons.lock,
      title: 'Stays on your phone',
      body: 'Everything is processed and stored on this device. No account, '
          'no cloud, no sharing.',
    ),
    _OnboardingStep(
      icon: AppIcons.paste,
      title: 'How messages get in',
      body: 'Your history and totals are built only from messages received '
          'from a verified provider address. You can paste a message to check '
          'what it says, but checked messages are never recorded.',
    ),
  ];

  int _index = 0;

  void _next() {
    if (_onDetailsStep) {
      _finish();
    } else {
      setState(() => _index++);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.tokens;
    final step = _onDetailsStep ? _detailsStep : _steps[_index];

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        // Keeps the fields and the button reachable once the keyboard is
        // up. A fixed column overflowed instead, clipping the bottom of the
        // screen: the name field could not be reached, so the button stayed
        // disabled and looked broken.
        padding: const EdgeInsets.fromLTRB(Gap.xl, 40, Gap.xl, Gap.xl),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight - 64),
          child: IntrinsicHeight(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
          Row(
            children: [
              Text(
                'SMS Insight',
                style: AppText.number(
                  12,
                  weight: FontWeight.w600,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              if (!_onDetailsStep)
                TextButton(
                  // Skips the explanations, not the details: the app needs a
                  // name before it can greet anyone.
                  onPressed: () => setState(() => _index = _steps.length),
                  child: Text(
                    'Skip',
                    style: AppText.xs.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
          Flexible(
            fit: FlexFit.loose,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    gradient: tokens.inkGradient,
                    borderRadius: AppRadius.feature,
                    boxShadow: tokens.cardShadow,
                  ),
                  alignment: Alignment.center,
                  child: Icon(step.icon, size: 36, color: tokens.inkForeground),
                ),
                const SizedBox(height: Gap.xl + Gap.sm),
                Text(
                  step.title,
                  style: AppText.display(30, height: 1.2, color: theme.colorScheme.onSurface),
                ),
                const SizedBox(height: Gap.md),
                Text(
                  step.body,
                  style: AppText.base.copyWith(
                    height: 1.6,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (_onDetailsStep) ...[
                  const SizedBox(height: Gap.xl),
                  TextField(
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Your name',
                      hintText: 'Abel',
                    ),
                  ),
                  const SizedBox(height: Gap.lg),
                  TextField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Your phone number (optional)',
                      hintText: '09xxxxxxxx',
                    ),
                  ),
                  const SizedBox(height: Gap.md),
                  Text(
                    'Your number lets the app tell a package you bought for '
                    'yourself from one you bought for someone else. Both stay '
                    'on this phone.',
                    style: AppText.xs.copyWith(
                      height: 1.5,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                if (step.providers != null) ...[
                  const SizedBox(height: Gap.xl),
                  Wrap(
                    spacing: Gap.sm,
                    runSpacing: Gap.sm,
                    children: [
                      for (final provider in step.providers!)
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: theme.colorScheme.secondary,
                            borderRadius: AppRadius.pill,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: Gap.md,
                              vertical: 6,
                            ),
                            child: Text(
                              provider,
                              style: AppText.xs.copyWith(
                                fontWeight: FontWeight.w600,
                                color: theme.colorScheme.onSecondary,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          Semantics(
            label: 'Step ${_index + 1} of ${_steps.length + 1}',
            child: Row(
              children: [
                for (var i = 0; i <= _steps.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: i == _index ? 32 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: i == _index ? theme.colorScheme.primary : tokens.border,
                        borderRadius: AppRadius.pill,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: Gap.xl),
          PrimaryButton(
            label: _onDetailsStep ? 'Get started' : 'Continue',
            onPressed: _onDetailsStep && (!_canFinish || _saving) ? null : _next,
          ),
          const SizedBox(height: Gap.md),
          Center(
            child: Text(
              // Says why the button is inactive instead of leaving the user
              // pressing a dead control.
              _onDetailsStep && !_canFinish
                  ? 'Enter your name to continue'
                  : 'By continuing you accept the privacy policy',
              textAlign: TextAlign.center,
              style: AppText.xs.copyWith(
                color: _onDetailsStep && !_canFinish
                    ? theme.tokens.warning
                    : theme.colorScheme.onSurfaceVariant,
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

/// The closing step, where the app asks who it is for.
const _detailsStep = _OnboardingStep(
  icon: AppIcons.shieldCheck,
  title: 'Who is this for?',
  body: 'So the app can greet you and recognise your own number in messages.',
);

class _OnboardingStep {
  const _OnboardingStep({
    required this.icon,
    required this.title,
    required this.body,
    this.providers,
  });

  final IconData icon;
  final String title;
  final String body;
  final List<String>? providers;
}
