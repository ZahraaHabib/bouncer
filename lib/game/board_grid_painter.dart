import 'package:flutter/material.dart';

class BoardGridPainter extends CustomPainter {
  const BoardGridPainter({this.color = const Color(0xFF222A42)});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.35)
      ..strokeWidth = 1;

    for (var x = 24.0; x < size.width; x += 32) {
      for (var y = 20.0; y < size.height; y += 32) {
        canvas.drawCircle(Offset(x, y), 1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant BoardGridPainter oldDelegate) =>
      oldDelegate.color != color;
}
