/// Whether a category describes money going out or coming in.
///
/// Kept apart because mixing them makes every total meaningless: a month
/// where salary and rent both grew is not a month where "everything went up".
enum CategoryKind {
  expense('Spending'),
  income('Income');

  const CategoryKind(this.label);

  final String label;
}

/// A category as the app stores it.
class CategoryRecord {
  const CategoryRecord({
    required this.id,
    required this.name,
    required this.kind,
    required this.iconKey,
    required this.colorValue,
    this.isBuiltIn = false,
    this.sortOrder = 0,
  });

  final String id;
  final String name;
  final CategoryKind kind;

  /// Looked up in a fixed table in the UI rather than stored as a code point,
  /// so the icon set can change without rewriting rows.
  final String iconKey;

  /// ARGB. Stored rather than derived from the name, so renaming a category
  /// does not change its colour in every chart the user has got used to.
  final int colorValue;

  /// Built-in categories arrive with the app. They can be renamed and
  /// recoloured, but not deleted: a transaction assigned to one that vanished
  /// would silently become uncategorised.
  final bool isBuiltIn;

  final int sortOrder;
}

/// What a new install starts with.
///
/// Chosen for how money actually moves here rather than from a generic
/// budgeting app: airtime and data are their own line because they are a
/// recurring cost worth seeing, transfers to family are a category rather
/// than an afterthought, and bank fees are separated out because they are
/// invisible until something adds them up.
///
/// The user can rename, recolour, reorder and add to these. The keywords are
/// only used to guess a category from a remark the provider echoed back; a
/// wrong guess is one long-press to fix.
const List<DefaultCategory> defaultCategories = [
  DefaultCategory(
    id: 'cat_food',
    name: 'Food & drink',
    kind: CategoryKind.expense,
    iconKey: 'food',
    colorValue: 0xFFE8743B,
    keywords: ['food', 'lunch', 'dinner', 'breakfast', 'cafe', 'coffee', 'buna',
        'restaurant', 'grocery', 'market', 'suq'],
  ),
  DefaultCategory(
    id: 'cat_transport',
    name: 'Transport',
    kind: CategoryKind.expense,
    iconKey: 'transport',
    colorValue: 0xFF3B82C4,
    keywords: ['transport', 'taxi', 'ride', 'feres', 'bus', 'fuel', 'petrol',
        'benzene', 'parking'],
  ),
  DefaultCategory(
    id: 'cat_airtime',
    name: 'Airtime & data',
    kind: CategoryKind.expense,
    iconKey: 'airtime',
    colorValue: 0xFF7C5CD6,
    keywords: ['airtime', 'data', 'package', 'bundle', 'recharge', 'topup',
        'top up', 'mobile card'],
  ),
  DefaultCategory(
    id: 'cat_utilities',
    name: 'Utilities',
    kind: CategoryKind.expense,
    iconKey: 'utilities',
    colorValue: 0xFF2AA198,
    keywords: ['electric', 'light', 'power', 'water', 'utility', 'bill',
        'internet', 'wifi'],
  ),
  DefaultCategory(
    id: 'cat_rent',
    name: 'Rent',
    kind: CategoryKind.expense,
    iconKey: 'rent',
    colorValue: 0xFF8A6D3B,
    keywords: ['rent', 'kiray', 'house', 'landlord'],
  ),
  DefaultCategory(
    id: 'cat_family',
    name: 'Family & friends',
    kind: CategoryKind.expense,
    iconKey: 'family',
    colorValue: 0xFFD6487E,
    keywords: ['family', 'mother', 'father', 'brother', 'sister', 'friend',
        'gift', 'support', 'help'],
  ),
  DefaultCategory(
    id: 'cat_health',
    name: 'Health',
    kind: CategoryKind.expense,
    iconKey: 'health',
    colorValue: 0xFFCF4747,
    keywords: ['health', 'hospital', 'clinic', 'pharmacy', 'medicine',
        'medical', 'doctor'],
  ),
  DefaultCategory(
    id: 'cat_education',
    name: 'Education',
    kind: CategoryKind.expense,
    iconKey: 'education',
    colorValue: 0xFF4F7FD6,
    keywords: ['school', 'tuition', 'college', 'university', 'course', 'exam',
        'book', 'education'],
  ),
  DefaultCategory(
    id: 'cat_shopping',
    name: 'Shopping',
    kind: CategoryKind.expense,
    iconKey: 'shopping',
    colorValue: 0xFFB45FC9,
    keywords: ['shopping', 'clothes', 'shoes', 'shop', 'store', 'purchase'],
  ),
  DefaultCategory(
    id: 'cat_fees',
    name: 'Bank fees',
    kind: CategoryKind.expense,
    iconKey: 'fees',
    colorValue: 0xFF6B7A7B,
    keywords: ['fee', 'charge', 'commission', 'service charge', 'stamp'],
  ),
  DefaultCategory(
    id: 'cat_savings',
    name: 'Savings',
    kind: CategoryKind.expense,
    iconKey: 'savings',
    colorValue: 0xFF00986C,
    keywords: ['saving', 'save', 'deposit', 'equb', 'iqub'],
  ),
  DefaultCategory(
    id: 'cat_other',
    name: 'Other',
    kind: CategoryKind.expense,
    iconKey: 'other',
    colorValue: 0xFF8C9A9B,
    keywords: [],
  ),
  DefaultCategory(
    id: 'cat_salary',
    name: 'Salary',
    kind: CategoryKind.income,
    iconKey: 'salary',
    colorValue: 0xFF00986C,
    keywords: ['salary', 'payroll', 'wage', 'demoz'],
  ),
  DefaultCategory(
    id: 'cat_transfer_in',
    name: 'Transfer in',
    kind: CategoryKind.income,
    iconKey: 'transferIn',
    colorValue: 0xFF2AA198,
    keywords: ['transfer', 'sent me', 'received'],
  ),
  DefaultCategory(
    id: 'cat_other_income',
    name: 'Other income',
    kind: CategoryKind.income,
    iconKey: 'other',
    colorValue: 0xFF8C9A9B,
    keywords: [],
  ),
];

