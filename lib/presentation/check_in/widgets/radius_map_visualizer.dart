import 'package:flutter/material.dart';
import 'dart:math';
import '../../../core/colors/app_colors.dart';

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

    // 3. Draw dashed circle (Allowed radius)
    final circlePaint = Paint()
      ..color = AppColors.primaryPurple
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    _drawDashedCircle(canvas, customerCenter, radius, circlePaint);

    // 4. Draw connecting dashed line
    final linePaint = Paint()
      ..color = isInside ? Colors.green : Colors.red
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    
    _drawDashedLine(canvas, customerCenter, userCenter, linePaint);

    // 5. Draw Distance Badge
    if (!isInside) {
      final midPoint = Offset(
        (customerCenter.dx + userCenter.dx) / 2,
        (customerCenter.dy + userCenter.dy) / 2,
      );
      
      _drawBadge(canvas, midPoint, distanceText, Colors.red);
    } else {
       _drawBadge(canvas, Offset(userCenter.dx - 10, userCenter.dy - 30), distanceText, Colors.green);
    }

    // 6. Draw Pins
    // Customer Pin
    _drawPin(canvas, customerCenter, AppColors.primaryPurple, Icons.location_on);
    // User Pin
    _drawPin(canvas, userCenter, Colors.orange, Icons.circle);
    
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
    // Outer white circle
    canvas.drawCircle(center, 12, Paint()..color = Colors.white);
    canvas.drawCircle(center, 12, Paint()..color = Colors.grey.shade300..style = PaintingStyle.stroke..strokeWidth=1);
    // Inner color circle
    if (icon == Icons.circle) {
      canvas.drawCircle(center, 6, Paint()..color = color);
    } else {
       canvas.drawCircle(center, 6, Paint()..color = color);
       // A bit hacky to draw icon in canvas, drawing simple tear drop shape for location is better
       final Path path = Path();
       path.moveTo(center.dx, center.dy + 8);
       path.quadraticBezierTo(center.dx - 8, center.dy, center.dx - 8, center.dy - 6);
       path.arcToPoint(Offset(center.dx + 8, center.dy - 6), radius: const Radius.circular(8));
       path.quadraticBezierTo(center.dx + 8, center.dy, center.dx, center.dy + 8);
       canvas.drawPath(path, Paint()..color = color);
       canvas.drawCircle(Offset(center.dx, center.dy - 6), 3, Paint()..color = Colors.white);
    }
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
