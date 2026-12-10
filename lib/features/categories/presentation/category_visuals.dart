import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../shared/theme/app_tokens.dart';
import '../../../shared/theme/app_typography.dart';

/// Icons for categories, looked up by the key stored on the row.
///
/// A table rather than a stored code point: storing the icon itself would
/// freeze today's icon set into the database, and changing one later would
/// mean rewriting rows.
const Map<String, IconData> categoryIcons = {
  'food': Icons.restaurant_rounded,
  'transport': Icons.directions_bus_rounded,
  'airtime': Icons.signal_cellular_alt_rounded,
  'utilities': Icons.bolt_rounded,
  'rent': Icons.home_rounded,
  'family': Icons.favorite_rounded,
  'health': Icons.local_hospital_rounded,
  'education': Icons.school_rounded,
  'shopping': Icons.shopping_bag_rounded,
  'fees': Icons.receipt_long_rounded,
  'savings': Icons.savings_rounded,
  'salary': Icons.work_rounded,
  'transferIn': Icons.south_west_rounded,
  'other': Icons.category_rounded,
};

/// The icon set offered when the user makes a category of their own.
const List<String> selectableIconKeys = [
  'food', 'transport', 'airtime', 'utilities', 'rent', 'family',
  'health', 'education', 'shopping', 'fees', 'savings', 'other',
];

/// Colours offered alongside them. Chosen to stay legible on both themes.
const List<int> selectableColors = [
  0xFFE8743B, 0xFF3B82C4, 0xFF7C5CD6, 0xFF2AA198, 0xFF8A6D3B, 0xFFD6487E,
  0xFFCF4747, 0xFF4F7FD6, 0xFFB45FC9, 0xFF6B7A7B, 0xFF00986C, 0xFF8C9A9B,
];

IconData iconForCategory(String? iconKey) =>
    categoryIcons[iconKey] ?? Icons.category_rounded;

/// How much room a chip is given.
enum CategoryChipSize {
  /// Under a transaction row, where it is a label beside other text.
  label,

  /// In the picker, where it is the thing being tapped. Sized to the 44dp
  /// the hand actually needs: a chip built for a list row is a target the
  /// thumb misses, and a picker made of them is slower than typing.
  target,
}

/// A category as a coloured label.
///
/// Also renders the absence of one. An uncategorised transaction is not a
/// blank space: it is the thing the user has to act on for the month's
/// breakdown to mean anything, so it says so.
class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.category,
    this.onTap,
    this.size = CategoryChipSize.label,
  });

  final Category? category;
  final VoidCallback? onTap;
  final CategoryChipSize size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final known = category;

    final colour = known == null
        ? theme.colorScheme.onSurfaceVariant
        : Color(known.colorValue);
    final label = known?.name ?? 'Uncategorised';
    final icon = known == null
        ? Icons.help_outline_rounded
        : iconForCategory(known.iconKey);

    final isTarget = size == CategoryChipSize.target;

    return Material(
      color: colour.withValues(alpha: known == null ? 0.08 : 0.12),
      borderRadius: AppRadius.pill,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isTarget ? Gap.lg : Gap.sm,
            vertical: isTarget ? 12 : 4,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: isTarget ? 20 : 13, color: colour),
              SizedBox(width: isTarget ? Gap.sm : 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: (isTarget ? AppText.sm : AppText.xs).copyWith(
                    fontWeight: FontWeight.w600,
                    color: colour,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
