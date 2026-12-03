import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wishlist/core/app/routes.dart';
import 'package:wishlist/core/widgets/busy_button.dart';
import 'package:wishlist/core/widgets/error_view.dart';
import 'package:wishlist/features/auth/auth_model.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    final ok = await context.read<AuthModel>().signIn(
      _username.text.trim(),
      _password.text,
    );
    if (!ok || !mounted) return;
    await Navigator.pushReplacementNamed(context, Routes.home);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthModel>();
    final error = auth.error;
    return Scaffold(
      appBar: AppBar(title: const Text('Sign in')),
      body: Form(
        key: _form,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            TextFormField(
              controller: _username,
              decoration: const InputDecoration(
                labelText: 'Username',
                helperText: 'dummyjson test user: emilys / emilyspass',
              ),
              textInputAction: TextInputAction.next,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter a username' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _password,
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              validator: (v) =>
                  (v == null || v.length < 4) ? 'At least 4 characters' : null,
            ),
            const SizedBox(height: 24),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(
                  ErrorView.messageFor(error),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            BusyButton(busy: auth.busy, label: 'Sign in', onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
