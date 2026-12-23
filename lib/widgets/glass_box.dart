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
    this.blur = 18,
    this.opacity = 0.14,
    this.padding,
    this.margin,
    this.tintColor,
    this.borderColor,
    this.borderWidth = 1.1,
    this.shadows,
    this.shape = BoxShape.rectangle,
  });

  @override
  Widget build(BuildContext context) {
    final Color baseTint = tintColor ?? Colors.white;
    final Color edgeColor =
        borderColor ?? Colors.white.withValues(alpha: 0.28);

    final decoration = BoxDecoration(
      shape: shape,
      borderRadius:
          shape == BoxShape.circle ? null : BorderRadius.circular(borderRadius),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          baseTint.withValues(alpha: opacity + 0.08),
          baseTint.withValues(alpha: opacity * 0.65),
        ],
      ),
      border: Border.all(
        color: edgeColor,
        width: borderWidth,
      ),
      boxShadow: shadows,
    );

    final content = BackdropFilter(
      filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
      child: Container(
        padding: padding,
        decoration: decoration,
        child: child,
      ),
    );

    return Container(
      margin: margin,
      child: shape == BoxShape.circle
          ? ClipOval(child: content)
          : ClipRRect(
              borderRadius: BorderRadius.circular(borderRadius),
              child: content,
            ),
    );
  }
}
