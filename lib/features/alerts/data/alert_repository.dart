import 'package:drift/drift.dart' as drift;

import '../../../core/database/app_database.dart';
import '../domain/alert_model.dart';
import '../presentation/models/alert_view.dart';

/// Reads and updates alerts.
class AlertRepository {
  AlertRepository(this._db);

  final AppDatabase _db;

  /// The alerts to show.
  ///
  /// Read ones are left out of the list the user sees, but their rows stay.
  /// The sweeps that raise expiry and budget alerts avoid repeating
  /// themselves by checking whether an alert with the same id is already
  /// recorded — delete the row and the same warning is raised again on the
  /// next launch, every launch.
  Stream<List<AlertView>> watchAlerts({bool unreadOnly = false}) {
    final query = _db.select(_db.alerts)
      ..orderBy([(row) => drift.OrderingTerm.desc(row.createdAt)]);
    if (unreadOnly) {
      query.where((row) => row.isRead.equals(false));
    }
    return query.watch().map((rows) => rows.map(_toView).toList());
  }

  Stream<int> watchUnreadCount() {
    final count = _db.alerts.id.count();
    final query = _db.selectOnly(_db.alerts)
      ..addColumns([count])
      ..where(_db.alerts.isRead.equals(false));
    return query.watchSingle().map((row) => row.read(count) ?? 0);
  }

  /// Alerts recorded after [since], oldest first.
  ///
  /// Oldest first so that if several arrive at once they are announced in
  /// the order they happened.
  Future<List<AlertRecord>> createdAfter(DateTime? since) async {
    final query = _db.select(_db.alerts)
      ..orderBy([(row) => drift.OrderingTerm.asc(row.createdAt)]);
    if (since != null) {
      // The column stores epoch milliseconds through a converter, so the
      // comparison is made in the stored type.
      query.where(
        (row) => row.createdAt.isBiggerThanValue(since.toUtc().millisecondsSinceEpoch),
      );
    }

    final rows = await query.get();
    return rows
        .map(
          (row) => AlertRecord(
            id: row.id,
            messageId: row.messageId,
            alertType: row.alertType,
            title: row.title,
            description: row.description,
            priority: row.priority,
            isRead: row.isRead,
            createdAt: row.createdAt,
          ),
        )
        .toList();
  }

  /// Records an alert unless one with the same id is already there.
  ///
  /// Callers build the id from what the alert is about, so a sweep that runs
  /// on every app launch produces one alert rather than one per launch.
  Future<void> ensure(AlertRecord alert) {
    return _db.into(_db.alerts).insert(
      AlertsCompanion.insert(
        id: alert.id,
        messageId: drift.Value(alert.messageId),
        alertType: alert.alertType,
        title: alert.title,
        description: alert.description,
        priority: alert.priority,
        createdAt: alert.createdAt,
      ),
      mode: drift.InsertMode.insertOrIgnore,
    );
  }

  Future<void> setRead(String id, {required bool isRead}) {
    return (_db.update(_db.alerts)..where((row) => row.id.equals(id)))
        .write(AlertsCompanion(isRead: drift.Value(isRead)));
  }

  /// Marks everything unread as read, and reports what it changed.
  ///
  /// The ids come back so the action can be undone: clearing the list is one
  /// tap, and a tap that cannot be taken back is a poor thing to put at the
  /// top of a screen.
  Future<List<String>> markAllRead() async {
    final unread = await (_db.select(_db.alerts)
          ..where((row) => row.isRead.equals(false)))
        .get();
    if (unread.isEmpty) return const [];

    final ids = unread.map((row) => row.id).toList();
    await (_db.update(_db.alerts)..where((row) => row.id.isIn(ids)))
        .write(const AlertsCompanion(isRead: drift.Value(true)));
    return ids;
  }

  /// Puts a set of alerts back the way they were.
  Future<void> restoreUnread(List<String> ids) {
    if (ids.isEmpty) return Future.value();
    return (_db.update(_db.alerts)..where((row) => row.id.isIn(ids)))
        .write(const AlertsCompanion(isRead: drift.Value(false)));
  }

  /// Severity comes from the stored priority scale: 3 critical, 2 warning,
  /// anything else informational.
  static AlertView _toView(Alert alert) {
    return AlertView(
      id: alert.id,
      title: alert.title,
      body: alert.description,
      severity: switch (alert.priority) {
        >= 3 => AlertSeverity.critical,
        2 => AlertSeverity.warning,
        _ => AlertSeverity.info,
      },
      createdAt: alert.createdAt,
      isRead: alert.isRead,
    );
  }
}
