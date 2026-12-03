import 'package:flutter/material.dart';

class UsersFilter extends StatelessWidget {
  const UsersFilter({super.key, required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: TextField(
      decoration: const InputDecoration(
        prefixIcon: Icon(Icons.search),
        hintText: 'Filter by name',
      ),
      onChanged: onChanged,
    ),
  );
}
