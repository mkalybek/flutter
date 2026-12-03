// The fakes live in lib/ because USE_FAKES=true needs them; tests import them
// from here.
export 'package:wishlist/features/auth/fake_auth_repository.dart';
export 'package:wishlist/features/catalogue/fake_catalogue_repository.dart';
export 'package:wishlist/features/wishlist/fake_wish_repository.dart';

export 'memory_secure_store.dart';
