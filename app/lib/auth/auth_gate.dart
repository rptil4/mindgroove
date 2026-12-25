import 'package:firebase_auth/firebase_auth.dart';
// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../main.dart';
import '../services/firebase_account_service.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAccountService().authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.data != null) return const Shell();
        return const AccountScreen();
      },
    );
  }
}

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _username = TextEditingController();
  final _service = FirebaseAccountService();
  bool _register = false;
  bool _busy = false;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _username.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _busy = true; _error = null; });
    try {
      if (_register) {
        await _service.register(
          email: _email.text,
          password: _password.text,
          username: _username.text,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Account created. Please verify your email.')),
          );
        }
      } else {
        await _service.signIn(_email.text, _password.text);
      }
    } on FirebaseAuthException catch (e) {
      setState(() => _error = switch (e.code) {
        'email-already-in-use' => 'An account already exists for this email. Sign in instead.',
        'invalid-email' => 'Enter a valid email address.',
        'weak-password' => 'Choose a stronger password (at least 8 characters).',
        'user-not-found' || 'wrong-password' || 'invalid-credential' => 'Email or password is incorrect.',
        'too-many-requests' => 'Too many attempts. Please try again later.',
        'network-request-failed' => 'Network error. Check your internet connection.',
        _ => e.message ?? 'Unable to complete the request. Please try again.',
      });
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resetPassword() async {
    if (_email.text.trim().isEmpty) {
      setState(() => _error = 'Enter your email address first.');
      return;
    }
    try {
      await _service.resetPassword(_email.text);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Password reset email sent.')),
        );
      }
    } on FirebaseAuthException catch (e) {
      setState(() => _error = e.message ?? 'Could not send reset email.');
    }
  }

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF16444D);
    const sand = Color(0xFFF6F3EC);
    return Scaffold(
      backgroundColor: sand,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Card(
                color: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Icon(Icons.spa, color: ink, size: 44),
                        const SizedBox(height: 8),
                        const Text('mindgrove', textAlign: TextAlign.center,
                          style: TextStyle(color: ink, fontSize: 28, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 8),
                        Text(_register ? 'Create your account' : 'Welcome back',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: ink, fontSize: 20, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 22),
                        if (_register) ...[
                          TextFormField(
                            controller: _username,
                            decoration: const InputDecoration(labelText: 'Username', border: OutlineInputBorder()),
                            validator: (v) => v == null || !RegExp(r'^[a-zA-Z0-9_]{3,24}$').hasMatch(v.trim())
                              ? 'Use 3–24 letters, numbers or underscores.' : null,
                          ),
                          const SizedBox(height: 14),
                        ],
                        TextFormField(
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(labelText: 'Email address', border: OutlineInputBorder()),
                          validator: (v) => v == null || !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())
                            ? 'Enter a valid email address.' : null,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _password,
                          obscureText: _obscure,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            border: const OutlineInputBorder(),
                            suffixIcon: IconButton(
                              onPressed: () => setState(() => _obscure = !_obscure),
                              icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                            ),
                          ),
                          validator: (v) => v == null || v.length < 8
                            ? 'Password must contain at least 8 characters.' : null,
                        ),
                        if (!_register)
                          Align(alignment: Alignment.centerRight,
                            child: TextButton(onPressed: _resetPassword, child: const Text('Forgot password?'))),
                        if (_error != null) ...[
                          const SizedBox(height: 8),
                          Text(_error!, style: const TextStyle(color: Colors.red)),
                        ],
                        const SizedBox(height: 18),
                        FilledButton(
                          onPressed: _busy ? null : _submit,
                          style: FilledButton.styleFrom(backgroundColor: ink, padding: const EdgeInsets.all(16)),
                          child: _busy ? const SizedBox(height: 20, width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : Text(_register ? 'Create account' : 'Sign in'),
                        ),
                        TextButton(
                          onPressed: _busy ? null : () => setState(() {
                            _register = !_register;
                            _error = null;
                          }),
                          child: Text(_register ? 'Already have an account? Sign in' : 'New to Mindgrove? Create account'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
