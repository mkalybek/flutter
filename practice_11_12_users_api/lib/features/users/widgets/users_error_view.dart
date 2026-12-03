import 'package:flutter/material.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/core/widgets/generic_error.dart';
import 'package:users_api/core/widgets/message_view.dart';
import 'package:users_api/core/widgets/offline.dart';
import 'package:users_api/core/widgets/server_error.dart';

/// One view per failure. Exhaustive: ApiException is sealed, so a new
/// subtype is a compile error here, not a blank screen.
class UsersErrorView extends StatelessWidget {
  const UsersErrorView(this.error, {super.key, required this.onRetry});

  final ApiException error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => switch (error) {
    NoConnectionException() => Offline(onRetry: onRetry),
    NotFoundException() ||
    UnauthorizedException() => const MessageView(message: 'Not available'),
    ServerException(:final status) => ServerError(status, onRetry: onRetry),
    BadResponseException() => const GenericError(),
  };
}
