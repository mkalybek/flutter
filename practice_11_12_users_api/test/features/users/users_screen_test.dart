import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:users_api/features/settings/settings_model.dart';
import 'package:users_api/features/users/users_model.dart';
import 'package:users_api/features/users/users_screen.dart';

import '../../fakes/fake_user_repository.dart';

void main() {
  // SettingsModel needs a prefs platform: an in-memory one, no disk.
  setUp(
    () => SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty(),
  );

  testWidgets('shows the offline view and Retry', (tester) async {
    // A small delay keeps the model in "loading" for one frame after Retry.
    const delay = Duration(milliseconds: 10);
    final model = UsersModel(FakeUserRepository(fail: true, delay: delay));
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: model),
          ChangeNotifierProvider(
            create: (_) => SettingsModel(SharedPreferencesAsync(), dark: false),
          ),
        ],
        child: const MaterialApp(home: UsersScreen()),
      ),
    );
    unawaited(model.load());
    await tester.pump(delay);

    expect(find.text('No connection'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(delay); // let the second load finish
  });
}
