import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sms_insight/core/database/app_database.dart';
import 'package:sms_insight/core/state/app_providers.dart';
import 'package:sms_insight/shared/theme/app_theme.dart';

/// Wraps a screen in the real app theme so widgets resolve the same tokens
/// they will at runtime, and in a scope so it can read providers.
///
/// Pass [database] whenever the screen reads one while building. Without it
/// the scope builds the real on-device database, whose first call waits on a
/// platform channel no test binding answers — the test does not fail, it
/// hangs until something kills it.
///
/// Takes the database rather than a list of overrides because Riverpod does
/// not export the type of one, so a parameter cannot be declared for it.
Widget wrapScreen(Widget child, {AppDatabase? database}) {
  return ProviderScope(
    overrides: [
      if (database != null) appDatabaseProvider.overrideWithValue(database),
    ],
    child: MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(body: child),
    ),
  );
}

/// Takes the tree down before the test ends.
///
/// A screen that reads a drift stream holds a subscription for as long as it
/// is mounted, and the test framework waits on it: the run does not fail, it
/// stops. Unmounting cancels the subscription, and the extra zero-duration
/// pump lets the timer drift schedules on cancellation fire.
void unmountAfterTest(WidgetTester tester) {
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });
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
