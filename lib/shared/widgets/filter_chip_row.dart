import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';

/// Horizontally scrolling single-select chips, as used by the transactions,
/// alerts and messages lists.
class FilterChipRow<T> extends StatelessWidget {
  const FilterChipRow({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    required this.labelOf,
    this.badgeOf,
    this.padding = const EdgeInsets.symmetric(horizontal: Gap.screen),
  });

  final List<T> options;
  final T selected;
  final ValueChanged<T> onSelected;
  final String Function(T option) labelOf;

  /// Optional trailing count, e.g. the design's "Unread · 2".
  final String? Function(T option)? badgeOf;

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        children: [
          for (final option in options) ...[
            _Chip(
              label: labelOf(option),
              badge: badgeOf?.call(option),
              isSelected: option == selected,
              onTap: () => onSelected(option),
              theme: theme,
            ),
            if (option != options.last) const SizedBox(width: Gap.sm),
          ],
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.badge,
    required this.isSelected,
    required this.onTap,
    required this.theme,
  });

  final String label;
  final String? badge;
  final bool isSelected;
  final VoidCallback onTap;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final scheme = theme.colorScheme;
    final text = badge == null ? label : '$label · $badge';

    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: isSelected ? scheme.primary : scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.pill,
          side: BorderSide(color: isSelected ? scheme.primary : theme.tokens.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            child: Text(
              text,
              style: AppText.xs.copyWith(
                fontWeight: FontWeight.w600,
                color: isSelected ? scheme.onPrimary : scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
