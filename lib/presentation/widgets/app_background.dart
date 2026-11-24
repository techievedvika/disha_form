import 'package:flutter/material.dart';

/// Soft lavender page background with two blurred colour blobs (top right, bottom left).
/// Place it at the back of a Stack: `Stack(children: [const AppBackground(), ...])`.
class AppBackground extends StatelessWidget {
  const AppBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox.expand(child: CustomPaint(painter: _BackgroundPainter()));
  }
}

class _BackgroundPainter extends CustomPainter {
  const _BackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // base: very light lavender, slightly lighter in the middle
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF1EFFC), Color(0xFFFAF9FE), Color(0xFFF1EFFC)],
        ).createShader(rect),
    );

    // top-right blob
    _blob(canvas, Offset(size.width * 0.92, size.height * 0.02), size.width * 0.55, const Color(0xFFD9D4F7));
    // bottom-left blob
    _blob(canvas, Offset(size.width * 0.02, size.height * 0.88), size.width * 0.6, const Color(0xFFD9D4F7));
  }

  void _blob(Canvas canvas, Offset center, double radius, Color color) {
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [color.withOpacity(0.85), color.withOpacity(0.0)],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}