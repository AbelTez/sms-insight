import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Circular remaining-amount indicator.
///
/// [fraction] is null when the bundle size was never reported, in which case
/// only the track is drawn: the app does not know how much of the bundle is
/// left and must not imply that it does.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.fraction,
    this.size = 56,
    this.strokeWidth = 6,
    this.child,
  });

  final double? fraction;
  final double size;
  final double strokeWidth;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(
          fraction: fraction,
          strokeWidth: strokeWidth,
          trackColor: theme.colorScheme.surfaceContainerHighest,
          progressColor: theme.colorScheme.primary,
        ),
        child: child == null ? null : Center(child: child),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.fraction,
    required this.strokeWidth,
    required this.trackColor,
    required this.progressColor,
  });

  final double? fraction;
  final double strokeWidth;
  final Color trackColor;
  final Color progressColor;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = (size.shortestSide - strokeWidth) / 2;
    final center = Offset(size.width / 2, size.height / 2);

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = trackColor;
    canvas.drawCircle(center, radius, track);

    final value = fraction;
    if (value == null || value <= 0) return;

    final progress = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = progressColor;

    // Starts at twelve o'clock and sweeps clockwise.
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * value.clamp(0.0, 1.0),
      false,
      progress,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) {
    return old.fraction != fraction ||
        old.strokeWidth != strokeWidth ||
        old.trackColor != trackColor ||
        old.progressColor != progressColor;
  }
}

/// Flat remaining-amount bar, used by the home screen's package cards.
class ProgressBar extends StatelessWidget {
  const ProgressBar({super.key, required this.fraction});

  final double? fraction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(999)),
      child: SizedBox(
        height: 6,
        child: fraction == null
            ? ColoredBox(color: theme.colorScheme.surfaceContainerHighest)
            : LinearProgressIndicator(
                value: fraction!.clamp(0.0, 1.0),
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                color: theme.colorScheme.primary,
              ),
      ),
    );
  }
}
