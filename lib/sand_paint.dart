import 'package:flutter/material.dart';
import 'package:sand_app/grain.dart';

class SandPaint extends CustomPainter {
  final List<Grain> grains;
  SandPaint(this.grains);

  @override
  void paint(Canvas canvas, Size size) {
    for (final grain in grains) {
      final g = grain.pos;
      final paint = Paint()
        ..color = grain.color
        ..style = PaintingStyle.fill;

      canvas.drawRect(Rect.fromLTWH(g.dx - 2, g.dy - 2, 4, 4), paint);
    }
  }

  @override
  bool shouldRepaint(covariant SandPaint oldDelegate) => true;
}
