import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/core/widgets/state_views.dart';
import 'package:users_api/features/users/new_user_screen.dart';
import 'package:users_api/features/users/users_model.dart';
import 'package:users_api/features/users/widgets/user_list.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.watch<UsersModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Users')),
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
              null => UserList(m.items, onRefresh: m.load),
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
