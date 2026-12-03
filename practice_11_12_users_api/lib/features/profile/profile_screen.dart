import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:users_api/features/profile/open_settings_dialog.dart';
import 'package:users_api/features/settings/settings_model.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  /// Gallery: no runtime permission needed (the system picker asks itself).
  Future<void> _choose(BuildContext context) =>
      _pick(context, ImageSource.gallery);

  /// Camera: asked at the tap, never in initState; all statuses handled.
  Future<void> _take(BuildContext context) async {
    final status = await Permission.camera.request();
    if (!context.mounted) return;
    switch (status) {
      case PermissionStatus.granted || PermissionStatus.limited:
        await _pick(context, ImageSource.camera);
      case PermissionStatus.denied ||
          PermissionStatus.restricted ||
          PermissionStatus.provisional:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Without the camera you can still choose a photo.'),
          ),
        );
      case PermissionStatus.permanentlyDenied:
        final open = await showDialog<bool>(
          context: context,
          builder: (_) => const OpenSettingsDialog(),
        );
        if (open ?? false) await openAppSettings();
    }
  }

  Future<void> _pick(BuildContext context, ImageSource source) async {
    final settings = context.read<SettingsModel>();
    final picked = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1024,
      imageQuality: 85,
    );
    if (picked == null) return; // Cancel
    // Out of the picker's temporary file, into Documents.
    final dir = await getApplicationDocumentsDirectory();
    final file = await File(picked.path).copy('${dir.path}/avatar.jpg');
    await FileImage(file).evict(); // same file name: drop the cached old photo
    await settings.setAvatarPath(file.path);
  }

  @override
  Widget build(BuildContext context) {
    final path = context.watch<SettingsModel>().avatarPath;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: CircleAvatar(
              radius: 64,
              backgroundImage: path == null ? null : FileImage(File(path)),
              child: path == null
                  ? Text(
                      'Me',
                      style: Theme.of(context).textTheme.headlineMedium,
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            icon: const Icon(Icons.photo_library),
            label: const Text('Choose photo'),
            onPressed: () => _choose(context),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            icon: const Icon(Icons.photo_camera),
            label: const Text('Take photo'),
            onPressed: () => _take(context),
          ),
        ],
      ),
    );
  }
}
