import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../services/storage_service.dart';
import '../theme.dart';
import '../widgets/background_wrapper.dart';
import 'profile_setup_screen.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _starController;

  @override
  void initState() {
    super.initState();
    _starController = AnimationController(vsync: this, duration: const Duration(seconds: 3))
      ..repeat();
    Future.delayed(Duration.zero, () {
      context.read<StorageService>().loadProfile();
    });
  }

  @override
  void dispose() {
    _starController.dispose();
    super.dispose();
  }

  void _onStart() {
    final profile = context.read<StorageService>().profile;
    if (profile != null) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const HomeScreen(),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 500),
        ),
      );
    } else {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const ProfileSetupScreen(),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 500),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BackgroundWrapper(
      useSafeArea: true,
      child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(flex: 2),

              // ── Floating stars ─────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: ['⭐', '🌟', '✨'].asMap().entries.map((e) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(e.value, style: const TextStyle(fontSize: 28))
                        .animate(onPlay: (c) => c.repeat(reverse: true))
                        .moveY(begin: 0, end: -10, duration: (1500 + e.key * 200).ms, curve: Curves.easeInOut),
                  );
                }).toList(),
              ),

              const SizedBox(height: 10),

              // ── App Title ─────────────────────────────────────────
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Color(0xFF4DC9F6), Color(0xFFC44DFF), Color(0xFFFF6B9D)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ).createShader(bounds),
                child: Text(
                  'MathKids',
                  style: AppTheme.titleStyle.copyWith(
                    fontSize: 62,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 2,
                  ),
                ),
              ).animate()
               .scale(duration: 700.ms, curve: Curves.elasticOut)
               .fadeIn(duration: 500.ms),

              // ── Tagline ───────────────────────────────────────────
              Text(
                'Learn • Play • Grow! 🚀',
                style: AppTheme.bodyStyle.copyWith(
                  fontSize: 18,
                  color: AppTheme.slate800.withOpacity(0.65),
                  letterSpacing: 0.5,
                ),
              ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.3, end: 0),

              const SizedBox(height: 36),

              // ── Logo ─────────────────────────────────────────────
              Stack(
                alignment: Alignment.center,
                children: [
                  // Outer glow ring
                  Container(
                    width: 210,
                    height: 210,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const SweepGradient(
                        colors: [Color(0xFF4DC9F6), Color(0xFFC44DFF), Color(0xFFFF6B9D), Color(0xFFFFD93D), Color(0xFF57D163), Color(0xFF4DC9F6)],
                      ),
                    ),
                  ).animate(onPlay: (c) => c.repeat())
                   .rotate(duration: 4.seconds, curve: Curves.linear),

                  // White ring background
                  Container(
                    width: 195,
                    height: 195,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),

                  // Logo image
                  ClipOval(
                    child: Container(
                      width: 175,
                      height: 175,
                      color: Colors.white,
                      padding: const EdgeInsets.all(12),
                      child: Image.asset(
                        'assets/images/logo.jpg',
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Center(
                          child: Text('🎓', style: TextStyle(fontSize: 80)),
                        ),
                      ),
                    ),
                  ),
                ],
              ).animate(delay: 200.ms)
               .scale(duration: 700.ms, curve: Curves.elasticOut)
               .fadeIn(duration: 500.ms),

              const SizedBox(height: 52),

              // ── Play Button ───────────────────────────────────────
              GestureDetector(
                onTap: _onStart,
                child: Container(
                  width: 240,
                  height: 66,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF6B9D), Color(0xFFC44DFF)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(33),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFF6B9D).withOpacity(0.55),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('🎮', style: TextStyle(fontSize: 26)),
                      const SizedBox(width: 10),
                      Text(
                        "Let's Play!",
                        style: AppTheme.buttonTextStyle.copyWith(fontSize: 24),
                      ),
                    ],
                  ),
                )
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .moveY(begin: 0, end: -6, duration: 1.2.seconds, curve: Curves.easeInOut),
              ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.4, end: 0, duration: 600.ms, curve: Curves.easeOut),

              const Spacer(flex: 2),

              // ── Bottom emoji row ──────────────────────────────────
              Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: ['🔢', '➕', '🎯', '🏆', '🎨', '🧩']
                      .asMap()
                      .entries
                      .map((e) => Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Text(e.value, style: const TextStyle(fontSize: 22))
                                .animate(onPlay: (c) => c.repeat(reverse: true))
                                .moveY(begin: 0, end: -8, duration: (1000 + e.key * 150).ms, curve: Curves.easeInOut),
                          ))
                      .toList(),
                ),
              ).animate().fadeIn(delay: 800.ms),
            ],
          ),  // Column
        ),    // Center
      );      // BackgroundWrapper
  }
}
