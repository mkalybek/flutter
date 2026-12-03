import 'dart:io';

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:wishlist/core/app/routes.dart';
import 'package:wishlist/features/auth/auth_model.dart';
import 'package:wishlist/features/catalogue/catalogue_model.dart';
import 'package:wishlist/features/settings/profile_photo.dart';
import 'package:wishlist/features/settings/settings_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final photo = settings.photoPath;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          ListTile(
            leading: CircleAvatar(
              backgroundImage: photo == null ? null : FileImage(File(photo)),
              child: photo == null ? const Icon(Icons.person) : null,
            ),
            title: const Text('Profile photo'),
            subtitle: const Text('Tap to take a new one'),
            onTap: () => _takePhoto(context),
          ),
          SwitchListTile(
            title: const Text('Dark mode'),
            value: settings.dark,
            onChanged: context.read<SettingsModel>().setDark,
          ),
          ListTile(
            title: const Text('Default catalogue sort'),
            trailing: DropdownButton<String>(
              value: settings.sortBy,
              items: [
                for (final s in SettingsModel.sortOptions)
                  DropdownMenuItem(value: s, child: Text(s)),
              ],
              onChanged: (value) {
                if (value == null) return;
                context.read<SettingsModel>().setSortBy(value);
                context.read<CatalogueModel>().sort(value);
              },
            ),
          ),
          ListTile(
            title: const Text('About'),
            onTap: () => Navigator.pushNamed(context, Routes.about),
          ),
          ListTile(
            title: const Text('Sign out'),
            leading: const Icon(Icons.logout),
            onTap: () => _signOut(context),
          ),
        ],
      ),
    );
  }

  Future<void> _signOut(BuildContext context) async {
    final navigator = Navigator.of(context);
    await context.read<AuthModel>().signOut();
    await navigator.pushNamedAndRemoveUntil(Routes.login, (_) => false);
  }

  /// R31: ask at the tap, handle every status.
  Future<void> _takePhoto(BuildContext context) async {
    final settings = context.read<SettingsModel>();
    final messenger = ScaffoldMessenger.of(context);
    final status = await Permission.camera.request();
    switch (status) {
      case PermissionStatus.granted || PermissionStatus.limited:
        final path = await takeProfilePhoto();
        if (path != null) await settings.setPhotoPath(path);
      case PermissionStatus.denied || PermissionStatus.provisional:
        messenger.showSnackBar(
          const SnackBar(content: Text('The camera is needed for a photo')),
        );
      case PermissionStatus.restricted:
        messenger.showSnackBar(
          const SnackBar(content: Text('The camera is blocked on this device')),
        );
      case PermissionStatus.permanentlyDenied:
        if (!context.mounted) return;
        final open = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Camera is off'),
            content: const Text(
              'Allow the camera in Settings to take a photo.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Not now'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Open Settings'),
              ),
            ],
          ),
        );
        if (open ?? false) await openAppSettings();
    }
  }
}
