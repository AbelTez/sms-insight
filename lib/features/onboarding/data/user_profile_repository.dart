import 'package:drift/drift.dart' as drift;

import '../../../core/database/app_database.dart';
import '../domain/user_profile.dart';

/// Stores the one profile.
class UserProfileRepository {
  UserProfileRepository(this._db);

  final AppDatabase _db;

  /// Null until the user has been through onboarding. That absence is the
  /// signal to show it, which is why there is no separate flag.
  Stream<UserProfile?> watchProfile() {
    return (_db.select(_db.profiles)..limit(1)).watchSingleOrNull().map(
      (row) => row == null
          ? null
          : UserProfile(name: row.name, primaryPhone: row.primaryPhone),
    );
  }

  Future<UserProfile?> read() async {
    final row = await (_db.select(_db.profiles)..limit(1)).getSingleOrNull();
    if (row == null) return null;
    return UserProfile(name: row.name, primaryPhone: row.primaryPhone);
  }

  Future<void> save({required String name, String? primaryPhone}) {
    final phone = primaryPhone?.trim();
    return _db.into(_db.profiles).insertOnConflictUpdate(
      ProfilesCompanion.insert(
        name: name.trim(),
        primaryPhone: drift.Value(phone == null || phone.isEmpty ? null : phone),
        onboardedAt: DateTime.now().toUtc(),
      ),
    );
  }

  Future<void> clear() => _db.delete(_db.profiles).go();
}
