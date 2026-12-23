import 'dart:ui';
import 'package:flutter/material.dart';

class GlassBox extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final double blur;
  final double opacity;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? tintColor;
  final Color? borderColor;
  final double borderWidth;
  final List<BoxShadow>? shadows;
  final BoxShape shape;

  const GlassBox({
    super.key,
    required this.child,
    this.borderRadius = 24,
    this.blur = 20,
    this.opacity = 0.14,
    this.padding,
    this.margin,
    this.tintColor,
    this.borderColor,
    this.borderWidth = 1.2,
    this.shadows,
    this.shape = BoxShape.rectangle,
  });

  @override
  Widget build(BuildContext context) {
    final Color baseTint = tintColor ?? Colors.white;
    final Color topHighlight = Colors.white.withValues(alpha: 0.42);
    final Color edgeColor =
        borderColor ?? Colors.white.withValues(alpha: 0.34);

    final decoration = BoxDecoration(
      shape: shape,
      borderRadius:
          shape == BoxShape.circle ? null : BorderRadius.circular(borderRadius),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: (opacity + 0.14).clamp(0.0, 0.55)),
          baseTint.withValues(alpha: (opacity * 0.72).clamp(0.0, 0.45)),
          baseTint.withValues(alpha: (opacity * 0.38).clamp(0.0, 0.35)),
        ],
        stops: const [0.0, 0.48, 1.0],
      ),
      border: Border.all(
        color: edgeColor,
        width: borderWidth,
      ),
    );

    final innerContent = Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: shape,
              borderRadius: shape == BoxShape.circle
                  ? null
                  : BorderRadius.circular(borderRadius),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  topHighlight.withValues(alpha: 0.18),
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.08),
                ],
                stops: const [0.0, 0.36, 1.0],
              ),
            ),
          ),
        ),
        Container(
          padding: padding,
          child: child,
        ),
      ],
    );

    final filtered = BackdropFilter(
      filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
      child: DecoratedBox(
        decoration: decoration,
        child: innerContent,
      ),
    );

    return Container(
      margin: margin,
      decoration: shadows != null
          ? BoxDecoration(
              shape: shape,
              borderRadius: shape == BoxShape.circle
                  ? null
                  : BorderRadius.circular(borderRadius),
              boxShadow: shadows,
            )
          : null,
      child: shape == BoxShape.circle
          ? ClipOval(child: filtered)
          : ClipRRect(
              borderRadius: BorderRadius.circular(borderRadius),
              child: filtered,
            ),
    );
  }
}
