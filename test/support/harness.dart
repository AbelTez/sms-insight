import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sms_insight/shared/theme/app_theme.dart';

/// Wraps a screen in the real app theme so widgets resolve the same tokens
/// they will at runtime.
Widget wrapScreen(Widget child) {
  return MaterialApp(
    theme: AppTheme.light(),
    home: Scaffold(body: child),
  );
}

/// Phone-sized surface, tall enough that a whole screen lays out without the
/// test viewport clipping content a user would scroll to.
Future<void> usePhoneSurface(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(420, 1600));
  addTearDown(() => tester.binding.setSurfaceSize(null));
}
