import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/env.dart';
import 'package:users_api/core/storage/secure_store.dart';
import 'package:users_api/features/auth/auth_model.dart';
import 'package:users_api/features/auth/login_screen.dart';
import 'package:users_api/features/settings/settings_model.dart';
import 'package:users_api/features/users/user_repository.dart';
import 'package:users_api/features/users/fake_user_repository.dart';
import 'package:users_api/features/users/users_cache.dart';
import 'package:users_api/features/users/users_model.dart';
import 'package:users_api/features/users/users_screen.dart';

// The composition root: the only file that says http.Client().
// The order matters: the binding, then the disk, then runApp.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); // before any plugin

  final prefs = SharedPreferencesAsync();
  final dark = await prefs.getBool('darkMode') ?? false;
  final city = await prefs.getString('cityFilter'); // String?
  final avatar = await prefs.getString('avatarPath');
  const store = SecureStore();
  final token = await store.readToken();

  // Debug only: a host a tester picked in Settings. kDebugMode is a const,
  // so in a release build this line (and the switch) is compiled out.
  final devHost = kDebugMode ? await prefs.getString('devHost') : null;

  // The only place that chooses an implementation; the build decides which:
  // flutter run --dart-define=USE_FAKES=true -> two users, no network.
  final UserRepository repo = Env.useFakes
      ? FakeUserRepository()
      : HttpUserRepository(
          ApiClient(http.Client(), store, host: devHost ?? Env.host),
          UsersCache(),
        );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SettingsModel(
            prefs,
            dark: dark,
            city: city,
            avatarPath: avatar,
            devHost: devHost,
          ),
        ),
        ChangeNotifierProvider(create: (_) => AuthModel(store, token: token)),
        ChangeNotifierProvider(create: (_) => UsersModel(repo)..load()),
      ],
      child: const App(),
    ),
  );
}

class App extends StatelessWidget {
  const App({super.key});

  static const _seed = Colors.indigo;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Users',
    theme: ThemeData(colorSchemeSeed: _seed),
    darkTheme: ThemeData(colorSchemeSeed: _seed, brightness: Brightness.dark),
    themeMode: context.watch<SettingsModel>().dark
        ? ThemeMode.dark
        : ThemeMode.light,
    // The login screen while signed out; the list once a token exists.
    home: context.watch<AuthModel>().signedIn
        ? const UsersScreen()
        : const LoginScreen(),
  );
}
