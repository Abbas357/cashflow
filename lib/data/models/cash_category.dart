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

  /// The names and pictures a book starts with.
  static const starters = [
    ('Food', 'food'),
    ('Transport', 'transport'),
    ('Bills', 'bills'),
    ('Rent', 'home'),
    ('Phone', 'phone'),
    ('Health', 'health'),
    ('School', 'school'),
    ('Clothes', 'clothes'),
    ('Family', 'family'),
    ('Charity', 'charity'),
    ('Work', 'work'),
    ('Other', 'other'),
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
