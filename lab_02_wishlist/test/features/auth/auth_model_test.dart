import 'package:flutter_test/flutter_test.dart';
import 'package:wishlist/core/api/api_exception.dart';
import 'package:wishlist/features/auth/auth_model.dart';

import '../../fakes/fakes.dart';

void main() {
  group('AuthModel', () {
    test('sign in stores the token, sign out deletes it', () async {
      final store = MemorySecureStore();
      final model = AuthModel(FakeAuthRepository(), store);

      expect(await model.signIn('emilys', 'emilyspass'), isTrue);
      expect(store.token, isNotNull);

      await model.signOut();
      expect(store.token, isNull);
    });

    test('a wrong password sets error and stores nothing', () async {
      final store = MemorySecureStore();
      final model = AuthModel(FakeAuthRepository(), store);

      expect(await model.signIn('emilys', 'wrong'), isFalse);
      expect(model.error, isA<ClientErrorException>());
      expect(store.token, isNull);
    });
  });
}
