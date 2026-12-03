import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:users_api/core/widgets/loading_view.dart';
import 'package:users_api/features/settings/settings_model.dart';
import 'package:users_api/features/settings/settings_screen.dart';
import 'package:users_api/features/users/new_user_screen.dart';
import 'package:users_api/features/users/users_model.dart';
import 'package:users_api/features/users/widgets/city_filter_row.dart';
import 'package:users_api/features/users/widgets/empty_view.dart';
import 'package:users_api/features/users/widgets/offline_banner.dart';
import 'package:users_api/features/users/widgets/user_list.dart';
import 'package:users_api/features/users/widgets/users_error_view.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.watch<UsersModel>();
    final city = context.watch<SettingsModel>().city;
    final users = m.inCity(city);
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
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const NewUserScreen())),
        child: const Icon(Icons.person_add),
      ),
      body: m.loading && m.items.isEmpty
          ? const LoadingView()
          : switch (m.error) {
              final error? => UsersErrorView(error, onRetry: m.load),
              null => Column(
                children: [
                  if (m.fromCache) OfflineBanner(onRetry: m.load),
                  if (city != null)
                    CityFilterRow(
                      city,
                      onClear: () =>
                          context.read<SettingsModel>().setCity(null),
                    ),
                  Expanded(
                    child: users.isEmpty
                        ? EmptyView(city: city)
                        : UserList(users, onRefresh: m.load),
                  ),
                ],
              ),
            },
    );
  }
}
