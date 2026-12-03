import 'package:flutter/material.dart';
import 'package:wishlist/core/api/api_exception.dart';

/// Shared by both lists (R21). The switch has no default (R6).
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});

  final ApiException error;
  final VoidCallback onRetry;

  static String messageFor(ApiException error) => switch (error) {
    NoConnectionException() => 'No connection',
    UnauthorizedException() => 'Please sign in again',
    NotFoundException() => 'Not found',
    ClientErrorException(:final message) => message,
    ServerException(:final statusCode) => 'Server error ($statusCode)',
    BadResponseException() => 'Unexpected data from the server',
  };

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            messageFor(error),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    ),
  );
}
