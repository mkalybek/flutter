import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';
import 'package:users_api/features/auth/auth_model.dart';
import 'package:users_api/features/users/user.dart';

class UserDetailScreen extends StatelessWidget {
  const UserDetailScreen({super.key, required this.user});

  final User user;

  /// launchUrl answers false when no app can open the link: say so.
  Future<void> _open(BuildContext context, Uri uri) async {
    final ok = await launchUrl(uri);
    if (ok || !context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('No app can open this')));
  }

  /// Debug only: proves the token exists without ever logging it.
  Future<void> _copyToken(BuildContext context) async {
    // From the model, not the store: a screen does not touch the disk.
    final token = context.read<AuthModel>().token;
    await Clipboard.setData(ClipboardData(text: token ?? ''));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Token copied')));
  }

  @override
  Widget build(BuildContext context) {
    final a = user.address;
    final website = user.website;
    return Scaffold(
      appBar: AppBar(title: Text(user.name)),
      body: ListView(
        children: [
          ListTile(
            title: const Text('Username'),
            subtitle: Text(user.username),
          ),
          ListTile(
            leading: const Icon(Icons.email),
            title: const Text('Email'),
            subtitle: Text(user.email),
            onTap: () =>
                _open(context, Uri(scheme: 'mailto', path: user.email)),
          ),
          ListTile(
            leading: const Icon(Icons.phone),
            title: const Text('Phone'),
            subtitle: Text(user.phone),
            onTap: () =>
                _open(context, Uri(scheme: 'tel', path: user.phoneDigits)),
          ),
          ListTile(
            leading: const Icon(Icons.public),
            title: const Text('Website'),
            subtitle: Text(website ?? '—'),
            onTap: website == null
                ? null
                : () => _open(context, Uri.parse('https://$website')),
          ),
          ListTile(
            title: const Text('Address'),
            subtitle: Text('${a.street}, ${a.suite}, ${a.city} ${a.zipcode}'),
          ),
          ListTile(
            title: const Text('Location'),
            subtitle: Text('${a.geo.lat}, ${a.geo.lng}'),
          ),
          ListTile(
            title: Text(user.company.name),
            subtitle: Text(user.company.catchPhrase),
          ),
          if (kDebugMode)
            TextButton(
              onPressed: () => _copyToken(context),
              child: const Text('Copy token to clipboard (debug)'),
            ),
        ],
      ),
    );
  }
}
