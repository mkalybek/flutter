import 'package:flutter/material.dart';
import 'package:wishlist/features/wishlist/priority.dart';
import 'package:wishlist/features/wishlist/wish.dart';

class WishTile extends StatelessWidget {
  const WishTile({super.key, required this.wish, required this.onTap});

  final Wish wish;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final days = wish.daysLeft(DateTime.now());
    return ListTile(
      leading: Icon(switch (wish.priority) {
        Priority.high => Icons.keyboard_double_arrow_up,
        Priority.medium => Icons.keyboard_arrow_up,
        Priority.low => Icons.remove,
      }),
      title: Text(
        wish.title,
        style: wish.bought
            ? const TextStyle(decoration: TextDecoration.lineThrough)
            : null,
      ),
      subtitle: Text(
        '×${wish.quantity} · \$${wish.total.toStringAsFixed(2)} · '
        '${days >= 0 ? '$days days left' : '${-days} days late'}',
      ),
      onTap: onTap,
    );
  }
}
