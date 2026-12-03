import 'package:flutter/material.dart';
import 'package:users_api/core/api/api_exception.dart';

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});

  final ApiException error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Exhaustive: no default, a new ApiException subclass will not compile.
          Text(switch (error) {
            NoConnectionException() => 'No connection',
            UnauthorizedException() => 'Please sign in again',
            NotFoundException() => 'Not found',
            ClientErrorException(:final statusCode) =>
              'Request rejected ($statusCode)',
            ServerException(:final statusCode) => 'Server error ($statusCode)',
            BadResponseException() => 'Unexpected data from the server',
          }, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          FilledButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    ),
  );
}
