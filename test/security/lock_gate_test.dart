import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sms_insight/core/database/app_database.dart';
import 'package:sms_insight/core/state/app_providers.dart';
import 'package:sms_insight/features/security/data/app_lock_repository.dart';
import 'package:sms_insight/features/security/presentation/lock_gate.dart';

import '../support/harness.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.withExecutor(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<void> pumpGate(WidgetTester tester) async {
    await usePhoneSurface(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          home: const LockGate(child: Scaffold(body: Text('Dashboard'))),
        ),
      ),
    );
    await pumpFrames(tester);
  }

  FilledButton unlockButton(WidgetTester tester) =>
      tester.widget<FilledButton>(find.byType(FilledButton));

  testWidgets('shows the app straight through when no PIN is set', (tester) async {
    await pumpGate(tester);
    expect(find.text('Dashboard'), findsOneWidget);
  });

  testWidgets('covers the app when a PIN is set', (tester) async {
    await AppLockRepository(db).setPin('4821');
    await pumpGate(tester);

    expect(find.text('SMS Insight is locked'), findsOneWidget);
    expect(find.text('Dashboard'), findsNothing);
  });

  testWidgets('the unlock button is pressable before anything is typed', (
    tester,
  ) async {
    await AppLockRepository(db).setPin('4821');
    await pumpGate(tester);

    // It used to be disabled until a rebuild noticed that text had been
    // typed, and when that rebuild did not happen the app could not be
    // unlocked at all. Whether the button works no longer depends on a
    // rebuild having run.
    expect(unlockButton(tester).onPressed, isNotNull);

    await tester.enterText(find.byType(TextField), '4821');
    await pumpFrames(tester);

    expect(unlockButton(tester).onPressed, isNotNull);
  });

  testWidgets('an empty PIN is answered rather than ignored', (tester) async {
    await AppLockRepository(db).setPin('4821');
    await pumpGate(tester);

    await tester.tap(find.text('Unlock'));
    await pumpFrames(tester);

    expect(find.text('Enter your PIN'), findsOneWidget);
    expect(find.text('Dashboard'), findsNothing);
  });

  testWidgets('the right PIN opens the app', (tester) async {
    await AppLockRepository(db).setPin('4821');
    await pumpGate(tester);

    await tester.enterText(find.byType(TextField), '4821');
    await pumpFrames(tester);
    await tester.tap(find.text('Unlock'));
    await pumpFrames(tester);

    expect(find.text('Dashboard'), findsOneWidget);
  });

  testWidgets('the keyboard action unlocks too', (tester) async {
    await AppLockRepository(db).setPin('4821');
    await pumpGate(tester);

    await tester.enterText(find.byType(TextField), '4821');
    await pumpFrames(tester);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await pumpFrames(tester);

    expect(find.text('Dashboard'), findsOneWidget);
  });

  testWidgets('a wrong PIN says so and keeps the app covered', (tester) async {
    await AppLockRepository(db).setPin('4821');
    await pumpGate(tester);

    await tester.enterText(find.byType(TextField), '0000');
    await pumpFrames(tester);
    await tester.tap(find.text('Unlock'));
    await pumpFrames(tester);

    expect(find.text('That PIN is not right'), findsOneWidget);
    expect(find.text('Dashboard'), findsNothing);
  });

  testWidgets('typing again clears the error', (tester) async {
    await AppLockRepository(db).setPin('4821');
    await pumpGate(tester);

    await tester.tap(find.text('Unlock'));
    await pumpFrames(tester);
    expect(find.text('Enter your PIN'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '4');
    await pumpFrames(tester);

    expect(find.text('Enter your PIN'), findsNothing);
  });

  testWidgets('the button stays above the keyboard on a small screen', (
    tester,
  ) async {
    // A 360x640 phone with the keyboard taking 300dp of it. The field is
    // focused on arrival, so this is the state the user actually sees.
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.reset);

    await AppLockRepository(db).setPin('4821');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          home: const LockGate(child: Scaffold(body: Text('Dashboard'))),
        ),
      ),
    );
    await pumpFrames(tester);

    expect(find.text('SMS Insight is locked'), findsOneWidget);

    final bottom = tester.getBottomLeft(find.byType(FilledButton)).dy;
    expect(bottom, lessThanOrEqualTo(640 - 300));

    // And it still works from there.
    await tester.enterText(find.byType(TextField), '4821');
    await pumpFrames(tester);
    await tester.tap(find.text('Unlock'));
    await pumpFrames(tester);

    expect(find.text('Dashboard'), findsOneWidget);
  });

  testWidgets('a forgotten PIN can be escaped by starting over', (tester) async {
    await AppLockRepository(db).setPin('4821');
    await pumpGate(tester);

    await tester.tap(find.text('Forgotten your PIN?'));
    await pumpFrames(tester);
    await tester.tap(find.text('Erase and start over'));
    await pumpFrames(tester);
    await tester.tap(find.text('Erase'));
    await pumpFrames(tester);

    expect(find.text('Dashboard'), findsOneWidget);
    // The lock is gone with it, so the next launch does not ask for a PIN
    // that no longer exists.
    expect(await AppLockRepository(db).isEnabled(), isFalse);
  });

  testWidgets('backing out of the escape keeps the lock on', (tester) async {
    await AppLockRepository(db).setPin('4821');
    await pumpGate(tester);

    await tester.tap(find.text('Forgotten your PIN?'));
    await pumpFrames(tester);
    await tester.tap(find.text('Keep trying'));
    await pumpFrames(tester);

    expect(find.text('SMS Insight is locked'), findsOneWidget);
    expect(await AppLockRepository(db).isEnabled(), isTrue);
  });

  testWidgets('cancelling the second confirmation keeps the lock on', (
    tester,
  ) async {
    await AppLockRepository(db).setPin('4821');
    await pumpGate(tester);

    await tester.tap(find.text('Forgotten your PIN?'));
    await pumpFrames(tester);
    await tester.tap(find.text('Erase and start over'));
    await pumpFrames(tester);
    await tester.tap(find.text('Cancel'));
    await pumpFrames(tester);

    expect(find.text('SMS Insight is locked'), findsOneWidget);
    expect(await AppLockRepository(db).isEnabled(), isTrue);
  });
}
