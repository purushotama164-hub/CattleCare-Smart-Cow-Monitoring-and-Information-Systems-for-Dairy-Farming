import 'package:flutter/material.dart';
import 'package:frontend/core/theme.dart';

/// Custom Mother Cow with Small Calf emblem widget for CattleCare branding.
class MotherCalfLogo extends StatelessWidget {
  final double size;
  final Color color;
  final Color? backgroundColor;
  final bool showShadow;

  const MotherCalfLogo({
    super.key,
    this.size = 76.0,
    this.color = CattleCareTheme.dairyGreen,
    this.backgroundColor,
    this.showShadow = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.white,
        shape: BoxShape.circle,
        border: Border.all(
          color: color.withValues(alpha: 0.25),
          width: 2,
        ),
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: color.withValues(alpha: 0.15),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/images/app_logo.png',
          width: size,
          height: size,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return Padding(
              padding: EdgeInsets.all(size * 0.12),
              child: CustomPaint(
                painter: _MotherCalfPainter(color: color),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _MotherCalfPainter extends CustomPainter {
  final Color color;
  _MotherCalfPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final motherPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final calfPaint = Paint()
      ..color = color.withValues(alpha: 0.85)
      ..style = PaintingStyle.fill;

    final spotPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..style = PaintingStyle.fill;

    final hornStroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.045
      ..strokeCap = StrokeCap.round;

    // ---------------- 1. MOTHER COW (LEFT / BACK) ----------------
    // Mother body (rounded rectangle)
    final motherBody = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.08, h * 0.34, w * 0.50, h * 0.28),
      Radius.circular(w * 0.10),
    );
    canvas.drawRRect(motherBody, motherPaint);

    // Mother legs
    final legW = w * 0.065;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.12, h * 0.58, legW, h * 0.27),
        Radius.circular(legW * 0.4),
      ),
      motherPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.23, h * 0.58, legW, h * 0.25),
        Radius.circular(legW * 0.4),
      ),
      motherPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.44, h * 0.58, legW, h * 0.27),
        Radius.circular(legW * 0.4),
      ),
      motherPaint,
    );

    // Mother neck & head (raised on right of her body, looking toward calf)
    final motherNeck = Path()
      ..moveTo(w * 0.46, h * 0.38)
      ..lineTo(w * 0.58, h * 0.20)
      ..lineTo(w * 0.68, h * 0.26)
      ..lineTo(w * 0.55, h * 0.46)
      ..close();
    canvas.drawPath(motherNeck, motherPaint);

    // Mother head
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.63, h * 0.22),
        width: w * 0.22,
        height: h * 0.17,
      ),
      motherPaint,
    );

    // Mother horns (curved upward)
    final hornPath = Path()
      ..moveTo(w * 0.57, h * 0.15)
      ..quadraticBezierTo(w * 0.53, h * 0.06, w * 0.59, h * 0.05)
      ..moveTo(w * 0.66, h * 0.15)
      ..quadraticBezierTo(w * 0.71, h * 0.06, w * 0.65, h * 0.05);
    canvas.drawPath(hornPath, hornStroke);

    // Mother ear
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.53, h * 0.19),
        width: w * 0.09,
        height: h * 0.045,
      ),
      motherPaint,
    );

    // Mother tail
    final tailStroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.035
      ..strokeCap = StrokeCap.round;
    final tailPath = Path()
      ..moveTo(w * 0.09, h * 0.38)
      ..quadraticBezierTo(w * 0.02, h * 0.48, w * 0.04, h * 0.62);
    canvas.drawPath(tailPath, tailStroke);

    // Dairy spots on mother cow + eye
    canvas.drawCircle(Offset(w * 0.26, h * 0.45), w * 0.065, spotPaint);
    canvas.drawCircle(Offset(w * 0.40, h * 0.49), w * 0.045, spotPaint);
    canvas.drawCircle(Offset(w * 0.65, h * 0.21), w * 0.022, spotPaint);

    // ---------------- 2. SMALL CALF (FRONT / RIGHT) ----------------
    // White outline halo behind calf so it stands out clearly against mother
    final haloPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.04;

    final calfBodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.54, h * 0.56, w * 0.34, h * 0.19),
      Radius.circular(w * 0.07),
    );
    canvas.drawRRect(calfBodyRect, haloPaint);
    canvas.drawRRect(calfBodyRect, calfPaint);

    // Calf legs
    final calfLegW = w * 0.048;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.57, h * 0.72, calfLegW, h * 0.17),
        Radius.circular(calfLegW * 0.4),
      ),
      calfPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.80, h * 0.72, calfLegW, h * 0.17),
        Radius.circular(calfLegW * 0.4),
      ),
      calfPaint,
    );

    // Calf head (facing left/up toward mother cow)
    final calfHeadRect = Rect.fromCenter(
      center: Offset(w * 0.54, h * 0.50),
      width: w * 0.16,
      height: h * 0.13,
    );
    canvas.drawOval(calfHeadRect, haloPaint);
    canvas.drawOval(calfHeadRect, calfPaint);

    // Calf ear
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.61, h * 0.46),
        width: w * 0.07,
        height: h * 0.035,
      ),
      calfPaint,
    );

    // Calf spot & eye
    canvas.drawCircle(Offset(w * 0.72, h * 0.64), w * 0.04, spotPaint);
    canvas.drawCircle(Offset(w * 0.52, h * 0.49), w * 0.018, spotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
