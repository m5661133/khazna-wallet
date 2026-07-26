import 'package:flutter/material.dart';
import '../core/theme/tokens.dart';

/// شعار حِرز — درع بعلامة تحقّق (نحاسي/ذهبي + mint).
class HirzLogo extends StatelessWidget {
  const HirzLogo({super.key, this.size = 52});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: HZ.cream,
        borderRadius: BorderRadius.circular(size * 0.3),
        boxShadow: HZ.raised,
      ),
      child: CustomPaint(painter: _ShieldPainter(), size: Size(size, size)),
    );
  }
}

class _ShieldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final shield = Paint()
      ..color = HZ.goldDeep
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.055
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(w * 0.5, h * 0.16)
      ..lineTo(w * 0.24, h * 0.28)
      ..lineTo(w * 0.24, h * 0.52)
      ..cubicTo(w * 0.24, h * 0.72, w * 0.37, h * 0.82, w * 0.5, h * 0.86)
      ..cubicTo(w * 0.63, h * 0.82, w * 0.76, h * 0.72, w * 0.76, h * 0.52)
      ..lineTo(w * 0.76, h * 0.28)
      ..close();
    canvas.drawPath(path, shield);
    final check = Paint()
      ..color = HZ.mint
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.06
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.38, h * 0.5)
        ..lineTo(w * 0.46, h * 0.58)
        ..lineTo(w * 0.62, h * 0.42),
      check,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
