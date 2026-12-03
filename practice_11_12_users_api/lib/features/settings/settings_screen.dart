import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:users_api/core/env.dart';
import 'package:users_api/features/about/about_screen.dart';
import 'package:users_api/features/auth/auth_model.dart';
import 'package:users_api/features/profile/profile_screen.dart';
import 'package:users_api/features/settings/settings_model.dart';
import 'package:users_api/features/users/users_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final cities = context.watch<UsersModel>().cities;
    final city = cities.contains(settings.city) ? settings.city : null;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          SwitchListTile(
            title: const Text('Dark mode'),
            value: settings.dark,
            onChanged: context.read<SettingsModel>().setDark,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: DropdownButtonFormField<String?>(
              initialValue: city,
              decoration: const InputDecoration(labelText: 'City filter'),
              items: [
                const DropdownMenuItem(child: Text('All cities')),
                for (final c in cities)
                  DropdownMenuItem(value: c, child: Text(c)),
              ],
              onChanged: context.read<SettingsModel>().setCity,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.account_circle),
            title: const Text('Profile photo'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ProfileScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: () {
              final auth = context.read<AuthModel>(); // before we leave
              Navigator.of(context).popUntil((route) => route.isFirst);
              auth.logout(); // App shows the login screen by itself
            },
          ),
          // kDebugMode is a const: in release this tile is compiled out.
          if (kDebugMode)
            ListTile(
              leading: const Icon(Icons.developer_mode),
              title: const Text('Developer: API host'),
              subtitle: Text('${settings.devHost ?? Env.host} (restart)'),
              onTap: () => _pickHost(context),
            ),
        ],
      ),
    );
  }

  Future<void> _pickHost(BuildContext context) async {
    final settings = context.read<SettingsModel>();
    final host = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('API host'),
        children: [
          for (final h in [Env.host, '10.0.2.2:8080', 'example.invalid'])
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, h),
              child: Text(h),
            ),
        ],
      ),
    );
    if (host == null) return;
    await settings.setDevHost(host == Env.host ? null : host);
  }
}
