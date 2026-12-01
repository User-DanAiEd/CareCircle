import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/auth_state.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pwd = TextEditingController();
  bool _busy = false;
  String? _err;

  @override
  Widget build(BuildContext ctx) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Card(
            shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 8,
            child: Padding(
              padding:
              const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
              child: Form(
                key: _formKey,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text('Welcome Back',
                      style: Theme.of(ctx).textTheme.headlineSmall),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _email,
                    decoration: const InputDecoration(labelText: 'E-mail'),
                    validator: (v) =>
                    v != null && v.contains('@') ? null : 'Invalid e-mail',
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _pwd,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Password'),
                    validator: (v) =>
                    v != null && v.length >= 8 ? null : 'Min 8 chars',
                  ),
                  if (_err != null) ...[
                    const SizedBox(height: 12),
                    Text(_err!, style: const TextStyle(color: Colors.red)),
                  ],
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _busy ? null : _submit,
                    child: _busy
                        ? const CircularProgressIndicator()
                        : const SizedBox(
                      width: double.infinity,
                      child:
                      Center(child: Text('Login', style: TextStyle(fontSize: 16))),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () =>
                        Navigator.pushNamed(ctx, '/register'),
                    child: const Text('Create account'),
                  ),
                  const SizedBox(height: 8),
                  const Divider(),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.play_circle_outline),
                    label: const Text('Continue in Demo Mode (Web / Local Test)'),
                    onPressed: _busy
                        ? null
                        : () async {
                            setState(() {
                              _busy = true;
                              _err = null;
                            });
                            await context.read<AuthState>().enterDemoMode();
                            if (mounted) {
                              setState(() => _busy = false);
                            }
                          },
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _err = null;
    });
    final err = await context.read<AuthState>()
        .login(_email.text.trim(), _pwd.text.trim());
    if (err != null) {
      setState(() {
        _err = err;
        _busy = false;
      });
    }
  }
}
