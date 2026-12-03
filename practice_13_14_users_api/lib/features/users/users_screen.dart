import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:users_api/features/settings/settings_screen.dart';
import 'package:users_api/features/users/users_model.dart';
import 'package:users_api/features/users/widgets/empty_view.dart';
import 'package:users_api/features/users/widgets/error_view.dart';
import 'package:users_api/features/users/widgets/user_tile.dart';
import 'package:users_api/features/users/widgets/users_filter.dart';
import 'package:users_api/features/users/widgets/users_header.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<UsersModel>();
    final error = model.error;
    final visible = model.visible;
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
          UsersHeader(count: model.items.length),
          UsersFilter(onChanged: context.read<UsersModel>().search),
          Expanded(
            child: model.loading
                ? const Center(child: CircularProgressIndicator())
                : error != null
                ? ErrorView(
                    error: error,
                    onRetry: context.read<UsersModel>().load,
                  )
                : visible.isEmpty
                ? const EmptyView(message: 'No users match')
                : ListView.builder(
                    itemCount: visible.length,
                    itemBuilder: (_, i) => UserTile(user: visible[i]),
                  ),
          ),
        ],
      ),
    );
  }
}
