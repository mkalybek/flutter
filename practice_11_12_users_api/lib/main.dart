import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/features/users/user_repository.dart';
import 'package:users_api/features/users/users_model.dart';
import 'package:users_api/features/users/users_screen.dart';

// The composition root: the only file that says http.Client().
void main() => runApp(
  ChangeNotifierProvider(
    create: (_) => UsersModel(UserRepository(ApiClient(http.Client())))..load(),
    child: const App(),
  ),
);

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Users',
    theme: ThemeData(colorSchemeSeed: Colors.indigo),
    home: const UsersScreen(),
  );
}
