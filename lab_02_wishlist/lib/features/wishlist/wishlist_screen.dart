import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wishlist/core/api/api_exception.dart';
import 'package:wishlist/core/app/routes.dart';
import 'package:wishlist/core/widgets/empty_view.dart';
import 'package:wishlist/core/widgets/error_view.dart';
import 'package:wishlist/core/widgets/loading_view.dart';
import 'package:wishlist/features/wishlist/wish.dart';
import 'package:wishlist/features/wishlist/widgets/wish_tile.dart';
import 'package:wishlist/features/wishlist/wishlist_model.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key, required this.onBrowse});

  /// Switches the home screen to the catalogue tab.
  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    final model = context.watch<WishlistModel>();
    final error = model.error;
    final wishes = model.sorted;
    return Scaffold(
      appBar: AppBar(title: const Text('My wishlist')),
      body: RefreshIndicator(
        onRefresh: context.read<WishlistModel>().load,
        child: model.loading && wishes.isEmpty
            ? const LoadingView()
            : error != null
            ? ErrorView(
                error: error,
                onRetry: context.read<WishlistModel>().load,
              )
            : wishes.isEmpty
            ? EmptyView(
                message: 'Your wishlist is empty',
                actionLabel: 'Browse the catalogue',
                onAction: onBrowse,
              )
            : ListView.builder(
                itemCount: wishes.length,
                itemBuilder: (context, i) => Dismissible(
                  key: ValueKey(wishes[i].id),
                  direction: DismissDirection.endToStart,
                  confirmDismiss: (_) => _confirmDelete(context, wishes[i]),
                  background: ColoredBox(
                    color: Theme.of(context).colorScheme.errorContainer,
                  ),
                  child: WishTile(
                    wish: wishes[i],
                    onTap: () => _edit(context, wishes[i]),
                  ),
                ),
              ),
      ),
    );
  }

  Future<void> _edit(BuildContext context, Wish wish) async {
    final saved = await Navigator.pushNamed<Wish>(
      context,
      Routes.wishForm,
      arguments: wish,
    );
    if (saved == null || !context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Saved "${saved.title}"')));
  }

  /// Asks first (R23), then deletes on the server; the row goes away only if
  /// the server agreed.
  Future<bool> _confirmDelete(BuildContext context, Wish wish) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete "${wish.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (!(yes ?? false) || !context.mounted) return false;
    try {
      await context.read<WishlistModel>().delete(wish.id);
      return true;
    } on ApiException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(ErrorView.messageFor(e))));
      }
      return false;
    }
  }
}
