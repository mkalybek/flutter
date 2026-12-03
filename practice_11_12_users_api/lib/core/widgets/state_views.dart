import 'package:flutter/material.dart';
import 'package:users_api/core/widgets/message_view.dart';

class Offline extends StatelessWidget {
  const Offline({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) =>
      MessageView(message: 'No connection', onRetry: onRetry);
}

class ServerError extends StatelessWidget {
  const ServerError(this.status, {super.key, required this.onRetry});

  final int status;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) =>
      MessageView(message: 'Server error ($status)', onRetry: onRetry);
}

/// Bad JSON is a bug report, not a Retry.
class GenericError extends StatelessWidget {
  const GenericError({super.key});

  @override
  Widget build(BuildContext context) =>
      const MessageView(message: 'Something went wrong on our side');
}
