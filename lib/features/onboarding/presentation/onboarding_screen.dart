import 'package:material_ui/material_ui.dart';

import '../../../shared/theme/app_icons.dart';
import '../../../shared/theme/app_tokens.dart';
import '../../../shared/theme/app_typography.dart';
import '../../../shared/widgets/app_buttons.dart';

/// What the app does, what it supports, where the data lives, and how
/// messages get in — in that order, before anything is asked of the user.
///
/// No permission is requested here. The MVP ingests messages the user pastes
/// or shares, so there is nothing to grant up front.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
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
    if (_index < _steps.length - 1) {
      setState(() => _index++);
    } else {
      widget.onDone();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.tokens;
    final step = _steps[_index];
    final isLast = _index == _steps.length - 1;

    return Padding(
      padding: const EdgeInsets.fromLTRB(Gap.xl, 40, Gap.xl, Gap.xl),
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
              TextButton(
                onPressed: widget.onDone,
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
          Expanded(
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
            label: 'Step ${_index + 1} of ${_steps.length}',
            child: Row(
              children: [
                for (var i = 0; i < _steps.length; i++)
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
          PrimaryButton(label: isLast ? 'Get started' : 'Continue', onPressed: _next),
          const SizedBox(height: Gap.md),
          Center(
            child: Text(
              'By continuing you accept the privacy policy',
              style: AppText.xs.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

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
