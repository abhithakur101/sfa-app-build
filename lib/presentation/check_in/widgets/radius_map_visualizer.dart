import 'package:flutter/material.dart';
import 'dart:math';

class RadiusMapVisualizer extends StatelessWidget {
  final bool isInside;
  final String distanceText;

  const RadiusMapVisualizer({
    super.key,
    required this.isInside,
    required this.distanceText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFEDF1F5), // Light grey map background
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: CustomPaint(
          painter: _MapGridPainter(isInside: isInside, distanceText: distanceText),
          child: Container(),
        ),
      ),
    );
  }
}

class _MapGridPainter extends CustomPainter {
  final bool isInside;
  final String distanceText;

  _MapGridPainter({required this.isInside, required this.distanceText});

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Draw roads (white lines)
    final roadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 12
      ..style = PaintingStyle.stroke;
      
    // Vertical roads
    canvas.drawLine(Offset(size.width * 0.25, -20), Offset(size.width * 0.25, size.height + 20), roadPaint);
    canvas.drawLine(Offset(size.width * 0.75, -20), Offset(size.width * 0.65, size.height + 20), roadPaint); // slanted
    
    // Horizontal roads
    canvas.drawLine(Offset(-20, size.height * 0.25), Offset(size.width + 20, size.height * 0.25), roadPaint);
    canvas.drawLine(Offset(-20, size.height * 0.75), Offset(size.width + 20, size.height * 0.75), roadPaint);

    // 2. Center Points
    final customerCenter = Offset(size.width * 0.4, size.height * 0.5);
    final userCenter = isInside 
        ? Offset(size.width * 0.48, size.height * 0.48) 
        : Offset(size.width * 0.8, size.height * 0.25);
    
    final radius = size.height * 0.25;

    // 3. Draw dashed circle & transparent fill (Allowed radius - 100m)
    final circleFillPaint = Paint()
      ..color = const Color(0xFFE53935).withValues(alpha: 0.15)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(customerCenter, radius, circleFillPaint);

    final circlePaint = Paint()
      ..color = const Color(0xFFE53935)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    _drawDashedCircle(canvas, customerCenter, radius, circlePaint);

    // 4. Draw connecting BLUE dashed line
    final linePaint = Paint()
      ..color = const Color(0xFF1E88E5)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    
    _drawDashedLine(canvas, customerCenter, userCenter, linePaint);

    // 5. Draw Distance Badge
    if (!isInside) {
      final midPoint = Offset(
        (customerCenter.dx + userCenter.dx) / 2,
        (customerCenter.dy + userCenter.dy) / 2,
      );
      
      _drawBadge(canvas, midPoint, distanceText, Colors.red.shade700);
    } else {
       _drawBadge(canvas, Offset(userCenter.dx - 10, userCenter.dy - 30), distanceText, Colors.green.shade700);
    }

    // 6. Draw User Badges
    // RED Customer User Icon Badge
    _drawPin(canvas, customerCenter, const Color(0xFFE53935), Icons.store);
    // BLUE Employee User Icon Badge
    _drawPin(canvas, userCenter, const Color(0xFF1E88E5), Icons.person);
    
    // Label for Customer and You
    _drawText(canvas, customerCenter + const Offset(-25, 20), "Customer");
    _drawText(canvas, userCenter + const Offset(-10, 20), "You");
  }

  void _drawDashedCircle(Canvas canvas, Offset center, double radius, Paint paint) {
    const dashWidth = 5.0;
    const dashSpace = 5.0;
    final circumference = 2 * pi * radius;
    final dashCount = (circumference / (dashWidth + dashSpace)).floor();
    final angleStep = 2 * pi / dashCount;

    for (int i = 0; i < dashCount; i++) {
      if (i % 2 == 0) {
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: radius),
          i * angleStep,
          angleStep,
          false,
          paint,
        );
      }
    }
  }

  void _drawDashedLine(Canvas canvas, Offset p1, Offset p2, Paint paint) {
    final dx = p2.dx - p1.dx;
    final dy = p2.dy - p1.dy;
    final dist = sqrt(dx * dx + dy * dy);
    const dashWidth = 5.0;
    const dashSpace = 5.0;
    final dashCount = dist / (dashWidth + dashSpace);

    final dxStep = dx / dashCount;
    final dyStep = dy / dashCount;

    for (int i = 0; i < dashCount; i++) {
      if (i % 2 == 0) {
        canvas.drawLine(
          Offset(p1.dx + dxStep * i, p1.dy + dyStep * i),
          Offset(p1.dx + dxStep * (i + 1), p1.dy + dyStep * (i + 1)),
          paint,
        );
      }
    }
  }

  void _drawPin(Canvas canvas, Offset center, Color color, IconData icon) {
    // Drop shadow
    canvas.drawCircle(Offset(center.dx, center.dy + 1.5), 15, Paint()..color = Colors.black26..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2));
    // Outer white circle
    canvas.drawCircle(center, 15, Paint()..color = Colors.white);
    // Inner color circle
    canvas.drawCircle(center, 12, Paint()..color = color);

    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    textPainter.text = TextSpan(
      text: String.fromCharCode(icon.codePoint),
      style: TextStyle(
        fontSize: 14,
        fontFamily: icon.fontFamily,
        package: icon.fontPackage,
        color: Colors.white,
      ),
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(center.dx - textPainter.width / 2, center.dy - textPainter.height / 2));
  }

  void _drawBadge(Canvas canvas, Offset center, String text, Color color) {
    final textPainter = TextPainter(
      text: TextSpan(text: text, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();

    final rect = Rect.fromCenter(
      center: center,
      width: textPainter.width + 16,
      height: textPainter.height + 8,
    );

    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(12));
    canvas.drawRRect(rrect, Paint()..color = Colors.white);
    canvas.drawRRect(rrect, Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 1);

    textPainter.paint(canvas, Offset(center.dx - textPainter.width / 2, center.dy - textPainter.height / 2));
  }

  void _drawText(Canvas canvas, Offset position, String text) {
    final textPainter = TextPainter(
      text: TextSpan(text: text, style: const TextStyle(color: Colors.black87, fontSize: 10, fontWeight: FontWeight.w600)),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, position);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
