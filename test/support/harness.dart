import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sms_insight/shared/theme/app_theme.dart';

/// Wraps a screen in the real app theme so widgets resolve the same tokens
/// they will at runtime, and in a scope so it can read providers.
///
/// No overrides: this is for screens whose providers sit behind a button the
/// test does not press, so nothing reaches a database. A test that needs one
/// builds its own [ProviderScope] with the overrides it wants.
Widget wrapScreen(Widget child) {
  return ProviderScope(
    child: MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(body: child),
    ),
  );
}

/// Phone-sized surface, tall enough that a whole screen lays out without the
/// test viewport clipping content a user would scroll to.
Future<void> usePhoneSurface(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(420, 1600));
  addTearDown(() => tester.binding.setSurfaceSize(null));
}


/// Advances a fixed number of frames instead of waiting for quiescence.
///
/// Screens backed by streams show a progress indicator until their first read
/// lands, and an indeterminate indicator schedules frames forever, so
/// `pumpAndSettle` would never return. Pumping a bounded number of frames
/// drains the microtasks the database stream needs and advances route
/// transitions without requiring the tree to go idle.
Future<void> pumpFrames(WidgetTester tester, {int frames = 12}) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}
