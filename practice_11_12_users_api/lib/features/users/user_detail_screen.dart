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
          // Taps do nothing yet: Practice 12 adds url_launcher.
          ListTile(
            title: const Text('Phone'),
            subtitle: Text(user.phone),
            onTap: () {},
          ),
          ListTile(
            title: const Text('Website'),
            subtitle: Text(user.website ?? '—'),
            onTap: () {},
          ),
          ListTile(
            title: const Text('Address'),
            subtitle: Text('${a.street}, ${a.suite}, ${a.city} ${a.zipcode}'),
          ),
          ListTile(
            title: const Text('Location'),
            subtitle: Text('${a.geo.lat}, ${a.geo.lng}'),
          ),
          ListTile(
            title: Text(user.company.name),
            subtitle: Text(user.company.catchPhrase),
          ),
        ],
      ),
    );
  }
}
