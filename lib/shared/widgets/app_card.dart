import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

/// The design's card: 24dp corners, a hairline border, white surface and a
/// soft two-layer shadow.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Gap.lg),
    this.margin,
    this.onTap,
    this.borderRadius = AppRadius.card,
  });

  /// A card with no padding, for lists that draw their own row insets.
  const AppCard.flush({
    super.key,
    required this.child,
    this.margin,
    this.onTap,
    this.borderRadius = AppRadius.card,
  }) : padding = EdgeInsets.zero;

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.tokens;

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: borderRadius,
        border: Border.all(color: tokens.border),
        boxShadow: tokens.cardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Vertical list inside a card, separated by hairlines like the design's
/// `divide-y divide-border`.
class DividedColumn extends StatelessWidget {
  const DividedColumn({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();

    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) {
        rows.add(Divider(height: 1, thickness: 1, color: Theme.of(context).tokens.border));
      }
      rows.add(children[i]);
    }
    return Column(mainAxisSize: MainAxisSize.min, children: rows);
  }
}
