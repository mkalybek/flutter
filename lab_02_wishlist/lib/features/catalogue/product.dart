import 'package:wishlist/features/catalogue/dimensions.dart';

/// One item of the public catalogue (dummyjson.com/products). Immutable.
class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.rating,
    required this.stock,
    required this.thumbnail,
    required this.dimensions,
    this.brand,
  });

  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double rating;
  final int stock;
  final String thumbnail;
  final Dimensions dimensions;

  /// Some products have no brand: nullable in JSON, nullable here (R14).
  final String? brand;

  /// R16: derived in the model, never in build().
  bool get inStock => stock > 0;

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: (json['id'] as num).toInt(),
    title: json['title'] as String,
    description: json['description'] as String,
    category: json['category'] as String,
    price: (json['price'] as num).toDouble(),
    rating: (json['rating'] as num).toDouble(),
    stock: (json['stock'] as num).toInt(),
    thumbnail: json['thumbnail'] as String,
    dimensions: Dimensions.fromJson(json['dimensions'] as Map<String, dynamic>),
    brand: json['brand'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'category': category,
    'price': price,
    'rating': rating,
    'stock': stock,
    'thumbnail': thumbnail,
    'dimensions': dimensions.toJson(),
    'brand': brand,
  };
}
