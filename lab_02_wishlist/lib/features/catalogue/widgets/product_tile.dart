import 'package:flutter/material.dart';
import 'package:wishlist/core/app/routes.dart';
import 'package:wishlist/features/catalogue/product.dart';
import 'package:wishlist/features/catalogue/widgets/product_image.dart';

class ProductTile extends StatelessWidget {
  const ProductTile({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: ProductImage(url: product.thumbnail, size: 48),
    title: Text(product.title),
    subtitle: Text(
      '\$${product.price.toStringAsFixed(2)} · rating ${product.rating}'
      '${product.inStock ? '' : ' · out of stock'}',
    ),
    onTap: () =>
        Navigator.pushNamed(context, Routes.product, arguments: product),
  );
}
