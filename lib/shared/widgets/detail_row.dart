import 'package:material_ui/material_ui.dart';

import '../theme/app_typography.dart';
import 'masked_text.dart';

/// Label-and-value row used by the transaction and resource detail screens.
class DetailRow extends StatelessWidget {
  const DetailRow({
    super.key,
    required this.label,
    required this.value,
    this.isStrong = false,
    this.isUnstated = false,
    this.isSensitive = false,
  });

  /// The field name.
  final String label;

  /// The value, already formatted.
  final String value;

  /// Emphasised, for a total.
  final bool isStrong;

  /// A number worth covering until asked for: an account or a phone.
  final bool isSensitive;

  /// True when the message never stated this field. Rendered in italic muted
  /// text so an absent value can never be mistaken for a real one.
  final bool isUnstated;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: AppText.sm.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Builder(
              builder: (context) {
                final style = AppText.number(
                  14,
                  weight: isStrong ? FontWeight.w700 : FontWeight.w500,
                  color: isUnstated
                      ? theme.colorScheme.onSurfaceVariant
                      : theme.colorScheme.onSurface,
                ).copyWith(fontStyle: isUnstated ? FontStyle.italic : FontStyle.normal);

                // Nothing to hide when the value was never stated.
                if (!isSensitive || isUnstated) {
                  return Text(value, textAlign: TextAlign.right, style: style);
                }
                return MaskedText(value: value, style: style, textAlign: TextAlign.right);
              },
            ),
          ),
        ],
      ),
    );
  }
}
