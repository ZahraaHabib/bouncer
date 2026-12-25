import 'package:flutter/material.dart';

class GameTheme {
  const GameTheme({
    required this.name,
    required this.background,
    required this.surface,
    required this.border,
    required this.boardTop,
    required this.boardBottom,
    required this.accent,
    required this.muted,
    required this.ball,
    required this.paddle,
    required this.gridDot,
    required this.blockColors,
    this.glow = 1,
    this.cornerRadius = 1,
  });

  final String name;
  final Color background;
  final Color surface;
  final Color border;
  final Color boardTop;
  final Color boardBottom;
  final Color accent;
  final Color muted;
  final Color ball;
  final Color paddle;
  final Color gridDot;
  final List<Color> blockColors;

  /// Multiplier for glow/shadow strength.
  final double glow;

  /// Multiplier for rounded corners (0 gives sharp, pixel-style corners).
  final double cornerRadius;

  double radius(double value) => value * cornerRadius;

  static const retro = GameTheme(
    name: 'Retro Arcade',
    background: Color(0xFF000000),
    surface: Color(0xFF111111),
    border: Color(0xFF33FF33),
    boardTop: Color(0xFF050505),
    boardBottom: Color(0xFF000000),
    accent: Color(0xFF33FF33),
    muted: Color(0xFF7FBF7F),
    ball: Color(0xFFFFFFFF),
    paddle: Color(0xFF33FF33),
    gridDot: Color(0xFF1F5F1F),
    blockColors: [
      Color(0xFFFF3333),
      Color(0xFFFF9933),
      Color(0xFFFFFF33),
      Color(0xFF33FF33),
      Color(0xFF3399FF),
    ],
    glow: 0,
    cornerRadius: 0,
  );

  static const sunset = GameTheme(
    name: 'Sunset',
    background: Color(0xFF1F0A1E),
    surface: Color(0xFF2E1230),
    border: Color(0xFF6B2D52),
    boardTop: Color(0xFF3A1536),
    boardBottom: Color(0xFF1A0818),
    accent: Color(0xFFFF8A4C),
    muted: Color(0xFFC08FA8),
    ball: Color(0xFFFFF3E0),
    paddle: Color(0xFFFF6B8B),
    gridDot: Color(0xFF8A3D66),
    blockColors: [
      Color(0xFFFF5E78),
      Color(0xFFFF8A4C),
      Color(0xFFFFB347),
      Color(0xFFFFD27A),
      Color(0xFFD65DB1),
    ],
    glow: 1.2,
  );

  static const forest = GameTheme(
    name: 'Forest',
    background: Color(0xFF0A1710),
    surface: Color(0xFF12261A),
    border: Color(0xFF2D5A3D),
    boardTop: Color(0xFF173625),
    boardBottom: Color(0xFF08130C),
    accent: Color(0xFF8BE37A),
    muted: Color(0xFF8FAE97),
    ball: Color(0xFFF6FFEF),
    paddle: Color(0xFF8BE37A),
    gridDot: Color(0xFF2F6B45),
    blockColors: [
      Color(0xFF8BE37A),
      Color(0xFFE8C170),
      Color(0xFFD98B5F),
      Color(0xFF5FC9A3),
      Color(0xFFB7D95F),
    ],
    glow: 0.6,
  );

  static const all = [retro, sunset, forest];
}
