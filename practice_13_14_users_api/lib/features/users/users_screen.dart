import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/settings/settings_screen.dart';
import 'package:users_api/features/users/user_detail_screen.dart';
import 'package:users_api/features/users/users_model.dart';
import 'package:users_api/utils.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<UsersModel>();
    final textTheme = Theme.of(context).textTheme;
    final error = model.error;
    final Widget body;
    if (model.loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (error != null) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(switch (error) {
                NoConnectionException() => 'No connection',
                UnauthorizedException() => 'Please sign in again',
                NotFoundException() => 'Not found',
                ClientErrorException(:final statusCode) =>
                  'Request rejected ($statusCode)',
                ServerException(:final statusCode) =>
                  'Server error ($statusCode)',
                BadResponseException() => 'Unexpected data from the server',
              }, style: textTheme.titleMedium),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: context.read<UsersModel>().load,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    } else if (model.visible.isEmpty) {
      body = Center(child: Text('No users match', style: textTheme.bodyLarge));
    } else {
      body = ListView.builder(
        itemCount: model.visible.length,
        itemBuilder: (context, i) {
          final user = model.visible[i];
          return ListTile(
            leading: CircleAvatar(child: Text(initialsOf(user.name))),
            title: Text(user.name),
            subtitle: Text(user.email),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => UserDetailScreen(user: user),
              ),
            ),
          );
        },
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Text(
              '${model.items.length} users',
              style: textTheme.headlineSmall,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Filter by name',
              ),
              onChanged: context.read<UsersModel>().search,
            ),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}
