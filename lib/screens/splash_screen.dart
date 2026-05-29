import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../utils/app_theme.dart';
import '../utils/app_router.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1000));
    _scale = Tween<double>(begin: 0.6, end: 1.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut));
    _fade = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeIn));
    _ctrl.forward();
    _navigate();
  }

  void _navigate() async {
    await Future.delayed(const Duration(milliseconds: 2200));
    if (!mounted) return;

    final auth = context.read<AuthProvider>();
    // Wait until auth state is resolved
    if (auth.status == AuthStatus.initial) {
      await Future.delayed(const Duration(milliseconds: 500));
    }

    if (!mounted) return;
    final destination = auth.isAuthenticated
        ? AppRouter.home
        : AppRouter.login;
    Navigator.of(context).pushReplacementNamed(destination);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (_, __) => Opacity(
            opacity: _fade.value,
            child: Transform.scale(
              scale: _scale.value,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 110, height: 110,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.12),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.accent, width: 2),
                    ),
                    child: Center(
                      child: Text('TSH',
                          style: GoogleFonts.cormorantGaramond(
                              fontSize: 32, fontWeight: FontWeight.w700,
                              color: AppColors.accent, letterSpacing: 2)),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text('THE STYLE HUB',
                      style: GoogleFonts.cormorantGaramond(
                          fontSize: 28, fontWeight: FontWeight.w700,
                          color: Colors.white, letterSpacing: 4)),
                  const SizedBox(height: 10),
                  Container(width: 56, height: 2, color: AppColors.accent),
                  const SizedBox(height: 10),
                  Text('Elevate Your Style',
                      style: GoogleFonts.jost(
                          fontSize: 13, fontWeight: FontWeight.w300,
                          color: Colors.white.withOpacity(0.7),
                          letterSpacing: 2)),
                  const SizedBox(height: 70),
                  SizedBox(
                    width: 22, height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.accent.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
