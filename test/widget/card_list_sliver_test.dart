import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sms_insight/shared/widgets/card_list_sliver.dart';

import '../support/harness.dart';

void main() {
  testWidgets('builds the rows on screen, not the whole list', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final built = <int>[];

    await tester.pumpWidget(
      wrapScreen(
        CustomScrollView(
          slivers: [
            CardListSliver(
              itemCount: 300,
              itemBuilder: (context, index) {
                built.add(index);
                return SizedBox(height: 80, child: Text('Row $index'));
              },
            ),
          ],
        ),
      ),
    );

    // Ten rows fit an 800dp viewport; a cache extent either side explains the
    // rest. What matters is that it is nothing like 300 — a column of tiles
    // would have built every one before the first frame.
    expect(built.length, lessThan(40));
    expect(built, contains(0));
    expect(built, isNot(contains(299)));
  });

  testWidgets('builds later rows as they are scrolled to', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      wrapScreen(
        CustomScrollView(
          slivers: [
            CardListSliver(
              itemCount: 300,
              itemBuilder: (context, index) =>
                  SizedBox(height: 80, child: Text('Row $index')),
            ),
          ],
        ),
      ),
    );

    expect(find.text('Row 200'), findsNothing);

    await tester.drag(find.text('Row 0'), const Offset(0, -16000));
    await tester.pump();

    expect(find.text('Row 200'), findsOneWidget);
  });

  testWidgets('an empty list occupies no space', (tester) async {
    await usePhoneSurface(tester);

    await tester.pumpWidget(
      wrapScreen(
        CustomScrollView(
          slivers: [
            CardListSliver(
              itemCount: 0,
              itemBuilder: (context, index) => const Text('unreachable'),
            ),
          ],
        ),
      ),
    );

    expect(find.text('unreachable'), findsNothing);
    // No card drawn either: an empty list must not leave a bordered strip.
    expect(find.byType(DecoratedSliver), findsNothing);
  });
}
