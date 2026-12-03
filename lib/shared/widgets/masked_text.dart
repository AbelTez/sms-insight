import 'package:material_ui/material_ui.dart';

import '../theme/app_icons.dart';
import '../theme/app_typography.dart';

/// A number that stays covered until the user asks to see it.
///
/// Account and phone numbers identify people and accounts, and they are the
/// part of a screen someone else is most likely to be reading over a
/// shoulder. They are hidden by default and revealed per value rather than
/// all at once, so showing one does not expose the rest.
class MaskedText extends StatefulWidget {
  const MaskedText({
    super.key,
    required this.value,
    this.style,
    this.textAlign,
  });

  final String value;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  State<MaskedText> createState() => _MaskedTextState();
}

class _MaskedTextState extends State<MaskedText> {
  bool _revealed = false;

  @override
  void didUpdateWidget(MaskedText oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A new value is covered again: revealing one number is not consent to
    // reveal the next one that lands in the same place.
    if (oldWidget.value != widget.value) _revealed = false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = widget.style ?? AppText.sm;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            _revealed ? widget.value : _mask(widget.value),
            textAlign: widget.textAlign,
            style: style,
          ),
        ),
        const SizedBox(width: 4),
        Semantics(
          button: true,
          label: _revealed ? 'Hide number' : 'Show number',
          child: InkResponse(
            onTap: () => setState(() => _revealed = !_revealed),
            radius: 18,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Icon(
                _revealed ? AppIcons.conceal : AppIcons.reveal,
                size: 16,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Keeps the shape of the value without its content, so a short code still
  /// looks unlike an account number.
  static String _mask(String value) {
    final visible = value.replaceAll(RegExp(r'\s'), '').length.clamp(3, 8);
    return '•' * visible;
  }
}
