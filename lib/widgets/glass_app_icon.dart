import 'package:flutter/material.dart';
import '../models/app_info.dart';
import 'anime_theme.dart';
import 'glass_box.dart';

class GlassAppIcon extends StatefulWidget {
  final AppInfo app;
  final AnimeTheme theme;
  final GlassIconStyle style;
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
    required this.blur,
    this.showLabel = true,
    this.iconSize = 56,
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

  @override
  Widget build(BuildContext context) {
    final bool isCircle = widget.style == GlassIconStyle.circle;
    final bool isFloating = widget.style == GlassIconStyle.floating;
    final double radius = isCircle ? widget.iconSize : (isFloating ? 16 : 20);

    final Widget iconImage = widget.app.iconBytes != null
        ? ClipRRect(
            borderRadius: BorderRadius.circular(isCircle ? 999 : 13),
            child: Image.memory(
              widget.app.iconBytes!,
              width: widget.iconSize * (isFloating ? 0.86 : 0.68),
              height: widget.iconSize * (isFloating ? 0.86 : 0.68),
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (_, __, ___) => _fallbackIcon(),
            ),
          )
        : _fallbackIcon();

    final Widget tile = isFloating
        ? AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: widget.iconSize,
            height: widget.iconSize,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              boxShadow: [
                BoxShadow(
                  color: widget.theme.primary.withValues(
                    alpha: _pressed ? 0.5 : 0.24,
                  ),
                  blurRadius: _pressed ? 18 : 12,
                  spreadRadius: _pressed ? 1 : 0,
                ),
              ],
            ),
            child: Center(child: iconImage),
          )
        : SizedBox(
            width: widget.iconSize,
            height: widget.iconSize,
            child: GlassBox(
              shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
              borderRadius: radius,
              blur: widget.blur * 0.75,
              opacity: _pressed ? 0.28 : 0.16,
              tintColor: _pressed ? widget.theme.accent : Colors.white,
              borderColor: _pressed
                  ? widget.theme.primary.withValues(alpha: 0.78)
                  : Colors.white.withValues(alpha: 0.30),
              shadows: [
                BoxShadow(
                  color: widget.theme.primary.withValues(
                    alpha: _pressed ? 0.42 : 0.16,
                  ),
                  blurRadius: _pressed ? 18 : 10,
                  offset: const Offset(0, 4),
                ),
              ],
              child: Center(child: iconImage),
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
        scale: _pressed ? 0.88 : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutBack,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            tile,
            if (widget.showLabel) ...[
              const SizedBox(height: 6),
              Text(
                widget.app.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.94),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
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

  Widget _fallbackIcon() {
    return Icon(
      Icons.apps_rounded,
      color: widget.theme.accent,
      size: widget.iconSize * 0.48,
    );
  }
}
