import 'package:flutter/material.dart';
import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/user_detail_screen.dart';

class UserTile extends StatelessWidget {
  const UserTile(this.user, {super.key});

  final User user;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(user.name),
    subtitle: Text('${user.email} · ${user.address.city}'),
    onTap: () => Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => UserDetailScreen(user: user)),
    ),
  );
}
