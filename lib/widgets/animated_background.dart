import 'dart:math';
import 'package:flutter/material.dart';
import 'anime_theme.dart';

enum AnimeWallpaper { sakuraNight, neonCity, auroraSky, sunsetOcean, fireflyForest }

extension AnimeWallpaperInfo on AnimeWallpaper {
  String get label {
    switch (this) {
      case AnimeWallpaper.sakuraNight:
        return 'ليلة ساكورا';
      case AnimeWallpaper.neonCity:
        return 'مدينة نيون';
      case AnimeWallpaper.auroraSky:
        return 'شفق القطب';
      case AnimeWallpaper.sunsetOcean:
        return 'غروب المحيط';
      case AnimeWallpaper.fireflyForest:
        return 'غابة النجوم';
    }
  }

  List<Color> get previewColors {
    switch (this) {
      case AnimeWallpaper.sakuraNight:
        return const [Color(0xFF1A0D2E), Color(0xFF6B2856), Color(0xFFFF88B5)];
      case AnimeWallpaper.neonCity:
        return const [Color(0xFF071326), Color(0xFF1C2366), Color(0xFF38E8FF)];
      case AnimeWallpaper.auroraSky:
        return const [Color(0xFF071724), Color(0xFF12454A), Color(0xFFB48CFF)];
      case AnimeWallpaper.sunsetOcean:
        return const [Color(0xFF280E2E), Color(0xFFA8325A), Color(0xFFFFB26B)];
      case AnimeWallpaper.fireflyForest:
        return const [Color(0xFF08141E), Color(0xFF133638), Color(0xFF7BFFB2)];
    }
  }
}

class AnimatedAnimeBackground extends StatefulWidget {
  final AnimeTheme theme;
  final AnimeWallpaper wallpaper;
  final bool showParticles;

  const AnimatedAnimeBackground({
    super.key,
    required this.theme,
    this.wallpaper = AnimeWallpaper.sakuraNight,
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
  late final List<_Star> _stars;
  late final List<double> _buildings;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    final rng = Random(42);
    _particles = List.generate(26, (i) {
      return _Particle(
        x: rng.nextDouble(),
        y: rng.nextDouble(),
        size: 3.0 + rng.nextDouble() * 8.0,
        speed: 0.4 + rng.nextDouble() * 0.9,
        sway: 0.02 + rng.nextDouble() * 0.05,
        phase: rng.nextDouble() * pi * 2,
      );
    });

    _stars = List.generate(38, (_) {
      return _Star(
        x: rng.nextDouble(),
        y: rng.nextDouble() * 0.62,
        r: 0.8 + rng.nextDouble() * 1.8,
        phase: rng.nextDouble() * pi * 2,
      );
    });

    _buildings = List.generate(18, (_) => 0.14 + rng.nextDouble() * 0.28);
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
        return CustomPaint(
          painter: _AnimeWallpaperPainter(
            progress: _controller.value,
            theme: widget.theme,
            wallpaper: widget.wallpaper,
            particles: _particles,
            stars: _stars,
            buildings: _buildings,
            showParticles: widget.showParticles,
          ),
          size: Size.infinite,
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

  const _Particle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.sway,
    required this.phase,
  });
}

class _Star {
  final double x;
  final double y;
  final double r;
  final double phase;

  const _Star({
    required this.x,
    required this.y,
    required this.r,
    required this.phase,
  });
}

class _AnimeWallpaperPainter extends CustomPainter {
  final double progress;
  final AnimeTheme theme;
  final AnimeWallpaper wallpaper;
  final List<_Particle> particles;
  final List<_Star> stars;
  final List<double> buildings;
  final bool showParticles;

