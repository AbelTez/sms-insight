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

  testWidgets('typing enables the unlock button', (tester) async {
    await AppLockRepository(db).setPin('4821');
    await pumpGate(tester);

    // It used to stay disabled however much was typed, because the button's
    // state was decided by the previous build.
    var button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);

    await tester.enterText(find.byType(TextField), '4821');
    await pumpFrames(tester);

    button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNotNull);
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
}
