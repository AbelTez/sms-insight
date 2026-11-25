import 'package:drift/drift.dart';

import '../converters.dart';

/// The person using the app.
///
/// One row, kept on the device like everything else. Its presence is also
/// what records that onboarding is done: there is no separate flag to drift
/// out of step with it, and clearing all data removes it, which returns the
/// app to a genuinely fresh state rather than a half-configured one.
class Profiles extends Table {
  /// Always 1. A person has one profile.
  IntColumn get id => integer().withDefault(const Constant(1))();

  TextColumn get name => text()();

  /// The user's own number, so the app can tell a top-up bought for
  /// themselves from one bought for someone else. Optional: it is a
  /// convenience, not a requirement.
  TextColumn get primaryPhone => text().nullable()();

  IntColumn get onboardedAt => integer().map(const DateTimeMillisConverter())();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
