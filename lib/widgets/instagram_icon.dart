import 'package:flutter/material.dart';

/// Custom vector Instagram camera glyph drawn directly on a [Canvas].
///
/// Material Icons (`Icons.*`) does not include brand logos like Instagram,
/// so we draw it with [CustomPainter] to stay crisp at every screen density
/// without adding a third-party icon font package.
class InstagramIcon extends StatelessWidget {
  const InstagramIcon({
    super.key,
    this.size = 18,
    this.color = Colors.white,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _InstagramGlyphPainter(color: color),
    );
  }
}

/// Rounded badge with the classic Instagram gradient background (#F58529 -> #DD2A7B -> #8134AF)
/// containing a white [InstagramIcon] in the center.
class InstagramBadge extends StatelessWidget {
  const InstagramBadge({super.key, this.size = 24});

  final double size;

  static const Gradient instagramGradient = LinearGradient(
    colors: [
      Color(0xFFF58529),
      Color(0xFFDD2A7B),
      Color(0xFF8134AF),
    ],
    begin: Alignment.bottomLeft,
    end: Alignment.topRight,
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: instagramGradient,
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      alignment: Alignment.center,
      child: InstagramIcon(size: size * 0.62, color: Colors.white),
    );
  }
}

class _InstagramGlyphPainter extends CustomPainter {
  const _InstagramGlyphPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = size.width * 0.11;
    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Outer rounded camera frame.
    final inset = strokeWidth / 2;
    final outerRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        inset,
        inset,
        size.width - strokeWidth,
        size.height - strokeWidth,
      ),
      Radius.circular(size.width * 0.28),
    );
    canvas.drawRRect(outerRect, strokePaint);

    // Center camera lens circle.
    final center = Offset(size.width / 2, size.height / 2);
    canvas.drawCircle(center, size.width * 0.22, strokePaint);

    // Top-right viewfinder dot.
    final dotPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(size.width * 0.74, size.height * 0.26),
      size.width * 0.07,
      dotPaint,
    );
  }

  @override
  bool shouldRepaint(_InstagramGlyphPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
