import 'package:drift/drift.dart' as drift;
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../domain/category_model.dart';

/// Reads and writes categories, and the rules that assign them.
class CategoryRepository {
  CategoryRepository(this._db);

  final AppDatabase _db;
  static const _uuid = Uuid();

  /// Inserts the built-in categories if they are not already there.
  ///
  /// Called at startup rather than from the migration. The migration that
  /// shipped before this one left databases unusable by assuming what a
  /// version number implied, so anything that can be made idempotent and
  /// checked at runtime is kept out of there. Running this twice costs one
  /// indexed read and writes nothing.
  Future<int> ensureDefaults({DateTime? now}) async {
    final existing = await _db.select(_db.categories).get();
    final present = existing.map((row) => row.id).toSet();

    final missing = <CategoriesCompanion>[];
    for (var i = 0; i < defaultCategories.length; i++) {
      final category = defaultCategories[i];
      if (present.contains(category.id)) continue;
      missing.add(
        CategoriesCompanion.insert(
          id: category.id,
          name: category.name,
          kind: category.kind,
          iconKey: category.iconKey,
          colorValue: category.colorValue,
          isBuiltIn: const drift.Value(true),
          sortOrder: drift.Value(i),
          createdAt: now ?? DateTime.now(),
        ),
      );
    }
    if (missing.isEmpty) return 0;

    await _db.batch((batch) => batch.insertAll(_db.categories, missing));
    return missing.length;
  }

  Stream<List<Category>> watchCategories() {
    return (_db.select(_db.categories)
          ..orderBy([
            (row) => drift.OrderingTerm.asc(row.sortOrder),
            (row) => drift.OrderingTerm.asc(row.name),
          ]))
        .watch();
  }

  Future<List<Category>> categories() => watchCategories().first;

  /// Puts one transaction in a category, or takes it out of all of them.
  Future<void> assign(String transactionId, String? categoryId) {
    return (_db.update(_db.transactions)
          ..where((row) => row.id.equals(transactionId)))
        .write(TransactionsCompanion(categoryId: drift.Value(categoryId)));
  }

  /// Remembers that money to this name belongs in this category.
  ///
  /// Returns how many transactions already stored were filed by the rule.
  /// Only ones nobody has categorised are touched: a rule learned today is
  /// not a reason to overwrite a choice made by hand last week.
  Future<int> rememberRule({
    required String counterparty,
    required String categoryId,
    DateTime? now,
  }) async {
    final key = normaliseMatchKey(counterparty);
    if (key.isEmpty) return 0;

    // Conflicting on the name rather than on the row id: teaching a second
    // rule for the same counterparty is the user changing their mind, and
    // each call carries a fresh id, so a plain upsert would collide with the
    // unique index instead of replacing the rule.
    await _db.into(_db.categoryRules).insert(
      CategoryRulesCompanion.insert(
        id: _uuid.v4(),
        matchKey: key,
        categoryId: categoryId,
        createdAt: now ?? DateTime.now(),
      ),
      onConflict: drift.DoUpdate(
        (_) => CategoryRulesCompanion(categoryId: drift.Value(categoryId)),
        target: [_db.categoryRules.matchKey],
      ),
    );

    return applyRuleToExisting(key, categoryId);
  }

  Future<void> forgetRule(String counterparty) {
    final key = normaliseMatchKey(counterparty);
    return (_db.delete(_db.categoryRules)
          ..where((row) => row.matchKey.equals(key)))
        .go();
  }

  Future<String?> ruleFor(String counterparty) async {
    final key = normaliseMatchKey(counterparty);
    if (key.isEmpty) return null;

    final row = await (_db.select(_db.categoryRules)
          ..where((rule) => rule.matchKey.equals(key))
          ..limit(1))
        .getSingleOrNull();
    return row?.categoryId;
  }

  /// Files the transactions already stored that the rule covers.
  ///
  /// Matched in Dart rather than with SQL LIKE: the key is a normalised form
  /// of the name, and reproducing that normalisation in SQL would be a
  /// second implementation to keep in step with the first.
  Future<int> applyRuleToExisting(String matchKey, String categoryId) async {
    final rows = await (_db.select(_db.transactions)
          ..where((row) => row.categoryId.isNull()))
        .get();

    final ids = [
      for (final row in rows)
        if (row.counterpartyName != null &&
            normaliseMatchKey(row.counterpartyName!) == matchKey)
          row.id,
    ];
    if (ids.isEmpty) return 0;

    return (_db.update(_db.transactions)..where((row) => row.id.isIn(ids)))
        .write(TransactionsCompanion(categoryId: drift.Value(categoryId)));
  }

  /// The category a newly parsed transaction belongs in, if anything knows.
  ///
  /// A rule the user taught beats a guess from a remark, always: the rule is
  /// something they said, the keyword match is something the app inferred.
  Future<String?> resolveFor({String? counterparty, String? remark}) async {
    if (counterparty != null) {
      final ruled = await ruleFor(counterparty);
      if (ruled != null) return ruled;
    }
    if (remark != null) {
      final guessed = categoryIdForRemark(remark);
      if (guessed == null) return null;

      // Only if that category still exists: the user may have deleted one
      // they added, and a dangling id would fail the foreign key.
      final found = await (_db.select(_db.categories)
            ..where((row) => row.id.equals(guessed))
            ..limit(1))
          .getSingleOrNull();
      return found?.id;
    }
    return null;
  }

  /// Adds a category of the user's own.
  Future<String> create({
    required String name,
    required CategoryKind kind,
    required String iconKey,
    required int colorValue,
    DateTime? now,
  }) async {
    final id = _uuid.v4();
    final existing = await _db.select(_db.categories).get();

    await _db.into(_db.categories).insert(
      CategoriesCompanion.insert(
        id: id,
        name: name,
        kind: kind,
        iconKey: iconKey,
        colorValue: colorValue,
        sortOrder: drift.Value(existing.length),
        createdAt: now ?? DateTime.now(),
      ),
    );
    return id;
  }

  Future<void> rename(String id, String name) {
    return (_db.update(_db.categories)..where((row) => row.id.equals(id)))
        .write(CategoriesCompanion(name: drift.Value(name)));
  }

  /// Removes a category the user added. Built-ins are refused.
  ///
  /// Transactions filed under it are not deleted — the column is set null by
  /// the foreign key, so they return to uncategorised and can be filed again.
  Future<bool> delete(String id) async {
    final row = await (_db.select(_db.categories)
          ..where((category) => category.id.equals(id))
          ..limit(1))
        .getSingleOrNull();
    if (row == null || row.isBuiltIn) return false;

    await (_db.delete(_db.categories)..where((c) => c.id.equals(id))).go();
    return true;
  }
}
