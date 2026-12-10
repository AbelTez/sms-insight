import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sms_insight/core/database/app_database.dart';
import 'package:sms_insight/features/alerts/data/alert_repository.dart';
import 'package:sms_insight/features/alerts/domain/alert_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sms_insight/features/alerts/presentation/alerts_screen.dart';

import '../support/harness.dart';

/// The alerts screen is an inbox: reading something takes it off the list.
void main() {
  late AppDatabase db;
  late AlertRepository alerts;

  setUp(() {
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    alerts = AlertRepository(db);
  });

  tearDown(() => db.close());

  Future<void> raise(String id, String title) {
    return db.into(db.alerts).insert(
      AlertsCompanion.insert(
        id: id,
        alertType: AlertType.expiry,
        title: title,
        description: 'Something happened.',
        priority: 2,
        createdAt: DateTime.utc(2026, 12, 3, 9),
      ),
    );
  }

  Future<void> pumpInbox(WidgetTester tester) async {
    await usePhoneSurface(tester);
    await tester.pumpWidget(wrapScreen(const AlertsScreen(), database: db));
    unmountAfterTest(tester);
    await pumpFrames(tester);
  }

  /// Read with a plain query: awaiting a database stream inside a widget
  /// test never completes, because the clock belongs to the test.
  Future<List<Alert>> stored() => db.select(db.alerts).get();

  Future<bool> isRead(String id) async {
    final row = await (db.select(db.alerts)..where((a) => a.id.equals(id)))
        .getSingle();
    return row.isRead;
  }

  testWidgets('unread alerts are listed', (tester) async {
    await raise('a', 'Package expiring');
    await pumpInbox(tester);

    expect(find.text('Package expiring'), findsOneWidget);
  });

  testWidgets('a read one is not listed at all', (tester) async {
    await raise('a', 'Package expiring');
    await alerts.setRead('a', isRead: true);
    await pumpInbox(tester);

    expect(find.text('Package expiring'), findsNothing);
    expect(find.text("You're all caught up"), findsOneWidget);
  });

  testWidgets('tapping one takes it off the list', (tester) async {
    await raise('a', 'Package expiring');
    await raise('b', 'Spending update');
    await pumpInbox(tester);

    await tester.tap(find.text('Package expiring'));
    await pumpFrames(tester);

    expect(find.text('Package expiring'), findsNothing);
    expect(find.text('Spending update'), findsOneWidget);
    expect(await isRead('a'), isTrue);
  });

  testWidgets('and offers to put it back', (tester) async {
    await raise('a', 'Package expiring');
    await pumpInbox(tester);

    await tester.tap(find.text('Package expiring'));
    await pumpFrames(tester);
    expect(find.text('Undo'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await pumpFrames(tester);

    // A mistaken tap removes something from a list; it should not be the
    // last word on it.
    expect(await isRead('a'), isFalse);
    expect(find.text('Package expiring'), findsOneWidget);
  });

  testWidgets('clear all empties the list', (tester) async {
    await raise('a', 'Package expiring');
    await raise('b', 'Spending update');
    await pumpInbox(tester);

    await tester.tap(find.text('Clear all'));
    await pumpFrames(tester);

    expect(find.text("You're all caught up"), findsOneWidget);
    expect(find.text('2 marked as read.'), findsOneWidget);
  });

  testWidgets('clearing all can be undone too', (tester) async {
    await raise('a', 'Package expiring');
    await raise('b', 'Spending update');
    await pumpInbox(tester);

    await tester.tap(find.text('Clear all'));
    await pumpFrames(tester);
    await tester.tap(find.text('Undo'));
    await pumpFrames(tester);

    expect(find.text('Package expiring'), findsOneWidget);
    expect(find.text('Spending update'), findsOneWidget);
  });

  testWidgets('undo restores only what that tap cleared', (tester) async {
    await raise('a', 'Package expiring');
    await raise('b', 'Spending update');
    // Read long before, and not part of this clear.
    await raise('c', 'Old news');
    await alerts.setRead('c', isRead: true);
    await pumpInbox(tester);

    await tester.tap(find.text('Clear all'));
    await pumpFrames(tester);
    await tester.tap(find.text('Undo'));
    await pumpFrames(tester);

    expect(await isRead('c'), isTrue);
    expect(find.text('Old news'), findsNothing);
  });

  testWidgets('reading an alert keeps its row', (tester) async {
    await raise('expiry:bundle:123', 'Package expiring');
    await pumpInbox(tester);

    await tester.tap(find.text('Package expiring'));
    await pumpFrames(tester);

    // Deleting it would let the next sweep raise the same warning again,
    // because that is how the sweeps avoid repeating themselves.
    expect(await stored(), hasLength(1));
  });

  testWidgets('clear all is unavailable when there is nothing to clear', (
    tester,
  ) async {
    await pumpInbox(tester);

    final button = tester.widget<TextButton>(
      find.ancestor(of: find.text('Clear all'), matching: find.byType(TextButton)),
    );
    expect(button.onPressed, isNull);
  });
}
