import 'package:flutter/material.dart';
import 'package:users_api/core/widgets/message_view.dart';

/// Nothing to show: say why instead of a blank list.
class EmptyView extends StatelessWidget {
  const EmptyView({super.key, this.city});

  final String? city;

  @override
  Widget build(BuildContext context) =>
      MessageView(message: city == null ? 'No users' : 'No users in $city');
}
