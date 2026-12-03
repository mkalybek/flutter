import 'package:flutter/material.dart';

/// The active city filter, visible on the list and removable in one tap,
/// so a filtered list never looks like missing data.
class CityFilterRow extends StatelessWidget {
  const CityFilterRow(this.city, {super.key, required this.onClear});

  final String city;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
    child: Align(
      alignment: Alignment.centerLeft,
      child: InputChip(label: Text('City: $city'), onDeleted: onClear),
    ),
  );
}
