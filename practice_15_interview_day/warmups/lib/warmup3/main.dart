// Warm-up 3: a form with two fields, controllers created once and disposed.
// flutter run -t lib/warmup3/main.dart
import 'package:flutter/material.dart';
import 'package:warmups/warmup3/email_rule.dart';

void main() => runApp(const MaterialApp(home: SignUpScreen()));

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_form.currentState?.validate() ?? false)) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Hello, ${_name.text}')));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Sign up')),
    body: Form(
      key: _form,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Name'),
            textInputAction: TextInputAction.next,
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Enter a name' : null,
          ),
          TextFormField(
            controller: _email,
            decoration: const InputDecoration(labelText: 'Email'),
            keyboardType: TextInputType.emailAddress,
            onFieldSubmitted: (_) => _submit(),
            validator: validateEmail,
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _submit, child: const Text('Submit')),
        ],
      ),
    ),
  );
}
