import 'package:flutter/material.dart';
import '../../app/constants/app_colors.dart';

/// App Logo widget rendering the CraftyBay brand mark and typography.
class AppLogoWidget extends StatelessWidget {
  final double width;
  final double height;
  final bool showText;
  final double fontSize;

  const AppLogoWidget({
    super.key,
    this.width = 100,
    this.height = 100,
    this.showText = true,
    this.fontSize = 24,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: width,
          height: height,
          child: CustomPaint(
            painter: _CraftyBayLogoPainter(),
          ),
        ),
        if (showText) ...[
          const SizedBox(height: 12),
          RichText(
            text: TextSpan(
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.5,
              ),
              children: const [
                TextSpan(
                  text: 'Crafty',
                  style: TextStyle(color: AppColors.textPrimary),
                ),
                TextSpan(
                  text: 'Bay',
                  style: TextStyle(color: AppColors.primary),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Custom painter rendering the CraftyBay shopping bag with cursor pointer.
class _CraftyBayLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Draw Shopping Bag Body
    final bagPath = Path();
    bagPath.moveTo(w * 0.25, h * 0.35);
    bagPath.lineTo(w * 0.75, h * 0.35);
    bagPath.lineTo(w * 0.82, h * 0.88);
    bagPath.quadraticBezierTo(w * 0.82, h * 0.95, w * 0.72, h * 0.95);
    bagPath.lineTo(w * 0.28, h * 0.95);
    bagPath.quadraticBezierTo(w * 0.18, h * 0.95, w * 0.18, h * 0.88);
    bagPath.close();

    // Gradient fill for shopping bag
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFFF5252),
          Color(0xFFFF7A00),
          Color(0xFF9C27B0),
          Color(0xFF07ADAE),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.fill;

    canvas.drawPath(bagPath, paint);

    // Draw Bag Handles
    final handlePaint = Paint()
      ..color = const Color(0xFFFF5252)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.07
      ..strokeCap = StrokeCap.round;

    final handleRect = Rect.fromCenter(
      center: Offset(w * 0.5, h * 0.35),
      width: w * 0.28,
      height: h * 0.35,
    );
    canvas.drawArc(handleRect, 3.14159, 3.14159, false, handlePaint);

    // Draw White Mouse Cursor Pointer Arrow on the bag
    final cursorPath = Path();
    final cx = w * 0.52;
    final cy = h * 0.60;
    final cs = w * 0.30;

    cursorPath.moveTo(cx, cy);
    cursorPath.lineTo(cx + cs * 0.75, cy + cs * 0.45);
    cursorPath.lineTo(cx + cs * 0.38, cy + cs * 0.45);
    cursorPath.lineTo(cx + cs * 0.55, cy + cs * 0.90);
    cursorPath.lineTo(cx + cs * 0.38, cy + cs * 0.96);
    cursorPath.lineTo(cx + cs * 0.22, cy + cs * 0.52);
    cursorPath.lineTo(cx, cy + cs * 0.72);
    cursorPath.close();

    final cursorPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final cursorShadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    canvas.drawPath(cursorPath, cursorPaint);
    canvas.drawPath(cursorPath, cursorShadowPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
