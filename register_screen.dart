// lib/screens/register_screen.dart
import 'package:flutter/material.dart';
import 'db_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameCtrl    = TextEditingController();
  final _surnameCtrl = TextEditingController();
  final _handleCtrl  = TextEditingController();
  final _passCtrl    = TextEditingController();
  String? _errorMsg;
  bool _loading = false;

  Future<void> _doRegister() async {
    setState(() { _errorMsg = null; _loading = true; });

    final err = await DbService.registerAttempt(
      _nameCtrl.text.trim(),
      _surnameCtrl.text.trim(),
      _handleCtrl.text.trim(),
      _passCtrl.text,
    );

    setState(() => _loading = false);

    if (err != null) {
      setState(() => _errorMsg = err);
      return;
    }

    if (!mounted) return;
    // Success – go back to login
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Registration successful! Please log in.')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _surnameCtrl,
                decoration: const InputDecoration(labelText: 'Surname'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _handleCtrl,
                decoration: const InputDecoration(labelText: 'LoginHandle'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passCtrl,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password'),
              ),

              if (_errorMsg != null) ...[
                const SizedBox(height: 12),
                Text(
                  _errorMsg!,
                  style: TextStyle(color: cs.error, fontSize: 13),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 28),

              _loading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: _doRegister,
                      child: const Text('Register'),
                    ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('To Log In'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
