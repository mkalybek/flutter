import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wishlist/core/app/routes.dart';
import 'package:wishlist/features/catalogue/catalogue_model.dart';
import 'package:wishlist/features/catalogue/product.dart';
import 'package:wishlist/features/catalogue/widgets/product_image.dart';
import 'package:wishlist/features/wishlist/wish.dart';
import 'package:wishlist/features/wishlist/wishlist_model.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.product});

  final Product product;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  // A field, created once, not in build(). R12: if the user pops while it is
  // in flight, FutureBuilder is gone and the late answer is simply ignored.
  late final Future<Product> _fresh = context.read<CatalogueModel>().product(
    widget.product.id,
  );

  Future<void> _open(Uri uri) async {
    final ok = await launchUrl(uri);
    if (ok || !mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Could not open $uri')));
  }

  Future<void> _addToWishlist(Product p) async {
    final saved = await Navigator.pushNamed<Wish>(
      context,
      Routes.wishForm,
      arguments: Wish.draft(p, DateTime.now()),
    );
    if (saved == null) return; // the form was closed without saving
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Added "${saved.title}"')));
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _fresh,
    initialData: widget.product, // show what we have while the fresh one loads
    builder: (context, snapshot) {
      final p = snapshot.data ?? widget.product;
      final inWishlist = context.select<WishlistModel, bool>(
        (m) => m.contains(p.id),
      );
      final text = Theme.of(context).textTheme;
      return Scaffold(
        appBar: AppBar(title: Text(p.title)),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(child: ProductImage(url: p.thumbnail, size: 200)),
            const SizedBox(height: 16),
            Text('\$${p.price.toStringAsFixed(2)}', style: text.headlineSmall),
            Text(
              'Rating ${p.rating} · ${p.brand ?? 'No brand'} · ${p.category}',
            ),
            Text(p.inStock ? '${p.stock} in stock' : 'Out of stock'),
            const SizedBox(height: 12),
            Text(p.description, style: text.bodyLarge),
            const SizedBox(height: 12),
            Text('Size: ${p.dimensions}'),
            TextButton.icon(
              icon: const Icon(Icons.open_in_browser),
              label: const Text('Open on dummyjson.com'),
              onPressed: () =>
                  _open(Uri.https('dummyjson.com', '/products/${p.id}')),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              icon: Icon(inWishlist ? Icons.check : Icons.favorite_border),
              label: Text(inWishlist ? 'In your wishlist' : 'Add to wishlist'),
              onPressed: inWishlist ? null : () => _addToWishlist(p),
            ),
          ],
        ),
      );
    },
  );
}
