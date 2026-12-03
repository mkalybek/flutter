import 'package:flutter/material.dart';
import 'package:wishlist/features/wishlist/priority.dart';

class PriorityField extends StatelessWidget {
  const PriorityField({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final Priority value;
  final ValueChanged<Priority> onChanged;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<Priority>(
    initialValue: value,
    decoration: const InputDecoration(labelText: 'Priority'),
    items: [
      for (final p in Priority.values)
        DropdownMenuItem(value: p, child: Text(p.name)),
    ],
    onChanged: (p) => onChanged(p ?? value),
  );
}
