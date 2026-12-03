import 'package:flutter/material.dart';
import 'package:users_api/core/widgets/message_view.dart';

/// Bad JSON is a bug report, not a Retry.
class GenericError extends StatelessWidget {
  const GenericError({super.key});

  @override
  Widget build(BuildContext context) =>
      const MessageView(message: 'Something went wrong on our side');
}
