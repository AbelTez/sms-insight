import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';

/// Full-width 56dp primary action, as used by onboarding and the import flow.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: 56,
      width: double.infinity,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          disabledBackgroundColor: scheme.primary.withValues(alpha: 0.4),
          disabledForegroundColor: scheme.onPrimary.withValues(alpha: 0.7),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
          textStyle: AppText.base.copyWith(fontWeight: FontWeight.w700),
        ),
        child: Text(label),
      ),
    );
  }
}

/// Bordered secondary action with a leading icon, used for the home screen's
/// quick actions and the "view original SMS" control.
class OutlineAction extends StatelessWidget {
  const OutlineAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.dashedAccent = false,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  /// Renders in the primary colour, matching the design's dashed "Paste SMS"
  /// affordance.
  final bool dashedAccent;

  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = dashedAccent ? scheme.primary : scheme.onSurface;

    return Material(
      color: dashedAccent ? Colors.transparent : scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.card,
        side: BorderSide(
          color: dashedAccent ? scheme.primary.withValues(alpha: 0.4) : theme.tokens.border,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(icon, size: 18, color: dashedAccent ? scheme.primary : scheme.primary),
              const SizedBox(width: Gap.sm),
              Expanded(
                child: Text(
                  label,
                  style: AppText.sm.copyWith(fontWeight: FontWeight.w600, color: foreground),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ),
      ),
    );
  }
}

/// The design's pill switch.
class AppToggle extends StatelessWidget {
  const AppToggle({super.key, required this.value, required this.onChanged, this.semanticLabel});

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Switch(
      value: value,
      onChanged: onChanged,
      activeThumbColor: theme.colorScheme.surface,
      activeTrackColor: theme.colorScheme.primary,
      inactiveThumbColor: theme.colorScheme.surface,
      inactiveTrackColor: theme.tokens.border,
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}
