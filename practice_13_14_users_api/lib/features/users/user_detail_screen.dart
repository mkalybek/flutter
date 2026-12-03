import 'package:flutter/material.dart';
import 'package:users_api/features/users/user.dart';

class UserDetailScreen extends StatelessWidget {
  const UserDetailScreen({super.key, required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    final a = user.address;
    return Scaffold(
      appBar: AppBar(title: Text(user.name)),
      body: ListView(
        children: [
          ListTile(
            title: const Text('Username'),
            subtitle: Text(user.username),
          ),
          ListTile(title: const Text('Email'), subtitle: Text(user.email)),
          ListTile(
            title: const Text('Address'),
            subtitle: Text('${a.street}, ${a.city}'),
          ),
          ListTile(
            title: const Text('Location'),
            subtitle: Text('${a.geo.lat}, ${a.geo.lng}'),
          ),
        ],
      ),
    );
  }
}
