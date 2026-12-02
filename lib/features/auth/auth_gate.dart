import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/api_log_provider.dart';

/// Simple email + password gate.
/// Expand later with phone OTP, Google, Apple, etc.
class AuthGate extends ConsumerStatefulWidget {
  const AuthGate({super.key});

  @override
  ConsumerState<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends ConsumerState<AuthGate> {
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLogin = true;
  bool _loading = false;
  String? _error;
  String? _info;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
      _info = null;
    });

    try {
      final client = ref.read(supabaseClientProvider);
      final logs = ref.read(apiLogProvider);
      if (_isLogin) {
        await logs.run(
          'Logging in',
          () => client.auth.signInWithPassword(
            email: _emailCtrl.text.trim(),
            password: _passwordCtrl.text,
          ),
        );
      } else {
        final res = await logs.run(
          'Registering user',
          () => client.auth.signUp(
            email: _emailCtrl.text.trim(),
            password: _passwordCtrl.text,
          ),
        );
        // Email confirmation enabled → no session yet
        if (res.session == null) {
          setState(() {
            _info =
                'Check your email to confirm your account, then sign in.';
            _isLogin = true;
          });
          return;
        }
      }

      await ref.read(authProvider.notifier).initialize();
      if (!mounted) return;

      final auth = ref.read(authProvider);
      if (!auth.isAuthenticated) {
        setState(() => _error = 'Signed up — please confirm your email.');
        return;
      }

      Navigator.of(context).pushReplacementNamed(
        auth.isProfileComplete ? AppRouter.matching : AppRouter.profileEdit,
      );
    } on AuthException catch (e) {
      setState(() => _error = e.message);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Gap(40),
                Text(
                  _isLogin ? 'Welcome back' : 'Join Seven Years',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primary,
                  ),
                ),
                const Gap(8),
                Text(
                  _isLogin
                      ? 'Sign in to continue your journey'
                      : 'Create an account to start matching in faith',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.grey[600],
                      ),
                ),
                const Gap(40),
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Required';
                    if (!v.contains('@')) return 'Enter a valid email';
                    return null;
                  },
                ),
                const Gap(16),
                TextFormField(
                  controller: _passwordCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    prefixIcon: Icon(Icons.lock_outline_rounded),
                  ),
                  validator: (v) {
                    if (v == null || v.length < 6) {
                      return 'Minimum 6 characters';
                    }
                    return null;
                  },
                ),
                if (_error != null) ...[
                  const Gap(16),
                  Text(_error!, style: const TextStyle(color: AppTheme.error)),
                ],
                if (_info != null) ...[
                  const Gap(16),
                  Text(_info!, style: TextStyle(color: Colors.grey[700])),
                ],
                const Gap(28),
                ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : Text(_isLogin ? 'Sign In' : 'Create Account'),
                ),
                const Gap(16),
                TextButton(
                  onPressed: () => setState(() {
                    _isLogin = !_isLogin;
                    _error = null;
                    _info = null;
                  }),
                  child: Text(
                    _isLogin
                        ? "Don't have an account? Sign up"
                        : 'Already have an account? Sign in',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
