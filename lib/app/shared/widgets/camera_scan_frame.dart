import 'package:flutter/material.dart';

/// Figma L-shaped corner brackets for camera / import viewfinder.
class CameraScanFrame extends StatelessWidget {
  final Color color;
  final double cornerLength;
  final double strokeWidth;
  final double inset;

  const CameraScanFrame({
    super.key,
    this.color = Colors.white,
    this.cornerLength = 28,
    this.strokeWidth = 3,
    this.inset = 24,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ScanFramePainter(
        color: color,
        cornerLength: cornerLength,
        strokeWidth: strokeWidth,
        inset: inset,
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _ScanFramePainter extends CustomPainter {
  final Color color;
  final double cornerLength;
  final double strokeWidth;
  final double inset;

  _ScanFramePainter({
    required this.color,
    required this.cornerLength,
    required this.strokeWidth,
    required this.inset,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final left = inset;
    final top = inset;
    final right = size.width - inset;
    final bottom = size.height - inset;
    final c = cornerLength;

    void corner(Offset start, Offset hEnd, Offset vEnd) {
      canvas.drawLine(start, hEnd, paint);
      canvas.drawLine(start, vEnd, paint);
    }

    corner(Offset(left, top), Offset(left + c, top), Offset(left, top + c));
    corner(Offset(right, top), Offset(right - c, top), Offset(right, top + c));
    corner(Offset(left, bottom), Offset(left + c, bottom), Offset(left, bottom - c));
    corner(Offset(right, bottom), Offset(right - c, bottom), Offset(right, bottom - c));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
