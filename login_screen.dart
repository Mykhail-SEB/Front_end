// lib/screens/login_screen.dart
import 'package:flutter/material.dart';
import 'db_service.dart';
import 'session.dart';
import 'register_screen.dart';
import 'main_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _loginCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();
  String? _errorMsg;
  bool _loading = false;

  Future<void> _doLogin() async {
    setState(() { _errorMsg = null; _loading = true; });
    final err = await DbService.loginAttempt(
        _loginCtrl.text.trim(), _passwordCtrl.text);
    if (err != null) {
      setState(() { _errorMsg = err; _loading = false; });
      return;
    }
    final info = await DbService.getUserInfo(_loginCtrl.text.trim());
    if (info == null) {
      setState(() { _errorMsg = 'Could not load user data.'; _loading = false; });
      return;
    }
    Session.userID      = info['UserID'];
    Session.name        = info['Name'];
    Session.surname     = info['Surname'];
    Session.balance     = info['Balance'];
    Session.isBanned    = info['IsBanned'];
    Session.canUseApp   = info['canUseApp'];
    Session.isAdmin     = info['IsAdmin'];
    Session.loginHandle = _loginCtrl.text.trim();
    Session.phoneNumber = info['Phone_Number'];

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const MainScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(Icons.directions_car_rounded, size: 60, color: cs.primary),
              const SizedBox(height: 12),
              Text('OOP Rental', textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: cs.onSurface)),
              const SizedBox(height: 6),
              Text('Sign in to continue', textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 40),
              TextField(controller: _loginCtrl,
                  decoration: const InputDecoration(labelText: 'Login'),
                  keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 16),
              TextField(controller: _passwordCtrl, obscureText: true,
                  decoration: const InputDecoration(labelText: 'Password')),
              if (_errorMsg != null) ...[
                const SizedBox(height: 12),
                Text(_errorMsg!, style: TextStyle(color: cs.error, fontSize: 13),
                    textAlign: TextAlign.center),
              ],
              const SizedBox(height: 24),
              _loading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(onPressed: _doLogin, child: const Text('Log In')),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const RegisterScreen())),
                child: const Text('Register')),
            ],
          ),
        ),
      ),
    );
  }
}