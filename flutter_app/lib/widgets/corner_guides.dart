import 'package:flutter/material.dart';

/// Draws four L-shaped corner brackets over the camera preview to indicate
/// the recognition frame, similar to a viewfinder/scan overlay.
class CornerGuides extends StatelessWidget {
  final Color color;
  final double length;
  final double thickness;
  final double inset;

  const CornerGuides({
    super.key,
    required this.color,
    this.length = 28,
    this.thickness = 3,
    this.inset = 14,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _CornerGuidesPainter(
          color: color,
          length: length,
          thickness: thickness,
          inset: inset,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _CornerGuidesPainter extends CustomPainter {
  final Color color;
  final double length;
  final double thickness;
  final double inset;

  _CornerGuidesPainter({
    required this.color,
    required this.length,
    required this.thickness,
    required this.inset,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = thickness
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    void corner(Offset origin, Offset dx, Offset dy) {
      canvas.drawLine(origin, origin + dx, paint);
      canvas.drawLine(origin, origin + dy, paint);
    }

    // Top-left
    corner(Offset(inset, inset), Offset(length, 0), Offset(0, length));
    // Top-right
    corner(
      Offset(size.width - inset, inset),
      Offset(-length, 0),
      Offset(0, length),
    );
    // Bottom-left
    corner(
      Offset(inset, size.height - inset),
      Offset(length, 0),
      Offset(0, -length),
    );
    // Bottom-right
    corner(
      Offset(size.width - inset, size.height - inset),
      Offset(-length, 0),
      Offset(0, -length),
    );
  }

  @override
  bool shouldRepaint(covariant _CornerGuidesPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.length != length ||
        oldDelegate.thickness != thickness ||
        oldDelegate.inset != inset;
  }
}
