import 'dart:math';
import 'package:flutter/material.dart';
import 'anime_theme.dart';

class AnimatedAnimeBackground extends StatefulWidget {
  final AnimeTheme theme;
  final bool showParticles;

  const AnimatedAnimeBackground({
    super.key,
    required this.theme,
    required this.showParticles,
  });

  @override
  State<AnimatedAnimeBackground> createState() =>
      _AnimatedAnimeBackgroundState();
}

class _AnimatedAnimeBackgroundState extends State<AnimatedAnimeBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_Particle> _particles;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();

    final rng = Random(42);
    _particles = List.generate(22, (i) {
      return _Particle(
        x: rng.nextDouble(),
        y: rng.nextDouble(),
        size: 3.0 + rng.nextDouble() * 8.0,
        speed: 0.4 + rng.nextDouble() * 0.8,
        sway: 0.02 + rng.nextDouble() * 0.05,
        phase: rng.nextDouble() * pi * 2,
        isPetal: i % 3 == 0,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value * pi * 2;
        final bg = widget.theme.bgColors;
        return Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(sin(t * 0.5) * 0.4, -1.0),
                  end: Alignment(-cos(t * 0.5) * 0.4, 1.0),
                  colors: bg,
                ),
              ),
            ),
            CustomPaint(
              painter: _OrbsAndParticlesPainter(
                progress: _controller.value,
                theme: widget.theme,
                particles: _particles,
                showParticles: widget.showParticles,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Particle {
  final double x;
  final double y;
  final double size;
  final double speed;
  final double sway;
  final double phase;
  final bool isPetal;

  const _Particle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.sway,
    required this.phase,
    required this.isPetal,
  });
}

class _OrbsAndParticlesPainter extends CustomPainter {
  final double progress;
  final AnimeTheme theme;
  final List<_Particle> particles;
  final bool showParticles;

  _OrbsAndParticlesPainter({
    required this.progress,
    required this.theme,
    required this.particles,
    required this.showParticles,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final angle = progress * pi * 2;

    final orb1Center = Offset(
      size.width * (0.2 + 0.16 * sin(angle)),
      size.height * (0.22 + 0.1 * cos(angle)),
    );
    final orb2Center = Offset(
      size.width * (0.82 + 0.12 * cos(angle * 0.9)),
      size.height * (0.48 + 0.14 * sin(angle)),
    );
    final orb3Center = Offset(
      size.width * (0.35 + 0.2 * cos(angle * 0.7)),
      size.height * (0.82 + 0.08 * sin(angle * 1.1)),
    );

    _drawGlowOrb(
      canvas,
      orb1Center,
      size.width * 0.56,
      theme.primary.withValues(alpha: 0.34),
    );
    _drawGlowOrb(
      canvas,
      orb2Center,
      size.width * 0.52,
      theme.secondary.withValues(alpha: 0.30),
    );
    _drawGlowOrb(
      canvas,
      orb3Center,
      size.width * 0.48,
      theme.accent.withValues(alpha: 0.18),
    );

    if (!showParticles) return;

    for (final p in particles) {
      final dy = (p.y + progress * p.speed) % 1.0;
      final dx = (p.x + sin(angle + p.phase) * p.sway).clamp(0.0, 1.0);
      final pos = Offset(dx * size.width, dy * size.height);
      final fade = sin(dy * pi).clamp(0.0, 1.0);

      if (p.isPetal) {
        canvas.save();
        canvas.translate(pos.dx, pos.dy);
        canvas.rotate(angle * p.speed + p.phase);
        final paint = Paint()
          ..color = theme.accent.withValues(alpha: 0.34 * fade)
          ..style = PaintingStyle.fill;
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.size * 1.6,
            height: p.size * 0.9,
          ),
          paint,
        );
        canvas.restore();
      } else {
        final paint = Paint()
          ..color = theme.primary.withValues(alpha: 0.28 * fade)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
        canvas.drawCircle(pos, p.size * 0.55, paint);
      }
    }
  }

  void _drawGlowOrb(Canvas canvas, Offset center, double radius, Color color) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color, color.withValues(alpha: 0.0)],
      ).createShader(rect);
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _OrbsAndParticlesPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.theme.id != theme.id ||
        oldDelegate.showParticles != showParticles;
  }
}
