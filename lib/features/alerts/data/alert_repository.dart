import 'package:drift/drift.dart' as drift;

import '../../../core/database/app_database.dart';
import '../presentation/models/alert_view.dart';

/// Reads and updates alerts.
class AlertRepository {
  AlertRepository(this._db);

  final AppDatabase _db;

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

  Future<void> setRead(String id, {required bool isRead}) {
    return (_db.update(_db.alerts)..where((row) => row.id.equals(id)))
        .write(AlertsCompanion(isRead: drift.Value(isRead)));
  }

  Future<void> markAllRead() {
    return (_db.update(_db.alerts)..where((row) => row.isRead.equals(false)))
        .write(const AlertsCompanion(isRead: drift.Value(true)));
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
