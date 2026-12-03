import 'package:drift/drift.dart' as drift;

import '../../../core/database/app_database.dart';
import '../../../core/formatting/formatters.dart';
import '../domain/package_model.dart';
import '../presentation/models/resource_view.dart';

/// Resources for the UI, plus any readings that could not be presented.
class ResourcePage {
  const ResourcePage({required this.resources, this.unclassifiedCount = 0});

  final List<ResourceView> resources;
  final int unclassifiedCount;
}

/// Reads telecom resources for the UI.
class PackageRepository {
  PackageRepository(this._db);

  /// How many readings are considered when building the resource list.
  static const int maxReadings = 400;

  final AppDatabase _db;

  /// One entry per bundle, carrying its latest reading and the readings before
  /// it.
  ///
  /// Readings are grouped by their bundle where one is known, and otherwise by
  /// resource type, unit and expiry together. Grouping on type alone would
  /// merge two bundles of the same kind that expire on different days, which
  /// is exactly the mistake the doc warns against: a balance message can
  /// describe several bundles at once.
  /// Lapsed bundles are left out unless asked for. What a provider said was
  /// valid until last Tuesday is not a balance the user holds, and a list
  /// that keeps them turns into a graveyard the live figures have to be
  /// found in. They are still readable by the expiry alerts, which have to
  /// see a bundle lapse in order to say so, and the sweep that deletes them
  /// runs straight after.
  Stream<ResourcePage> watchResources({
    bool includeExpired = false,
    DateTime? now,
  }) {
    final query = _db.select(_db.packageBalances).join([
      drift.innerJoin(
        _db.messages,
        _db.messages.id.equalsExp(_db.packageBalances.messageId),
      ),
      drift.leftOuterJoin(
        _db.packageInstances,
        _db.packageInstances.id.equalsExp(_db.packageBalances.packageInstanceId),
      ),
    ])
      ..orderBy([drift.OrderingTerm.desc(_db.packageBalances.observedAt)])
      // The newest readings are the ones shown; older ones only lengthen a
      // history nobody scrolls to the end of.
      ..limit(maxReadings);

    return query.watch().map((rows) {
      // Read per emission rather than when the stream was built, so a bundle
      // that lapses while the app is open is judged against the clock now.
      final at = now ?? DateTime.now();
      final groups = <String, List<_Reading>>{};
      var unclassified = 0;

      for (final row in rows) {
        final balance = row.readTable(_db.packageBalances);
        final message = row.readTable(_db.messages);
        final instance = row.readTableOrNull(_db.packageInstances);

        final kind = _kindFor(balance.resourceType);
        if (kind == null) {
          unclassified++;
          continue;
        }

        final key = balance.packageInstanceId ??
            '${balance.resourceType.name}|${balance.unit}|'
                '${balance.expiresAt?.millisecondsSinceEpoch}';

        groups
            .putIfAbsent(key, () => <_Reading>[])
            .add(_Reading(balance: balance, instance: instance, body: message.body));
      }

      final resources = <ResourceView>[];
      for (final entry in groups.entries) {
        // Rows arrive newest first, so the first reading is the current one.
        final readings = entry.value;
        final latest = readings.first;
        final expiresAt = latest.balance.expiresAt;
        if (!includeExpired &&
            expiresAt != null &&
            hasExpired(expiresAt, now: at)) {
          continue;
        }
        final kind = _kindFor(latest.balance.resourceType)!;
        final total = latest.instance?.initialAmountThousandths;

        resources.add(
          ResourceView(
            id: entry.key,
            kind: kind,
            remaining: _fromThousandths(latest.balance.remainingThousandths),
            unit: latest.balance.unit,
            observedAt: latest.balance.observedAt,
            name: latest.instance?.packageName,
            total: total == null ? null : _fromThousandths(total),
            expiresAt: latest.balance.expiresAt,
            sourceSms: latest.body,
            history: [
              for (final reading in readings)
                ResourceObservation(
                  observedAt: reading.balance.observedAt,
                  remaining: _fromThousandths(reading.balance.remainingThousandths),
                ),
            ],
          ),
        );
      }

      // Soonest expiry first, because that is what needs attention; bundles
      // with no stated expiry sort last.
      resources.sort((a, b) {
        final aExpiry = a.expiresAt;
        final bExpiry = b.expiresAt;
        if (aExpiry == null && bExpiry == null) return 0;
        if (aExpiry == null) return 1;
        if (bExpiry == null) return -1;
        return aExpiry.compareTo(bExpiry);
      });

      return ResourcePage(resources: resources, unclassifiedCount: unclassified);
    });
  }

  /// Deletes the readings and bundles whose validity has passed.
  ///
  /// Housekeeping, not censorship: the original SMS stays in the archive, so
  /// what the provider actually said is still there to read. What goes is the
  /// derived figure, which is the part that was only ever true until its
  /// expiry date.
  ///
  /// Readings with no stated expiry are never touched. SQL comparisons
  /// against NULL are not true, so they are excluded by the condition itself
  /// rather than by a second rule that could drift from it.
  Future<int> purgeExpired({DateTime? now}) {
    final cutoff = (now ?? DateTime.now()).toUtc().millisecondsSinceEpoch;

    return _db.transaction(() async {
      final readings = await (_db.delete(_db.packageBalances)
            ..where((row) => row.expiresAt.isSmallerOrEqualValue(cutoff)))
          .go();

      // After the readings, because a bundle row left behind would keep
      // showing a name and a size for something that no longer exists.
      await (_db.delete(_db.packageInstances)
            ..where((row) => row.expiresAt.isSmallerOrEqualValue(cutoff)))
          .go();

      return readings;
    });
  }

  static ResourceKind? _kindFor(ResourceType type) {
    return switch (type) {
      ResourceType.data => ResourceKind.internet,
      ResourceType.voice => ResourceKind.voice,
      ResourceType.sms => ResourceKind.sms,
      ResourceType.nightData => ResourceKind.nightData,
      ResourceType.other => ResourceKind.other,
    };
  }

  static double _fromThousandths(int value) => value / 1000;
}

class _Reading {
  const _Reading({required this.balance, required this.instance, required this.body});

  final PackageBalance balance;
  final PackageInstance? instance;
  final String body;
}
