import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sms_insight/core/database/app_database.dart';
import 'package:sms_insight/features/alerts/data/alert_repository.dart';
import 'package:sms_insight/features/notifications/domain/generate_expiry_alerts_use_case.dart';
import 'package:sms_insight/features/packages/data/package_repository.dart';
import 'package:sms_insight/features/packages/domain/package_model.dart';
import 'package:sms_insight/features/parsing/domain/message_source.dart';
import 'package:sms_insight/features/parsing/domain/parser_result.dart';
import 'package:sms_insight/features/parsing/domain/provider_directory.dart';

void main() {
  late AppDatabase db;
  late PackageRepository packages;

  /// Fixed so the test does not depend on the day it runs.
  final now = DateTime.utc(2026, 12, 4, 10);

  setUp(() {
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    packages = PackageRepository(db);
  });

  tearDown(() => db.close());

  /// One balance reading, written directly: this is about expiry, not parsing.
  Future<void> addReading({
    required String id,
    required double remaining,
    required DateTime? expiresAt,
    String unit = 'GB',
    ResourceType type = ResourceType.data,
  }) async {
    await db
        .into(db.messages)
        .insert(
          MessagesCompanion.insert(
            id: 'm-$id',
            body: 'Your remaining balance is $remaining $unit.',
            receivedAt: now.subtract(const Duration(days: 7)),
            provider: ProviderType.ethioTelecom,
            category: MessageCategory.telecom,
            messageType: MessageType.packageBalance,
            processingStatus: ParseStatus.parsed,
            source: MessageSource.automaticReceiver,
            providerConfidence: ProviderConfidence.verifiedSender,
            fingerprint: 'fp-$id',
            createdAt: now.subtract(const Duration(days: 7)),
          ),
        );
    await db
        .into(db.packageBalances)
        .insert(
          PackageBalancesCompanion.insert(
            id: id,
            messageId: 'm-$id',
            resourceType: type,
            remainingThousandths: (remaining * 1000).round(),
            unit: unit,
            observedAt: now.subtract(const Duration(days: 7)),
            expiresAt: Value(expiresAt),
            createdAt: now.subtract(const Duration(days: 7)),
          ),
        );
  }

  group('what the screens show', () {
    test('a lapsed bundle is not listed', () async {
      await addReading(
        id: 'lapsed',
        remaining: 2.5,
        expiresAt: now.subtract(const Duration(days: 1)),
      );

      final page = await packages.watchResources(now: now).first;

      expect(page.resources, isEmpty);
    });

    test('a bundle still valid is listed', () async {
      await addReading(
        id: 'live',
        remaining: 3.4,
        expiresAt: now.add(const Duration(days: 2)),
      );

      final page = await packages.watchResources(now: now).first;

      expect(page.resources, hasLength(1));
      expect(page.resources.single.remaining, 3.4);
    });

    test('a bundle with no stated expiry survives', () async {
      await addReading(id: 'undated', remaining: 1.2, expiresAt: null);

      final page = await packages.watchResources(now: now).first;

      expect(page.resources, hasLength(1));
    });

    test('a lapsed bundle does not hide a live one', () async {
      await addReading(
        id: 'lapsed',
        remaining: 2.5,
        expiresAt: now.subtract(const Duration(days: 1)),
      );
      await addReading(
        id: 'live',
        remaining: 87,
        unit: 'MIN',
        type: ResourceType.voice,
        expiresAt: now.add(const Duration(days: 5)),
      );

      final page = await packages.watchResources(now: now).first;

      expect(page.resources, hasLength(1));
      expect(page.resources.single.unit, 'MIN');
    });

    test('the expiry alerts can still see what lapsed', () async {
      await addReading(
        id: 'lapsed',
        remaining: 2.5,
        expiresAt: now.subtract(const Duration(days: 1)),
      );

      final page = await packages
          .watchResources(includeExpired: true, now: now)
          .first;

      expect(page.resources, hasLength(1));
    });
  });

  group('the sweep', () {
    test('deletes the readings that have lapsed', () async {
      await addReading(
        id: 'lapsed',
        remaining: 2.5,
        expiresAt: now.subtract(const Duration(days: 1)),
      );

      final deleted = await packages.purgeExpired(now: now);

      expect(deleted, 1);
      expect(await db.select(db.packageBalances).get(), isEmpty);
    });

    test('leaves the ones still valid, and the undated', () async {
      await addReading(
        id: 'live',
        remaining: 3.4,
        expiresAt: now.add(const Duration(days: 2)),
      );
      await addReading(id: 'undated', remaining: 1.2, expiresAt: null);

      final deleted = await packages.purgeExpired(now: now);

      expect(deleted, 0);
      expect(await db.select(db.packageBalances).get(), hasLength(2));
    });

    test('keeps the original message, which is what the provider said', () async {
      await addReading(
        id: 'lapsed',
        remaining: 2.5,
        expiresAt: now.subtract(const Duration(days: 1)),
      );

      await packages.purgeExpired(now: now);

      expect(await db.select(db.messages).get(), hasLength(1));
    });

    test('removes the bundle row along with its readings', () async {
      await db
          .into(db.packageInstances)
          .insert(
            PackageInstancesCompanion.insert(
              id: 'bundle',
              provider: ProviderType.ethioTelecom,
              packageName: const Value('Weekly 2GB'),
              expiresAt: Value(now.subtract(const Duration(days: 1))),
              status: PackageStatus.active,
              createdAt: now.subtract(const Duration(days: 7)),
            ),
          );

      await packages.purgeExpired(now: now);

      expect(await db.select(db.packageInstances).get(), isEmpty);
    });

    test('is safe to run when there is nothing to remove', () async {
      expect(await packages.purgeExpired(now: now), 0);
    });
  });

  test('a lapse is announced before it is swept away', () async {
    await addReading(
      id: 'lapsed',
      remaining: 2.5,
      expiresAt: now.subtract(const Duration(days: 1)),
    );

    // The order the app runs them in: announce, then remove.
    final raised = await GenerateExpiryAlertsUseCase(
      packages: packages,
      alerts: AlertRepository(db),
    )(now: now);
    await packages.purgeExpired(now: now);

    expect(raised, greaterThan(0));
    final alerts = await db.select(db.alerts).get();
    expect(alerts.map((row) => row.title), contains(contains('expired')));
    // And the alert outlives the reading it came from.
    expect(await db.select(db.packageBalances).get(), isEmpty);
  });
}