  _AnimeWallpaperPainter({
    required this.progress,
    required this.theme,
    required this.wallpaper,
    required this.particles,
    required this.stars,
    required this.buildings,
    required this.showParticles,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final angle = progress * pi * 2;
    final rect = Offset.zero & size;

    switch (wallpaper) {
      case AnimeWallpaper.sakuraNight:
        _paintSky(canvas, rect, [
          const Color(0xFF140B24),
          const Color(0xFF331542),
          const Color(0xFF5D224E),
        ]);
        _paintStars(canvas, size, angle);
        _paintMoon(canvas, Offset(size.width * 0.78, size.height * 0.19), 42,
            const Color(0xFFFFDCE9));
        _paintHills(canvas, size, const Color(0xFF12081F), 0.78, 22);
        if (showParticles) _paintPetals(canvas, size, angle, const Color(0xFFFF9EC5));
        break;

      case AnimeWallpaper.neonCity:
        _paintSky(canvas, rect, [
          const Color(0xFF060E1F),
          const Color(0xFF141D4B),
          const Color(0xFF281952),
        ]);
        _paintGlowOrb(canvas, Offset(size.width * 0.5, size.height * 0.62),
            size.width * 0.72, const Color(0xFF38E8FF).withValues(alpha: 0.28));
        _paintGlowOrb(canvas, Offset(size.width * 0.2, size.height * 0.26),
            size.width * 0.5, const Color(0xFFFF4FA3).withValues(alpha: 0.22));
        _paintStars(canvas, size, angle);
        _paintCitySkyline(canvas, size);
        if (showParticles) _paintNeonRain(canvas, size);
        break;

      case AnimeWallpaper.auroraSky:
        _paintSky(canvas, rect, [
          const Color(0xFF061321),
          const Color(0xFF0D283B),
          const Color(0xFF141C3B),
        ]);
        _paintStars(canvas, size, angle);
        _paintAuroraRibbons(canvas, size, angle);
        _paintHills(canvas, size, const Color(0xFF060D1A), 0.80, 18);
        if (showParticles) _paintFireflies(canvas, size, angle, const Color(0xFF8CFFEA));
        break;

      case AnimeWallpaper.sunsetOcean:
        _paintSky(canvas, rect, [
          const Color(0xFF240B2C),
          const Color(0xFF7D2553),
          const Color(0xFFE36B5D),
          const Color(0xFFFFBE76),
        ]);
        final sunCenter = Offset(size.width * 0.5, size.height * 0.52);
        _paintGlowOrb(canvas, sunCenter, 130, const Color(0xFFFFE6B3).withValues(alpha: 0.55));
        canvas.drawCircle(
          sunCenter,
          56,
          Paint()..color = const Color(0xFFFFEFCA).withValues(alpha: 0.92),
        );
        _paintOceanWaves(canvas, size, angle);
        if (showParticles) _paintFireflies(canvas, size, angle, const Color(0xFFFFE1A8));
        break;

      case AnimeWallpaper.fireflyForest:
        _paintSky(canvas, rect, [
          const Color(0xFF07131B),
          const Color(0xFF102C33),
          const Color(0xFF16383A),
        ]);
        _paintGlowOrb(canvas, Offset(size.width * 0.35, size.height * 0.35),
            size.width * 0.6, const Color(0xFF56E3A6).withValues(alpha: 0.18));
        _paintStars(canvas, size, angle);
        _paintHills(canvas, size, const Color(0xFF07171B), 0.72, 26);
        _paintPines(canvas, size);
        if (showParticles) _paintFireflies(canvas, size, angle, const Color(0xFFB5FF9E));
        break;
    }

    _paintGlowOrb(
      canvas,
      Offset(size.width * (0.2 + 0.15 * sin(angle)), size.height * 0.25),
      size.width * 0.42,
      theme.primary.withValues(alpha: 0.14),
    );
  }

  void _paintSky(Canvas canvas, Rect rect, List<Color> colors) {
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: colors,
      ).createShader(rect);
    canvas.drawRect(rect, paint);
  }

  void _paintStars(Canvas canvas, Size size, double angle) {
    for (final s in stars) {
      final twinkle = 0.35 + 0.65 * (0.5 + 0.5 * sin(angle * 2 + s.phase));
      final paint = Paint()..color = Colors.white.withValues(alpha: twinkle * 0.8);
      canvas.drawCircle(Offset(s.x * size.width, s.y * size.height), s.r, paint);
    }
  }

  void _paintMoon(Canvas canvas, Offset center, double radius, Color color) {
    _paintGlowOrb(canvas, center, radius * 2.4, color.withValues(alpha: 0.35));
    canvas.drawCircle(center, radius, Paint()..color = color);
  }