/// A built-in category and the words that hint at it.
class DefaultCategory {
  const DefaultCategory({
    required this.id,
    required this.name,
    required this.kind,
    required this.iconKey,
    required this.colorValue,
    required this.keywords,
  });

  final String id;
  final String name;
  final CategoryKind kind;
  final String iconKey;
  final int colorValue;

  /// Matched against a remark, lowercase. Never against a counterparty name:
  /// somebody called Dawit Shoppe is not a shopping category, and guessing
  /// from a person's name is how an app starts filing salary under "sally".
  final List<String> keywords;

  CategoryRecord toRecord(int sortOrder) => CategoryRecord(
    id: id,
    name: name,
    kind: kind,
    iconKey: iconKey,
    colorValue: colorValue,
    isBuiltIn: true,
    sortOrder: sortOrder,
  );
}

/// How a counterparty is reduced to something a rule can match on.
///
/// Providers are not consistent about spacing or case between messages, and
/// a rule that only fires on the exact spelling it was created from would
/// quietly stop working the first time a bank wrote the same name in capitals.
String normaliseMatchKey(String value) {
  return value.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// Picks a category from a remark, or nothing.
///
/// Longest keyword first, so "mobile card" is not decided by "card" matching
/// something else, and "top up" beats a stray "up".
String? categoryIdForRemark(
  String remark, {
  List<DefaultCategory> categories = defaultCategories,
}) {
  final haystack = remark.toLowerCase();

  final matches = <({String id, int length})>[];
  for (final category in categories) {
    for (final keyword in category.keywords) {
      if (haystack.contains(keyword)) {
        matches.add((id: category.id, length: keyword.length));
      }
    }
  }
  if (matches.isEmpty) return null;

  matches.sort((a, b) => b.length.compareTo(a.length));
  return matches.first.id;
}
