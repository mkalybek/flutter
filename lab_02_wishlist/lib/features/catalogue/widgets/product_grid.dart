import 'package:flutter/material.dart';
import 'package:wishlist/features/catalogue/product.dart';
import 'package:wishlist/features/catalogue/widgets/product_tile.dart';

/// R27: a list on a phone, a grid from 600 px.
class ProductGrid extends StatelessWidget {
  const ProductGrid({super.key, required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => constraints.maxWidth < 600
        ? ListView.builder(
            itemCount: products.length,
            itemBuilder: (_, i) => ProductTile(product: products[i]),
          )
        : GridView.builder(
            padding: const EdgeInsets.all(8),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 360,
              mainAxisExtent: 88,
            ),
            itemCount: products.length,
            itemBuilder: (_, i) =>
                Card(child: ProductTile(product: products[i])),
          ),
  );
}
