import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wishlist/core/app/home_screen.dart';
import 'package:wishlist/core/app/routes.dart';
import 'package:wishlist/features/about/about_screen.dart';
import 'package:wishlist/features/auth/login_screen.dart';
import 'package:wishlist/features/catalogue/product.dart';
import 'package:wishlist/features/catalogue/product_detail_screen.dart';
import 'package:wishlist/features/settings/settings_model.dart';
import 'package:wishlist/features/settings/settings_screen.dart';
import 'package:wishlist/features/wishlist/wish.dart';
import 'package:wishlist/features/wishlist/wish_form_screen.dart';

class WishlistApp extends StatelessWidget {
  const WishlistApp({super.key, required this.signedIn});

  /// R28: the first screen depends on the stored token.
  final bool signedIn;

  static const _seed = Colors.teal;

  static Route<Object?> _route(RouteSettings s) => switch (s.name) {
    // Typed, so pushNamed<Wish> gets the saved item back.
    Routes.wishForm => MaterialPageRoute<Wish>(
      settings: s,
      builder: (_) => WishFormScreen(initial: s.arguments as Wish),
    ),
    _ => MaterialPageRoute<void>(
      settings: s,
      builder: (_) => switch (s.name) {
        Routes.login => const LoginScreen(),
        Routes.product => ProductDetailScreen(product: s.arguments as Product),
        Routes.settings => const SettingsScreen(),
        Routes.about => const AboutScreen(),
        _ => const HomeScreen(),
      },
    ),
  };

  @override
  Widget build(BuildContext context) {
    final dark = context.select<SettingsModel, bool>((s) => s.dark);
    return MaterialApp(
      title: 'Wishlist',
      theme: ThemeData(colorSchemeSeed: _seed),
      darkTheme: ThemeData(colorSchemeSeed: _seed, brightness: Brightness.dark),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      initialRoute: signedIn ? Routes.home : Routes.login,
      // Exactly one initial route: '/login' must not also push '/' under it.
      onGenerateInitialRoutes: (name) => [_route(RouteSettings(name: name))],
      onGenerateRoute: _route,
    );
  }
}
