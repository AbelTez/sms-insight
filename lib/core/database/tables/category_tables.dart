import 'package:drift/drift.dart';

import '../../../features/categories/domain/category_model.dart';
import '../converters.dart';

/// What the user's money is for.
///
/// Nothing in an SMS says "transport". A bank states an amount, a name and a
/// reference, and the meaning is the user's to supply — so categories are
/// theirs to edit, not a fixed list the app insists on.
class Categories extends Table {
  TextColumn get id => text()();

  TextColumn get name => text()();

  TextColumn get kind => textEnum<CategoryKind>()();

  TextColumn get iconKey => text()();

  /// ARGB, stored rather than derived, so renaming a category does not
  /// change the colour it has had in every chart.
  IntColumn get colorValue => integer()();

  /// Built-ins can be renamed and recoloured but not deleted: a transaction
  /// pointing at a category that vanished would silently lose its meaning.
  BoolColumn get isBuiltIn => boolean().withDefault(const Constant(false))();

  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  IntColumn get createdAt => integer().map(const DateTimeMillisConverter())();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// "Always put money to this name in this category."
///
/// The point of the whole feature. Categorising every transaction by hand is
/// a chore nobody keeps up for more than a few weeks; teaching the app once
/// per counterparty is a chore that ends.
@TableIndex(name: 'idx_category_rules_match', columns: {#matchKey}, unique: true)
class CategoryRules extends Table {
  TextColumn get id => text()();

  /// The counterparty name, lowercased and with its spacing collapsed, so a
  /// rule still fires when the bank writes the same name differently.
  TextColumn get matchKey => text()();

  TextColumn get categoryId =>
      text().references(Categories, #id, onDelete: KeyAction.cascade)();

  IntColumn get createdAt => integer().map(const DateTimeMillisConverter())();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
