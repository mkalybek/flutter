import 'package:flutter/material.dart';

/// Shown only when the list came from the offline cache (R30).
class StaleBanner extends StatelessWidget {
  const StaleBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      color: scheme.tertiaryContainer,
      padding: const EdgeInsets.all(8),
      child: Text(
        'Offline: showing the last saved list',
        textAlign: TextAlign.center,
        style: TextStyle(color: scheme.onTertiaryContainer),
      ),
    );
  }
}
