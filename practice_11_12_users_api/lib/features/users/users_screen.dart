import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/core/widgets/generic_error.dart';
import 'package:users_api/core/widgets/loading_view.dart';
import 'package:users_api/core/widgets/message_view.dart';
import 'package:users_api/core/widgets/offline.dart';
import 'package:users_api/core/widgets/server_error.dart';
import 'package:users_api/features/settings/settings_model.dart';
import 'package:users_api/features/settings/settings_screen.dart';
import 'package:users_api/features/users/new_user_screen.dart';
import 'package:users_api/features/users/users_model.dart';
import 'package:users_api/features/users/widgets/offline_banner.dart';
import 'package:users_api/features/users/widgets/user_list.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.watch<UsersModel>();
    final city = context.watch<SettingsModel>().city;
    return Scaffold(
      appBar: AppBar(
        title: Text(city == null ? 'Users' : 'Users in $city'),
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
          // Exhaustive: ApiException is sealed, so there is no default.
          : switch (m.error) {
              null => Column(
                children: [
                  if (m.fromCache) OfflineBanner(onRetry: m.load),
                  Expanded(child: UserList(m.inCity(city), onRefresh: m.load)),
                ],
              ),
              NoConnectionException() => Offline(onRetry: m.load),
              NotFoundException() || UnauthorizedException() =>
                const MessageView(message: 'Not available'),
              ServerException(:final status) => ServerError(
                status,
                onRetry: m.load,
              ),
              BadResponseException() => const GenericError(),
            },
    );
  }
}
