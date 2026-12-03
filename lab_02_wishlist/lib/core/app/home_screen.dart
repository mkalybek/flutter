import 'package:flutter/material.dart';
import 'package:wishlist/core/app/wish_count_badge.dart';
import 'package:wishlist/features/catalogue/catalogue_screen.dart';
import 'package:wishlist/features/wishlist/wishlist_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: IndexedStack(
      index: _tab,
      children: [
        const CatalogueScreen(),
        WishlistScreen(onBrowse: () => setState(() => _tab = 0)),
      ],
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _tab,
      onDestinationSelected: (i) => setState(() => _tab = i),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.storefront), label: 'Catalogue'),
        NavigationDestination(
          icon: WishCountBadge(child: Icon(Icons.favorite)),
          label: 'Wishlist',
        ),
      ],
    ),
  );
}
