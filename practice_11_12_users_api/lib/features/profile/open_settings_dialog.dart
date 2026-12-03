import 'package:flutter/material.dart';

/// Our own dialog for "denied forever": the OS will not ask again, so the only
/// way back is the app's page in Settings. Pops true for "Open settings".
class OpenSettingsDialog extends StatelessWidget {
  const OpenSettingsDialog({super.key});

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Camera is off'),
    content: const Text(
      'You turned the camera off for this app. To take a profile photo, '
      'allow it in Settings.',
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context, false),
        child: const Text('Not now'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, true),
        child: const Text('Open settings'),
      ),
    ],
  );
}
