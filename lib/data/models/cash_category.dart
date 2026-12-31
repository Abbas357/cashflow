import '../../l10n/shared_texts.dart';
import 'models.dart';

/// What a cash book groups its entries by. Each book has its own list.
class CashCategory {
  final String id;
  final String accountId;
  final String name;

  /// A word of `categoryIcons`. One that this app does not know shows a plain tag.
  final String icon;
  final int sortOrder;

  const CashCategory({required this.id, required this.accountId, required this.name, required this.icon, this.sortOrder = 0});

  /// Two names are the same when this is.
  static String keyOf(String name) => name.trim().toLowerCase();

  String get key => keyOf(name);

  /// What a book starts with: a word its id is made from, which never changes, its name and its picture.
  static List<(String key, String name, String icon)> get starters => [
    ('food', texts.categoryFood, 'food'),
    ('transport', texts.categoryTransport, 'transport'),
    ('bills', texts.categoryBills, 'bills'),
    ('rent', texts.categoryRent, 'home'),
    ('phone', texts.categoryPhone, 'phone'),
    ('health', texts.categoryHealth, 'health'),
    ('school', texts.categorySchool, 'school'),
    ('clothes', texts.categoryClothes, 'clothes'),
    ('family', texts.categoryFamily, 'family'),
    ('charity', texts.categoryCharity, 'charity'),
    ('work', texts.categoryWork, 'work'),
    ('other', texts.categoryOther, 'other'),
  ];

  factory CashCategory.fromRow(Map<String, Object?> r) => CashCategory(
    id: r['id'] as String,
    accountId: r['account_id'] as String,
    name: r['name'] as String,
    icon: r['icon'] as String? ?? '',
    sortOrder: r['sort_order'] as int? ?? 0,
  );

  Map<String, Object?> toRow(DateTime at) => {
    'id': id,
    'account_id': accountId,
    'name': name,
    'icon': icon,
    'sort_order': sortOrder,
    'created_at': toIso(at),
    'updated_at': toIso(at),
  };
}
