import 'package:flutter/material.dart';

class TextHeroIllustration extends StatelessWidget {
  const TextHeroIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      height: 160,
      child: Image.asset(
        'assets/translate.png',
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
      ),
    );
  }
}

class VoiceHeroIllustration extends StatelessWidget {
  final double amplitude;
  final bool isActive;

  const VoiceHeroIllustration({
    super.key,
    required this.amplitude,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    const base = [
      12.0,
      20.0,
      32.0,
      44.0,
      58.0,
      74.0,
      90.0,
      104.0,
      120.0,
      128.0,
      120.0,
      104.0,
      90.0,
      74.0,
      58.0,
      44.0,
      32.0,
      20.0,
      12.0,
    ];
    final scale = isActive ? 0.45 + (amplitude / 14).clamp(0.0, 0.7) : 0.34;

    return SizedBox(
      width: 240,
      height: 170,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 168,
            height: 168,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  Colors.white.withValues(alpha: 0.16),
                  Colors.white.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(base.length, (index) {
              final h = (base[index] * scale).clamp(14.0, 84.0);
              return AnimatedContainer(
                duration: const Duration(milliseconds: 80),
                margin: const EdgeInsets.symmetric(horizontal: 1.8),
                width: 4,
                height: h,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: isActive ? 0.96 : 0.72),
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class CameraHeroIllustration extends StatelessWidget {
  const CameraHeroIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      height: 160,
      child: Image.asset(
        'assets/camera.png',
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
      ),
    );
  }
}

class ImportHeroIllustration extends StatelessWidget {
  const ImportHeroIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      height: 160,
      child: Image.asset(
        'assets/camera_translate.png',
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
      ),
    );
  }
}