  void _paintHills(Canvas canvas, Size size, Color color, double baseY, double amp) {
    final path = Path()..moveTo(0, size.height);
    for (double x = 0; x <= size.width; x += 24) {
      final y = size.height * baseY + sin(x * 0.012) * amp + cos(x * 0.007) * amp * 0.6;
      path.lineTo(x, y);
    }
    path.lineTo(size.width, size.height);
    path.close();
    canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.92));
  }

  void _paintCitySkyline(Canvas canvas, Size size) {
    final w = size.width / buildings.length;
    final bodyPaint = Paint()..color = const Color(0xFF0A0F24).withValues(alpha: 0.95);
    for (int i = 0; i < buildings.length; i++) {
      final h = size.height * buildings[i];
      final left = i * w;
      final top = size.height - h;
      final r = Rect.fromLTWH(left, top, w + 1, h);
      canvas.drawRect(r, bodyPaint);

      final winColor = (i % 2 == 0)
          ? const Color(0xFF38E8FF).withValues(alpha: 0.48)
          : const Color(0xFFFF6EB4).withValues(alpha: 0.48);
      final winPaint = Paint()..color = winColor;
      for (double wy = top + 12; wy < size.height - 20; wy += 16) {
        if (((wy.toInt() + i) % 3) != 0) {
          canvas.drawRect(Rect.fromLTWH(left + w * 0.25, wy, w * 0.2, 5), winPaint);
          canvas.drawRect(Rect.fromLTWH(left + w * 0.58, wy, w * 0.2, 5), winPaint);
        }
      }
    }
  }

  void _paintAuroraRibbons(Canvas canvas, Size size, double angle) {
    for (int band = 0; band < 2; band++) {
      final path = Path();
      final base = size.height * (0.28 + band * 0.14);
      path.moveTo(0, base);
      for (double x = 0; x <= size.width; x += 22) {
        final y = base + sin((x / size.width) * pi * 2 + angle + band * 1.4) * 34;
        path.lineTo(x, y);
      }
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 48
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 26)
        ..color = (band == 0 ? const Color(0xFF4FD1C5) : const Color(0xFFB48CFF))
            .withValues(alpha: 0.36);
      canvas.drawPath(path, paint);
    }
  }

  void _paintOceanWaves(Canvas canvas, Size size, double angle) {
    final waterTop = size.height * 0.62;
    canvas.drawRect(
      Rect.fromLTRB(0, waterTop, size.width, size.height),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF4A1942), Color(0xFF170B26)],
        ).createShader(Rect.fromLTRB(0, waterTop, size.width, size.height)),
    );

    final wavePaint = Paint()..strokeWidth = 2.0;
    for (int i = 0; i < 9; i++) {
      final y = waterTop + 12 + i * (size.height - waterTop) / 10;
      final spread = 18.0 + i * 16.0;
      final shimmer = sin(angle * 2 + i) * 14;
      wavePaint.color = const Color(0xFFFFD6A5).withValues(alpha: 0.48 - i * 0.04);
      canvas.drawLine(
        Offset(size.width * 0.5 - spread + shimmer, y),
        Offset(size.width * 0.5 + spread + shimmer, y),
        wavePaint,
      );
    }
  }

  void _paintPines(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF040D10);
    for (int i = 0; i < 7; i++) {
      final cx = size.width * (i / 6.0);
      final base = size.height;
      final top = size.height * (0.64 + (i % 3) * 0.05);
      final path = Path()
        ..moveTo(cx, top)
        ..lineTo(cx - 42, base)
        ..lineTo(cx + 42, base)
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  void _paintPetals(Canvas canvas, Size size, double angle, Color color) {
    for (final p in particles) {
      final dy = (p.y + progress * p.speed) % 1.0;
      final dx = (p.x + sin(angle + p.phase) * p.sway).clamp(0.0, 1.0);
      final pos = Offset(dx * size.width, dy * size.height);
      final fade = sin(dy * pi).clamp(0.0, 1.0);
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(angle * p.speed + p.phase);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: p.size * 1.65, height: p.size * 0.9),
        Paint()..color = color.withValues(alpha: 0.42 * fade),
      );
      canvas.restore();
    }
  }

  void _paintNeonRain(Canvas canvas, Size size) {
    final paint = Paint()..strokeWidth = 1.4;
    for (int i = 0; i < particles.length; i++) {
      final p = particles[i];
      final dy = (p.y + progress * (p.speed * 1.8)) % 1.0;
      final x = p.x * size.width;
      final y = dy * size.height;
      paint.color = (i % 2 == 0 ? const Color(0xFF38E8FF) : const Color(0xFFFF6EB4))
          .withValues(alpha: 0.34);
      canvas.drawLine(Offset(x, y), Offset(x, y + 18 + p.size * 1.5), paint);
    }
  }

  void _paintFireflies(Canvas canvas, Size size, double angle, Color color) {
    for (final p in particles) {
      final dy = (p.y - progress * p.speed * 0.5) % 1.0;
      final dx = (p.x + sin(angle + p.phase) * p.sway).clamp(0.0, 1.0);
      final pos = Offset(dx * size.width, (dy < 0 ? dy + 1 : dy) * size.height);
      final pulse = 0.25 + 0.75 * (0.5 + 0.5 * sin(angle * 3 + p.phase));
      canvas.drawCircle(
        pos,
        p.size * 0.6,
        Paint()
          ..color = color.withValues(alpha: 0.55 * pulse)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
    }
  }

  void _paintGlowOrb(Canvas canvas, Offset center, double radius, Color color) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color, color.withValues(alpha: 0.0)],
      ).createShader(rect);
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _AnimeWallpaperPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.wallpaper != wallpaper ||
        oldDelegate.theme.id != theme.id ||
        oldDelegate.showParticles != showParticles;
  }
}
