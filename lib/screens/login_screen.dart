import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/app_colors.dart';
import '../widgets/app_widgets.dart';
import '../widgets/web_responsive_container.dart';
import 'main_navigator.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _loadingSignIn = false;
  bool _loadingSignUp = false;
  String? _error;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit(bool isSignUp) async {
    setState(() {
      isSignUp ? _loadingSignUp = true : _loadingSignIn = true;
      _error = null;
    });
    try {
      if (isSignUp) {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: _emailCtrl.text.trim(),
          password: _passCtrl.text.trim(),
        );
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: _emailCtrl.text.trim(),
          password: _passCtrl.text.trim(),
        );
      }
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainNavigator()),
      );
    } on FirebaseAuthException catch (e) {
      setState(() => _error = _friendlyError(e.code));
    } finally {
      if (mounted) {
        setState(() {
          _loadingSignUp = false;
          _loadingSignIn = false;
        });
      }
    }
  }

  String _friendlyError(String code) {
    switch (code) {
      case 'user-not-found': return 'No account found with this email.';
      case 'wrong-password': return 'Incorrect password. Please try again.';
      case 'email-already-in-use': return 'An account already exists with this email.';
      case 'weak-password': return 'Password must be at least 6 characters.';
      case 'invalid-email': return 'Please enter a valid email address.';
      default: return 'Something went wrong. Please try again.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveShell(
      child: Scaffold(
        backgroundColor: AppColors.bg,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 48),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Logo
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.primary.withOpacity(0.4)),
                  ),
                  child: const Icon(Icons.volunteer_activism_outlined, color: AppColors.primary, size: 28),
                ).animate().fade(duration: 400.ms).slideY(begin: 0.2, end: 0),

                const SizedBox(height: 32),

                // Title
                const Text(
                  'Welcome to Squad',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.textPrimary, letterSpacing: -0.5),
                ).animate().fade(duration: 400.ms, delay: 80.ms).slideY(begin: 0.2, end: 0),
                const SizedBox(height: 8),
                const Text(
                  'Sign in or create an account to start volunteering.',
                  style: TextStyle(fontSize: 15, color: AppColors.textSecondary, height: 1.5),
                ).animate().fade(duration: 400.ms, delay: 120.ms),

                const SizedBox(height: 40),

                // Fields
                AppTextField(
                  controller: _emailCtrl,
                  hint: 'Email address',
                  icon: Icons.mail_outline_rounded,
                  keyboardType: TextInputType.emailAddress,
                ).animate().fade(duration: 400.ms, delay: 160.ms).slideY(begin: 0.1, end: 0),
                const SizedBox(height: 14),
                AppTextField(
                  controller: _passCtrl,
                  hint: 'Password',
                  icon: Icons.lock_outline_rounded,
                  obscure: true,
                ).animate().fade(duration: 400.ms, delay: 200.ms).slideY(begin: 0.1, end: 0),

                if (_error != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.danger.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.danger.withOpacity(0.25)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline, color: AppColors.danger, size: 18),
                        const SizedBox(width: 10),
                        Expanded(child: Text(_error!, style: const TextStyle(color: AppColors.danger, fontSize: 13))),
                      ],
                    ),
                  ).animate().fade(duration: 300.ms).shake(hz: 3, offset: const Offset(4, 0)),
                ],

                const SizedBox(height: 28),

                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'Sign In',
                        onPressed: () => _submit(false),
                        loading: _loadingSignIn,
                      ).animate().fade(duration: 400.ms, delay: 240.ms).slideY(begin: 0.1, end: 0),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: SizedBox(
                        height: 52,
                        child: OutlinedButton(
                          onPressed: _loadingSignUp ? null : () => _submit(true),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.primary),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: _loadingSignUp
                              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary))
                              : const Text('Create Account', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                        ),
                      ).animate().fade(duration: 400.ms, delay: 260.ms).slideY(begin: 0.1, end: 0),
                    )
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
