import 'package:flutter/material.dart';

enum GlassIconStyle { rounded, circle, capsule, floating }

enum IconTintMode { original, glassTint, neonGlow }

class AnimeTheme {
  final String id;
  final String name;
  final Color primary;
  final Color secondary;
  final Color accent;
  final List<Color> bgColors;

  const AnimeTheme({
    required this.id,
    required this.name,
    required this.primary,
    required this.secondary,
    required this.accent,
    required this.bgColors,
  });

  static const List<AnimeTheme> presets = [
    AnimeTheme(
      id: 'sakura',
      name: 'ساكورا ليلي',
      primary: Color(0xFFFF75A0),
      secondary: Color(0xFF9B72FF),
      accent: Color(0xFFFFC1D9),
      bgColors: [
        Color(0xFF140B24),
        Color(0xFF28123F),
        Color(0xFF1B193D),
        Color(0xFF3E1843),
      ],
    ),
    AnimeTheme(
      id: 'cyber',
      name: 'نيون سماوي',
      primary: Color(0xFF38E8FF),
      secondary: Color(0xFF6B7CFF),
      accent: Color(0xFFB3FAFF),
      bgColors: [
        Color(0xFF071321),
        Color(0xFF0D2844),
        Color(0xFF111C3D),
        Color(0xFF0B354B),
      ],
    ),
    AnimeTheme(
      id: 'aurora',
      name: 'شفق بنفسجي',
      primary: Color(0xFFB48CFF),
      secondary: Color(0xFF4FD1C5),
      accent: Color(0xFFE0D4FF),
      bgColors: [
        Color(0xFF0D0A22),
        Color(0xFF1E1645),
        Color(0xFF0F2D3A),
        Color(0xFF2A184C),
      ],
    ),
    AnimeTheme(
      id: 'sunset',
      name: 'غروب ذهبي',
      primary: Color(0xFFFFA15C),
      secondary: Color(0xFFFF5E8E),
      accent: Color(0xFFFFDFB8),
      bgColors: [
        Color(0xFF1B0D1F),
        Color(0xFF3B1A33),
        Color(0xFF2C173B),
        Color(0xFF4A252C),
      ],
    ),
  ];

  static AnimeTheme byId(String? id) {
    for (final t in presets) {
      if (t.id == id) return t;
    }
    return presets.first;
  }
}
