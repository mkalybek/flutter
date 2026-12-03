import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:users_api/core/env.dart';
import 'package:users_api/features/about/about_screen.dart';
import 'package:users_api/features/settings/settings_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Dark mode'),
            value: settings.dark,
            onChanged: context.read<SettingsModel>().setDark,
          ),
          ListTile(
            title: const Text('About'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
            ),
          ),
          // kDebugMode is a const: in release this tile is compiled out.
          if (kDebugMode)
            ListTile(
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
