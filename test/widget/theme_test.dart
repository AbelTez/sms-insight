import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sms_insight/shared/theme/app_theme.dart';
import 'package:sms_insight/shared/theme/app_tokens.dart';

void main() {
  /// Rough WCAG relative luminance, enough to tell a readable pairing from
  /// an unreadable one.
  double luminance(Color colour) => colour.computeLuminance();

  double contrast(Color a, Color b) {
    final first = luminance(a) + 0.05;
    final second = luminance(b) + 0.05;
    return first > second ? first / second : second / first;
  }

  group('dark theme', () {
    final dark = AppTheme.dark();

    test('every semantic token is defined, not inherited from light', () {
      final tokens = dark.tokens;
      final light = AppTheme.light().tokens;

      // The reference design's dark block dropped these, which is why the
      // palette is derived rather than copied.
      expect(tokens.success, isNot(light.success));
      expect(tokens.warning, isNot(light.warning));
      expect(tokens.danger, isNot(light.danger));
      expect(tokens.ink, isNot(light.ink));
    });

    test('text is readable on its own background', () {
      expect(
        contrast(dark.colorScheme.onSurface, dark.colorScheme.surface),
        greaterThan(4.5),
      );
      expect(
        contrast(dark.colorScheme.onSurface, dark.scaffoldBackgroundColor),
        greaterThan(4.5),
      );
    });

    test('muted text stays legible rather than merely dim', () {
      expect(
        contrast(dark.colorScheme.onSurfaceVariant, dark.colorScheme.surface),
        greaterThan(3.0),
      );
    });

    test('the brand colour reads on a dark ground', () {
      // The design inverted this to near-white, losing the brand entirely.
      expect(
        contrast(dark.colorScheme.primary, dark.scaffoldBackgroundColor),
        greaterThan(4.5),
      );
      expect(
        contrast(dark.colorScheme.primary, dark.colorScheme.onPrimary),
        greaterThan(4.5),
      );
    });

    test('semantic colours are distinguishable from the surface', () {
      final tokens = dark.tokens;
      for (final pair in [
        (tokens.success, 'success'),
        (tokens.warning, 'warning'),
        (tokens.danger, 'danger'),
      ]) {
        expect(
          contrast(pair.$1, dark.colorScheme.surface),
          greaterThan(3.0),
          reason: pair.$2,
        );
      }
    });

    test('soft fills stay behind their own foreground', () {
      final tokens = dark.tokens;
      expect(contrast(tokens.success, tokens.successSoft), greaterThan(3.0));
      expect(contrast(tokens.warning, tokens.warningSoft), greaterThan(3.0));
      expect(contrast(tokens.danger, tokens.dangerSoft), greaterThan(3.0));
    });

    test('cards sit above the background rather than merging with it', () {
      expect(dark.colorScheme.surface, isNot(dark.scaffoldBackgroundColor));
    });
  });

  group('light theme', () {
    final light = AppTheme.light();

    test('is still readable, unchanged by the dark work', () {
      expect(
        contrast(light.colorScheme.onSurface, light.colorScheme.surface),
        greaterThan(4.5),
      );
      expect(
        contrast(light.colorScheme.primary, light.colorScheme.onPrimary),
        greaterThan(4.5),
      );
    });
  });
}
