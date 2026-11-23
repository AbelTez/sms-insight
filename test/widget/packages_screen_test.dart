import 'package:flutter_test/flutter_test.dart';
import 'package:sms_insight/features/packages/presentation/models/resource_view.dart';
import 'package:sms_insight/features/packages/presentation/packages_screen.dart';
import 'package:sms_insight/shared/widgets/progress_ring.dart';

import '../support/harness.dart';

void main() {
  final observedAt = DateTime(2026, 11, 23, 7, 30);

  testWidgets('shows the bundle size when one was reported', (tester) async {
    await usePhoneSurface(tester);
    await tester.pumpWidget(
      wrapScreen(
        PackagesScreen(
          resources: [
            ResourceView(
              id: 'r1',
              kind: ResourceKind.internet,
              remaining: 3.4,
              total: 12,
              unit: 'GB',
              observedAt: observedAt,
              expiresAt: observedAt.add(const Duration(days: 3)),
            ),
          ],
          onOpen: (_) {},
        ),
      ),
    );

    expect(find.text('of 12 GB · Internet'), findsOneWidget);
    final ring = tester.widget<ProgressRing>(find.byType(ProgressRing));
    expect(ring.fraction, closeTo(3.4 / 12, 0.0001));
  });

  testWidgets('says so, and draws no progress, when the bundle size is unknown', (
    tester,
  ) async {
    await usePhoneSurface(tester);
    await tester.pumpWidget(
      wrapScreen(
        PackagesScreen(
          resources: [
            ResourceView(
              id: 'r4',
              kind: ResourceKind.nightData,
              remaining: 0.6,
              unit: 'GB',
              observedAt: observedAt,
              expiresAt: observedAt.add(const Duration(hours: 22)),
            ),
          ],
          onOpen: (_) {},
        ),
      ),
    );

    expect(find.text('Night data · bundle size not reported'), findsOneWidget);
    final ring = tester.widget<ProgressRing>(find.byType(ProgressRing));
    expect(ring.fraction, isNull);
  });

  testWidgets('states that usage between reports is not tracked', (tester) async {
    await usePhoneSurface(tester);
    await tester.pumpWidget(wrapScreen(PackagesScreen(resources: const [], onOpen: (_) {})));

    expect(
      find.textContaining("Usage since then isn't tracked"),
      findsOneWidget,
    );
  });
}
