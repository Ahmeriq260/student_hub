import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

/// Decorative background with soft neon orbs — used behind auth screens
/// to give the dark UI depth without being distracting.
class NeonBackground extends StatelessWidget {
  final Widget child;
  const NeonBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.background,
      child: Stack(
        children: [
          // Top-left cyan glow
          Positioned(
            top: -120,
            left: -100,
            child: _Orb(
              color: AppTheme.neonCyan,
              size: 320,
              opacity: 0.18,
            ),
          ),
          // Bottom-right magenta glow
          Positioned(
            bottom: -140,
            right: -120,
            child: _Orb(
              color: AppTheme.neonMagenta,
              size: 360,
              opacity: 0.16,
            ),
          ),
          // Mid purple accent
          Positioned(
            top: 200,
            right: -80,
            child: _Orb(
              color: AppTheme.neonPurple,
              size: 220,
              opacity: 0.12,
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _Orb extends StatelessWidget {
  final Color color;
  final double size;
  final double opacity;

  const _Orb({
    required this.color,
    required this.size,
    required this.opacity,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withOpacity(opacity),
            color.withOpacity(0),
          ],
        ),
      ),
    );
  }
}
