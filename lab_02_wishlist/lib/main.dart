import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wishlist/core/api/api_client.dart';
import 'package:wishlist/core/app/app.dart';
import 'package:wishlist/core/env.dart';
import 'package:wishlist/core/storage/flutter_secure_store.dart';
import 'package:wishlist/features/auth/auth_model.dart';
import 'package:wishlist/features/auth/auth_repository.dart';
import 'package:wishlist/features/auth/fake_auth_repository.dart';
import 'package:wishlist/features/catalogue/catalogue_cache.dart';
import 'package:wishlist/features/catalogue/catalogue_model.dart';
import 'package:wishlist/features/catalogue/catalogue_repository.dart';
import 'package:wishlist/features/catalogue/fake_catalogue_repository.dart';
import 'package:wishlist/features/settings/settings_model.dart';
import 'package:wishlist/features/wishlist/fake_wish_repository.dart';
import 'package:wishlist/features/wishlist/wish_repository.dart';
import 'package:wishlist/features/wishlist/wishlist_model.dart';

/// R19: the composition root. The only file that names an Http… class.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const store = FlutterSecureStore();
  final settings = SettingsModel(SharedPreferencesAsync());
  await settings.load(); // R20: before runApp, no flash of the wrong theme
  final signedIn = await store.readToken() != null;

  final client = http.Client();
  final api = ApiClient(client, host: Env.host, store: store);
  final collectionApi = ApiClient(
    client,
    host: Env.collectionHost,
    store: store,
  );

  final CatalogueRepository catalogue = Env.useFakes
      ? FakeCatalogueRepository()
      : HttpCatalogueRepository(
          api,
          cache: CatalogueCache(getApplicationDocumentsDirectory),
        );
  final WishRepository wishes = Env.useFakes
      ? FakeWishRepository()
      : HttpWishRepository(collectionApi, prefix: Env.collectionPrefix);
  final AuthRepository auth = Env.useFakes
      ? FakeAuthRepository()
      : HttpAuthRepository(api);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider(create: (_) => AuthModel(auth, store)),
        ChangeNotifierProvider(
          create: (_) =>
              CatalogueModel(catalogue, sortBy: settings.sortBy)..load(),
        ),
        ChangeNotifierProvider(create: (_) => WishlistModel(wishes)..load()),
      ],
      child: WishlistApp(signedIn: signedIn),
    ),
  );
}
