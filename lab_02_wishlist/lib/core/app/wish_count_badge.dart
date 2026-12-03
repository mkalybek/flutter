import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wishlist/features/wishlist/wishlist_model.dart';

/// R18: select, not watch. This badge rebuilds only when the count changes,
/// not on every loading / busy / error notification of WishlistModel.
class WishCountBadge extends StatelessWidget {
  const WishCountBadge({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final count = context.select<WishlistModel, int>((m) => m.count);
    return Badge.count(count: count, isLabelVisible: count > 0, child: child);
  }
}
