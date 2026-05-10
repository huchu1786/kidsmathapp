import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:math';

class BackgroundWrapper extends StatelessWidget {
  final Widget child;
  final bool useSafeArea;

  const BackgroundWrapper({
    Key? key,
    required this.child,
    this.useSafeArea = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // ── Gorgeous gradient background ─────────────────────────────
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFE8F5FF), // Very soft sky blue
                    Color(0xFFF1E6FF), // Soft lavender
                    Color(0xFFE8FFF0), // Soft mint
                    Color(0xFFFFFBE8), // Soft lemon
                  ],
                  stops: [0.0, 0.33, 0.66, 1.0],
                ),
              ),
            ),
          ),

          // ── Animated floating blobs ──────────────────────────────────
          Positioned(
            top: -120, left: -100,
            child: _blob(const Color(0xFF4DC9F6), 350),
          ).animate(onPlay: (c) => c.repeat(reverse: true))
           .moveY(begin: 0, end: 50, duration: 6.seconds, curve: Curves.easeInOut),

          Positioned(
            top: 50, right: -120,
            child: _blob(const Color(0xFFC44DFF), 280),
          ).animate(onPlay: (c) => c.repeat(reverse: true))
           .moveY(begin: 0, end: -40, duration: 5.seconds, curve: Curves.easeInOut),

          Positioned(
            top: 400, left: -80,
            child: _blob(const Color(0xFF57D163), 200),
          ).animate(onPlay: (c) => c.repeat(reverse: true))
           .moveX(begin: 0, end: 45, duration: 7.seconds, curve: Curves.easeInOut),

          Positioned(
            bottom: 100, right: -90,
            child: _blob(const Color(0xFFFFD93D), 240),
          ).animate(onPlay: (c) => c.repeat(reverse: true))
           .moveY(begin: 0, end: -50, duration: 4.5.seconds, curve: Curves.easeInOut),

          Positioned(
            bottom: -80, left: 20,
            child: _blob(const Color(0xFFFF6B9D), 180),
          ).animate(onPlay: (c) => c.repeat(reverse: true))
           .moveX(begin: 0, end: 35, duration: 6.5.seconds, curve: Curves.easeInOut),

          // ── Floating Math Particles ──────────────────────────────────
          ..._buildParticles(),

          // ── Content ──────────────────────────────────────────────────
          Positioned.fill(
            child: useSafeArea ? SafeArea(child: child) : child,
          ),
        ],
      ),
    );
  }

  Widget _blob(Color color, double size) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        color: color.withOpacity(0.25),
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: color.withOpacity(0.15), blurRadius: 60, spreadRadius: 30)],
      ),
    );
  }

  List<Widget> _buildParticles() {
    final random = Random(42); // Fixed seed for stable UI
    final List<Widget> particles = [];
    final symbols = ['+', '-', '×', '÷', '=', '⭐', '✨', '🎈'];
    final colors = [
      Color(0xFF4DC9F6).withOpacity(0.4),
      Color(0xFFC44DFF).withOpacity(0.4),
      Color(0xFF57D163).withOpacity(0.4),
      Color(0xFFFFD93D).withOpacity(0.5),
      Color(0xFFFF6B9D).withOpacity(0.4),
    ];

    for (int i = 0; i < 15; i++) {
      double left = random.nextDouble() * 400;
      double top = random.nextDouble() * 800;
      int duration = 4000 + random.nextInt(6000);
      int delay = random.nextInt(2000);
      double yOffset = 20 + random.nextDouble() * 40;
      double rotation = random.nextDouble() * 2 * pi;
      double size = 18 + random.nextDouble() * 24;

      particles.add(
        Positioned(
          left: left,
          top: top,
          child: Transform.rotate(
            angle: rotation,
            child: Text(
              symbols[random.nextInt(symbols.length)],
              style: TextStyle(
                fontSize: size,
                color: colors[random.nextInt(colors.length)],
                fontWeight: FontWeight.bold,
              ),
            ),
          )
          .animate(onPlay: (c) => c.repeat(reverse: true), delay: delay.ms)
          .moveY(begin: -yOffset/2, end: yOffset/2, duration: duration.ms, curve: Curves.easeInOut)
          .rotate(begin: 0, end: 0.1, duration: (duration*1.5).ms, curve: Curves.easeInOut),
        ),
      );
    }
    return particles;
  }
}
