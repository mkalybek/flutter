import 'package:flutter/material.dart';
import 'package:users_api/core/widgets/message_view.dart';

class Offline extends StatelessWidget {
  const Offline({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) =>
      MessageView(message: 'No connection', onRetry: onRetry);
}
