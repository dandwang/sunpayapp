import 'package:flutter/material.dart';

class DashLinePainter extends CustomPainter {
  final Color color;
  final double length;
  final double spacing;
  final double thickness;
  final Axis direction;

  const DashLinePainter({
    this.color = Colors.black,
    this.length = 4,
    this.spacing = 2,
    this.thickness = 1,
    this.direction = Axis.horizontal,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = thickness;
    if (direction == .horizontal) {
      var startX = 0.0;
      while (startX < size.width) {
        canvas.drawLine(Offset(startX, 0), Offset(startX + length, 0), paint);
        startX += length + spacing;
      }
    } else {
      var startY = 0.0;
      while (startY < size.height) {
        canvas.drawLine(Offset(0, startY), Offset(0, startY + length), paint);
        startY += length + spacing;
      }
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
