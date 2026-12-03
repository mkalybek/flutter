import 'package:wishlist/features/catalogue/product.dart';
import 'package:wishlist/features/wishlist/priority.dart';

/// One entry of the user's own collection, stored on the CRUD backend.
/// Immutable: change it with [copyWith] (R13).
class Wish {
  const Wish({
    required this.id,
    required this.productId,
    required this.title,
    required this.price,
    required this.quantity,
    required this.priority,
    required this.buyBy,
    this.notes,
    this.bought = false,
  });

  /// A new wish for [product]; the empty id means "not on the server yet".
  factory Wish.draft(Product product, DateTime today) => Wish(
    id: '',
    productId: product.id,
    title: product.title,
    price: product.price,
    quantity: 1,
    priority: Priority.medium,
    buyBy: today.add(const Duration(days: 30)),
  );

  /// MockAPI ids are strings.
  final String id;
  final int productId;
  final String title;
  final double price;
  final int quantity;
  final Priority priority;
  final DateTime buyBy;
  final String? notes;
  final bool bought;

  bool get isNew => id.isEmpty;

  // R16: derived values live here, not in build().
  double get total => price * quantity;

  int daysLeft(DateTime now) =>
      buyBy.difference(DateTime(now.year, now.month, now.day)).inDays;

  factory Wish.fromJson(Map<String, dynamic> json) => Wish(
    id: json['id'] as String,
    productId: (json['productId'] as num).toInt(),
    title: json['title'] as String,
    price: (json['price'] as num).toDouble(),
    quantity: (json['quantity'] as num).toInt(),
    priority: Priority.values.byName(json['priority'] as String),
    buyBy: DateTime.parse(json['buyBy'] as String),
    notes: json['notes'] as String?,
    bought: json['bought'] as bool? ?? false,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'productId': productId,
    'title': title,
    'price': price,
    'quantity': quantity,
    'priority': priority.name,
    'buyBy': buyBy.toIso8601String(),
    'notes': notes,
    'bought': bought,
  };

  Wish copyWith({
    String? id,
    String? title,
    int? quantity,
    Priority? priority,
    DateTime? buyBy,
    String? notes,
    bool? bought,
  }) => Wish(
    id: id ?? this.id,
    productId: productId,
    title: title ?? this.title,
    price: price,
    quantity: quantity ?? this.quantity,
    priority: priority ?? this.priority,
    buyBy: buyBy ?? this.buyBy,
    notes: notes ?? this.notes,
    bought: bought ?? this.bought,
  );
}
