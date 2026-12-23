import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/app_info.dart';
import 'anime_theme.dart';

class _GlassifyGlyph {
  final IconData icon;
  final Color tint;

  const _GlassifyGlyph(this.icon, this.tint);
}

class GlassAppIcon extends StatefulWidget {
  final AppInfo app;
  final AnimeTheme theme;
  final GlassIconStyle style;
  final IconTintMode tintMode;
  final double blur;
  final bool showLabel;
  final double iconSize;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const GlassAppIcon({
    super.key,
    required this.app,
    required this.theme,
    required this.style,
    this.tintMode = IconTintMode.glassTint,
    required this.blur,
    this.showLabel = true,
    this.iconSize = 58,
    required this.onTap,
    this.onLongPress,
  });

  @override
  State<GlassAppIcon> createState() => _GlassAppIconState();
}

class _GlassAppIconState extends State<GlassAppIcon> {
  bool _pressed = false;

  void _setPressed(bool v) {
    if (_pressed != v) setState(() => _pressed = v);
  }

  _GlassifyGlyph? _matchGlyph(AppInfo app) {
    final p = app.packageName.toLowerCase();
    final n = app.name.toLowerCase();

    bool has(List<String> keys) =>
        keys.any((k) => p.contains(k) || n.contains(k));

    if (has(['whatsapp', 'واتساب', 'واتس'])) {
      return const _GlassifyGlyph(Icons.chat_rounded, Color(0xFF25D366));
    }
    if (has(['telegram', 'تليجرام', 'تيليجرام', 'تلجرام'])) {
      return const _GlassifyGlyph(Icons.send_rounded, Color(0xFF29B6F6));
    }
    if (has(['instagram', 'انستقرام', 'انستجرام'])) {
      return const _GlassifyGlyph(Icons.photo_camera_rounded, Color(0xFFE1306C));
    }
    if (has(['messenger', 'ماسنجر', 'orca'])) {
      return const _GlassifyGlyph(Icons.forum_rounded, Color(0xFF38BDF8));
    }
    if (has(['facebook', 'فيسبوك', 'فيس بوك', 'katana'])) {
      return const _GlassifyGlyph(Icons.people_rounded, Color(0xFF3B82F6));
    }
    if (has(['tiktok', 'تيك توك', 'musically'])) {
      return const _GlassifyGlyph(Icons.music_note_rounded, Color(0xFF00F2EA));
    }
    if (has(['youtube', 'يوتيوب'])) {
      return const _GlassifyGlyph(Icons.play_arrow_rounded, Color(0xFFFF4545));
    }
    if (has(['dialer', 'phone', 'telecom', 'هاتف', 'اتصال', 'المكالمات'])) {
      return const _GlassifyGlyph(Icons.call_rounded, Color(0xFF34D399));
    }
    if (has(['messaging', 'mms', 'sms', 'رسائل', 'الرسائل'])) {
      return const _GlassifyGlyph(Icons.sms_rounded, Color(0xFF2DD4BF));
    }
    if (has(['camera', 'كاميرا', 'الكاميرا'])) {
      return const _GlassifyGlyph(Icons.camera_alt_rounded, Color(0xFFFBBF24));
    }
    if (has(['gallery', 'photos', 'صور', 'الصور', 'المعرض', 'الألبوم'])) {
      return const _GlassifyGlyph(Icons.photo_library_rounded, Color(0xFFA78BFA));
    }
    if (has(['chrome', 'browser', 'firefox', 'opera', 'متصفح', 'كروم'])) {
      return const _GlassifyGlyph(Icons.language_rounded, Color(0xFF38BDF8));
    }
    if (has(['settings', 'إعدادات', 'الإعدادات', 'الضبط'])) {
      return const _GlassifyGlyph(Icons.settings_rounded, Color(0xFFCBD5E1));
    }
    if (has(['vending', 'play store', 'متجر', 'سوق'])) {
      return const _GlassifyGlyph(Icons.shopping_bag_rounded, Color(0xFF34D399));
    }
    if (has(['gmail', 'mail', 'بريد', 'جيميل'])) {
      return const _GlassifyGlyph(Icons.mail_rounded, Color(0xFFFB7185));
    }
    if (has(['maps', 'خرائط', 'الخرائط'])) {
      return const _GlassifyGlyph(Icons.location_on_rounded, Color(0xFF4ADE80));
    }
    if (has(['clock', 'deskclock', 'alarm', 'ساعة', 'الساعة', 'منبه'])) {
      return const _GlassifyGlyph(Icons.schedule_rounded, Color(0xFF818CF8));
    }
    if (has(['calculator', 'calc', 'حاسبة', 'الآلة'])) {
      return const _GlassifyGlyph(Icons.calculate_rounded, Color(0xFFFBBF24));
    }
    if (has(['calendar', 'تقويم', 'التقويم'])) {
      return const _GlassifyGlyph(Icons.calendar_today_rounded, Color(0xFF60A5FA));
    }
    if (has(['contacts', 'جهات الاتصال', 'الأسماء'])) {
      return const _GlassifyGlyph(Icons.contacts_rounded, Color(0xFFFB923C));
    }
    if (has(['spotify', 'music', 'موسيقى', 'الموسيقى', 'أغاني'])) {
      return const _GlassifyGlyph(Icons.headphones_rounded, Color(0xFF22C55E));
    }
    if (has(['files', 'documentsui', 'filemanager', 'ملفات', 'الملفات'])) {
      return const _GlassifyGlyph(Icons.folder_rounded, Color(0xFFFACC15));
    }
    if (has(['notes', 'keep', 'ملاحظات', 'الملاحظات'])) {
      return const _GlassifyGlyph(Icons.sticky_note_2_rounded, Color(0xFFFCD34D));
    }
    if (has(['weather', 'طقس', 'الطقس'])) {
      return const _GlassifyGlyph(Icons.cloud_rounded, Color(0xFF7DD3FC));
    }
    if (has(['recorder', 'soundrecorder', 'مسجل', 'تسجيل'])) {
      return const _GlassifyGlyph(Icons.mic_rounded, Color(0xFFF43F5E));
    }
    if (has(['discord', 'ديسكورد'])) {
      return const _GlassifyGlyph(Icons.headset_mic_rounded, Color(0xFF6366F1));
    }
    if (has(['snapchat', 'سناب'])) {
      return const _GlassifyGlyph(Icons.camera_rounded, Color(0xFFFDE047));
    }
    if (has(['twitter', 'x.com', 'تويتر'])) {
      return const _GlassifyGlyph(Icons.tag_rounded, Color(0xFFE2E8F0));
    }
    if (has(['netflix', 'نتفلكس'])) {
      return const _GlassifyGlyph(Icons.movie_rounded, Color(0xFFEF4444));
    }
    if (has(['play.games', 'game', 'ألعاب', 'لعبة'])) {
      return const _GlassifyGlyph(Icons.sports_esports_rounded, Color(0xFFC084FC));
    }
    if (has(['download', 'تنزيلات', 'التنزيلات'])) {
      return const _GlassifyGlyph(Icons.download_rounded, Color(0xFF22D3EE));
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final bool isCircle = widget.style == GlassIconStyle.circle;
    final bool isCapsule = widget.style == GlassIconStyle.capsule;
    final bool isFloating = widget.style == GlassIconStyle.floating;

    final bool isFullGlassify = widget.tintMode == IconTintMode.glassTint;
    final bool isNeonGlassify = widget.tintMode == IconTintMode.neonGlow;

    final _GlassifyGlyph? glyph = _matchGlyph(widget.app);
    final Color refractionColor =
        isNeonGlassify ? widget.theme.primary : (glyph?.tint ?? widget.theme.primary);

    final double radius = isCircle
        ? widget.iconSize / 2
        : (isCapsule ? widget.iconSize * 0.42 : widget.iconSize * 0.30);

    Widget centerIcon;
    if ((isFullGlassify || isNeonGlassify) && glyph != null) {
      centerIcon = Icon(
        glyph.icon,
        size: widget.iconSize * 0.48,
        color: isNeonGlassify ? widget.theme.accent : Colors.white,
        shadows: [
          Shadow(
            color: refractionColor.withValues(alpha: 0.78),
            blurRadius: 14,
          ),
          const Shadow(
            color: Colors.black38,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      );
    } else if (widget.app.iconBytes != null) {
      final Widget img = ClipRRect(
        borderRadius: BorderRadius.circular(
          isCircle ? 999 : (isCapsule ? 18 : 13),
        ),
        child: Image.memory(
          widget.app.iconBytes!,
          width: widget.iconSize * (isFloating ? 0.80 : 0.62),
          height: widget.iconSize * (isFloating ? 0.80 : 0.62),
          fit: BoxFit.cover,
          gaplessPlayback: true,
          errorBuilder: (_, __, ___) => _fallbackIcon(refractionColor),
        ),
      );
      if (isFullGlassify || isNeonGlassify) {
        centerIcon = ColorFiltered(
          colorFilter: ColorFilter.mode(
            Colors.white.withValues(alpha: isNeonGlassify ? 0.32 : 0.24),
            BlendMode.srcATop,
          ),
          child: img,
        );
      } else {
        centerIcon = img;
      }
    } else {
      centerIcon = _fallbackIcon(refractionColor);
    }

    final double sigma = (widget.blur * 0.9).clamp(10.0, 24.0);

    final Widget glassTile = SizedBox(
      width: widget.iconSize,
      height: widget.iconSize,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: isCircle ? null : BorderRadius.circular(radius),
          boxShadow: [
            BoxShadow(
              color: refractionColor.withValues(
                alpha: _pressed ? 0.58 : (isNeonGlassify ? 0.46 : 0.26),
              ),
              blurRadius: _pressed ? 20 : (isNeonGlassify ? 20 : 14),
              offset: const Offset(0, 5),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.22),
              blurRadius: 10,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
            child: CustomPaint(
              painter: _GlassifyTilePainter(
                radius: radius,
                isCircle: isCircle,
                refractionColor: refractionColor,
                pressed: _pressed,
                neon: isNeonGlassify,
                solidGlass: !isFloating,
              ),
              child: Center(child: centerIcon),
            ),
          ),
        ),
      ),
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onTap: widget.onTap,
      onLongPress: () {
        _setPressed(false);
        widget.onLongPress?.call();
      },
      child: AnimatedScale(
        scale: _pressed ? 0.87 : 1.0,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutBack,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            glassTile,
            if (widget.showLabel) ...[
              const SizedBox(height: 6),
              Text(
                widget.app.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isNeonGlassify
                      ? widget.theme.accent.withValues(alpha: 0.98)
                      : Colors.white.withValues(alpha: 0.94),
                  fontSize: 11.2,
                  fontWeight: FontWeight.w600,
                  shadows: const [
                    Shadow(
                      color: Colors.black54,
                      blurRadius: 6,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _fallbackIcon(Color color) {
    return Icon(
      Icons.apps_rounded,
      color: Colors.white,
      size: widget.iconSize * 0.46,
      shadows: [
        Shadow(color: color.withValues(alpha: 0.7), blurRadius: 12),
      ],
    );
  }
}

class _GlassifyTilePainter extends CustomPainter {
  final double radius;
  final bool isCircle;
  final Color refractionColor;
  final bool pressed;
  final bool neon;
  final bool solidGlass;

  const _GlassifyTilePainter({
    required this.radius,
    required this.isCircle,
    required this.refractionColor,
    required this.pressed,
    required this.neon,
    required this.solidGlass,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final RRect rrect = isCircle
        ? RRect.fromRectAndRadius(rect, Radius.circular(size.width / 2))
        : RRect.fromRectAndRadius(rect, Radius.circular(radius));

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: solidGlass
            ? [
                Colors.white.withValues(alpha: pressed ? 0.36 : 0.28),
                Colors.white.withValues(alpha: pressed ? 0.16 : 0.10),
                refractionColor.withValues(alpha: pressed ? 0.38 : 0.26),
              ]
            : [
                Colors.white.withValues(alpha: pressed ? 0.20 : 0.12),
                refractionColor.withValues(alpha: pressed ? 0.26 : 0.14),
              ],
        stops: solidGlass ? const [0.0, 0.48, 1.0] : const [0.0, 1.0],
      ).createShader(rect);
    canvas.drawRRect(rrect, fillPaint);

    final sheenRect = Rect.fromLTWH(
      size.width * 0.08,
      size.height * 0.04,
      size.width * 0.84,
      size.height * 0.40,
    );
    final sheenPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: pressed ? 0.45 : 0.34),
          Colors.white.withValues(alpha: 0.0),
        ],
      ).createShader(sheenRect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(sheenRect, Radius.circular(radius * 0.8)),
      sheenPaint,
    );

    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = neon ? 1.8 : 1.3
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: neon ? 0.92 : 0.72),
          Colors.white.withValues(alpha: 0.18),
          refractionColor.withValues(alpha: neon ? 0.92 : 0.58),
        ],
        stops: const [0.0, 0.52, 1.0],
      ).createShader(rect);
    canvas.drawRRect(rrect.deflate(0.65), borderPaint);
  }

  @override
  bool shouldRepaint(covariant _GlassifyTilePainter old) {
    return old.pressed != pressed ||
        old.neon != neon ||
        old.refractionColor != refractionColor ||
        old.radius != radius ||
        old.isCircle != isCircle ||
        old.solidGlass != solidGlass;
  }
}
