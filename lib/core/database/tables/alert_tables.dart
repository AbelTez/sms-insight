import 'package:drift/drift.dart';

import '../../../features/alerts/domain/alert_model.dart';
import '../converters.dart';
import 'message_tables.dart';

/// Things worth the user's attention.
///
/// An alert keeps a link to the message it came from so the user can always
/// read the original wording rather than trusting a summary of it.
@TableIndex(name: 'idx_alerts_unread', columns: {#isRead, #createdAt})
class Alerts extends Table {
  TextColumn get id => text()();

  TextColumn get messageId =>
      text().references(Messages, #id, onDelete: KeyAction.cascade).nullable()();

  TextColumn get alertType => textEnum<AlertType>()();
  TextColumn get title => text()();
  TextColumn get description => text()();

  /// 1 = info, 2 = warning, 3 = critical.
  IntColumn get priority => integer()();

  BoolColumn get isRead => boolean().withDefault(const Constant(false))();

  IntColumn get createdAt => integer().map(const DateTimeMillisConverter())();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
