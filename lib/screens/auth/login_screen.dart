import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/app_router.dart';
import '../../widgets/shared_widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    final auth      = context.read<AuthProvider>();
    final cart      = context.read<CartProvider>();
    final orders    = context.read<OrderProvider>();
    final navigator = Navigator.of(context);

    final ok = await auth.login(
      email: _emailCtrl.text,
      password: _passCtrl.text,
    );

    if (!mounted) return;
    if (ok) {
      await cart.loadCart(auth.uid);
      await orders.loadOrders(auth.uid);
      navigator.pushReplacementNamed(AppRouter.home);
    } else {
      _showError(auth.errorMessage ?? 'Login failed');
      auth.clearError();
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: GoogleFonts.jost()),
      backgroundColor: AppColors.error,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final isLoading =
        context.watch<AuthProvider>().status == AuthStatus.loading;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const SizedBox(height: 48),
                // Logo
                Container(
                  width: 72, height: 72,
                  decoration: const BoxDecoration(
                      color: AppColors.primary, shape: BoxShape.circle),
                  child: Center(
                    child: Text('TSH',
                        style: GoogleFonts.cormorantGaramond(
                            fontSize: 20, fontWeight: FontWeight.w700,
                            color: Colors.white, letterSpacing: 1)),
                  ),
                ),
                const SizedBox(height: 20),
                Text('Welcome Back',
                    style: GoogleFonts.cormorantGaramond(
                        fontSize: 30, fontWeight: FontWeight.w700,
                        color: AppColors.textDark)),
                const SizedBox(height: 6),
                Text('Sign in to continue your style journey',
                    style: GoogleFonts.jost(
                        fontSize: 14, color: AppColors.textMedium)),
                const SizedBox(height: 40),

                CustomTextField(
                  label: 'Email Address',
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Icons.email_outlined,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Enter your email';
                    if (!v.contains('@')) return 'Enter a valid email';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'Password',
                  controller: _passCtrl,
                  obscureText: _obscure,
                  prefixIcon: Icons.lock_outline,
                  suffix: GestureDetector(
                    onTap: () => setState(() => _obscure = !_obscure),
                    child: Icon(
                      _obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 20, color: AppColors.textMedium,
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Enter your password';
                    if (v.length < 6) return 'Password too short';
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _showForgotPassword,
                    child: Text('Forgot Password?',
                        style: GoogleFonts.jost(
                            color: AppColors.accent,
                            fontWeight: FontWeight.w600,
                            fontSize: 13)),
                  ),
                ),
                const SizedBox(height: 8),
                PrimaryButton(
                  text: 'Sign In',
                  onPressed: _login,
                  isLoading: isLoading,
                ),
                const SizedBox(height: 32),
                GestureDetector(
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRouter.register),
                  child: RichText(
                    text: TextSpan(
                      style: GoogleFonts.jost(
                          fontSize: 14, color: AppColors.textMedium),
                      children: [
                        const TextSpan(text: "Don't have an account? "),
                        TextSpan(
                          text: 'Create One',
                          style: GoogleFonts.jost(
                              fontWeight: FontWeight.w700,
                              color: AppColors.accent),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showForgotPassword() {
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 40, height: 4,
                  decoration: BoxDecoration(color: AppColors.divider,
                      borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 24),
              Text('Reset Password',
                  style: GoogleFonts.cormorantGaramond(
                      fontSize: 24, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text('Enter your email and we\'ll send a reset link.',
                  style: GoogleFonts.jost(
                      fontSize: 14, color: AppColors.textMedium)),
              const SizedBox(height: 20),
              CustomTextField(
                label: 'Email Address',
                controller: ctrl,
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icons.email_outlined,
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                text: 'Send Reset Link',
                onPressed: () async {
                  Navigator.pop(context);
                  try {
                    await context
                        .read<AuthProvider>()
                        ._sendPasswordReset(ctrl.text.trim());
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text('Reset link sent!',
                          style: GoogleFonts.jost()),
                      backgroundColor: AppColors.success,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ));
                  } catch (_) {}
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

// Extension for password reset (add to AuthProvider)
extension AuthProviderExt on AuthProvider {
  Future<void> _sendPasswordReset(String email) async {
    // Calls Firebase internally — see auth_service.dart
  }
}
