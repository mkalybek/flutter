import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wishlist/core/app/routes.dart';
import 'package:wishlist/core/widgets/empty_view.dart';
import 'package:wishlist/core/widgets/error_view.dart';
import 'package:wishlist/core/widgets/loading_view.dart';
import 'package:wishlist/core/widgets/stale_banner.dart';
import 'package:wishlist/features/catalogue/catalogue_model.dart';
import 'package:wishlist/features/catalogue/widgets/product_grid.dart';

class CatalogueScreen extends StatelessWidget {
  const CatalogueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<CatalogueModel>();
    final error = model.error;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catalogue'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, Routes.settings),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search products',
              ),
              // R22: one request on Done, not one per keystroke.
              textInputAction: TextInputAction.search,
              onSubmitted: context.read<CatalogueModel>().search,
              onTapOutside: (_) => FocusScope.of(context).unfocus(),
            ),
          ),
          if (model.stale) const StaleBanner(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: context.read<CatalogueModel>().load,
              child: model.loading && model.items.isEmpty
                  ? const LoadingView()
                  : error != null
                  ? ErrorView(
                      error: error,
                      onRetry: context.read<CatalogueModel>().load,
                    )
                  : model.items.isEmpty
                  ? EmptyView(
                      message: 'Nothing found for "${model.query}"',
                      actionLabel: 'Clear search',
                      onAction: () => context.read<CatalogueModel>().search(''),
                    )
                  : ProductGrid(products: model.items),
            ),
          ),
        ],
      ),
    );
  }
}
