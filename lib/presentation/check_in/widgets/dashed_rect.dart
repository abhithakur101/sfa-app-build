import 'package:flutter/material.dart';
import 'dart:math';

class DashedRect extends StatelessWidget {
  final Color color;
  final double strokeWidth;
  final double gap;
  final Widget child;

  const DashedRect({
    super.key,
    this.color = Colors.black,
    this.strokeWidth = 1.0,
    this.gap = 5.0,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedRectPainter(color: color, strokeWidth: strokeWidth, gap: gap),
      child: child,
    );
  }
}

class _DashedRectPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double gap;

  _DashedRectPainter({required this.color, required this.strokeWidth, required this.gap});

  @override
  void paint(Canvas canvas, Size size) {
    Paint dashedPaint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    double x = size.width;
    double y = size.height;
    
    // Top
    _drawDashedLine(canvas, Offset(0, 0), Offset(x, 0), dashedPaint);
    // Right
    _drawDashedLine(canvas, Offset(x, 0), Offset(x, y), dashedPaint);
    // Bottom
    _drawDashedLine(canvas, Offset(x, y), Offset(0, y), dashedPaint);
    // Left
    _drawDashedLine(canvas, Offset(0, y), Offset(0, 0), dashedPaint);
  }

  void _drawDashedLine(Canvas canvas, Offset p1, Offset p2, Paint paint) {
    var dx = p2.dx - p1.dx;
    var dy = p2.dy - p1.dy;
    var dist = sqrt(dx * dx + dy * dy);
    var count = dist / (2 * gap);
    var dxStep = dx / count;
    var dyStep = dy / count;

    for (int i = 0; i < count; i++) {
      if (i % 2 == 0) {
        canvas.drawLine(
          Offset(p1.dx + dxStep * i, p1.dy + dyStep * i),
          Offset(p1.dx + dxStep * (i + 1), p1.dy + dyStep * (i + 1)),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
