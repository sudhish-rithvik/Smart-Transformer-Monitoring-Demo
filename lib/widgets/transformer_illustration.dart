import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Clean monochrome geometric transformer/substation illustration for the Home hero.
class TransformerHeroIllustration extends StatelessWidget {
  const TransformerHeroIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: 128,
      height: 86,
      child: CustomPaint(
        painter: _SubstationIllustrationPainter(isDark: isDark),
      ),
    );
  }
}

class _SubstationIllustrationPainter extends CustomPainter {
  final bool isDark;

  _SubstationIllustrationPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final ink = isDark ? AppColors.textPrimary : const Color(0xFF111315);
    final midGray = isDark ? AppColors.surfaceElevated : const Color(0xFFDDE0E6);
    final softGray = isDark ? AppColors.surfaceHighlight : const Color(0xFFECEDF1);
    final white = isDark ? AppColors.surface : Colors.white;

    // Ground curve silhouette
    final groundPaint = Paint()..color = ink;
    final groundPath = Path()
      ..moveTo(0, size.height)
      ..quadraticBezierTo(
        size.width * 0.28,
        size.height * 0.68,
        size.width * 0.64,
        size.height * 0.88,
      )
      ..quadraticBezierTo(
        size.width * 0.85,
        size.height * 0.72,
        size.width,
        size.height,
      )
      ..close();
    canvas.drawPath(groundPath, groundPaint);

    // Main substation housing body
    final bodyRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(26, 26, 60, 56),
      const Radius.circular(6),
    );
    canvas.drawRRect(bodyRect, Paint()..color = white);
    canvas.drawRRect(
      bodyRect,
      Paint()
        ..color = midGray
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Side cooling fin block
    final sideRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(84, 34, 24, 48),
      const Radius.circular(5),
    );
    canvas.drawRRect(sideRect, Paint()..color = midGray);

    // Cooling fin ribs
    for (int i = 0; i < 3; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(90, 42.0 + i * 11, 12, 5),
          const Radius.circular(2.5),
        ),
        Paint()..color = white,
      );
    }

    // Crisp pitched roof / bushing cap
    final roofPaint = Paint()
      ..color = ink
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    final roof = Path()
      ..moveTo(18, 34)
      ..lineTo(56, 10)
      ..lineTo(94, 34);
    canvas.drawPath(roof, roofPaint);

    // High-voltage bushings on top
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(34, 8, 7, 14),
        const Radius.circular(2),
      ),
      Paint()..color = ink,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(71, 8, 7, 14),
        const Radius.circular(2),
      ),
      Paint()..color = softGray,
    );

    // Center gauge / core badge inside transformer
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(44, 36, 24, 34),
        const Radius.circular(12),
      ),
      Paint()..color = softGray,
    );
    canvas.drawCircle(const Offset(56, 58), 5.5, Paint()..color = ink);
    canvas.drawLine(
      const Offset(56, 42),
      const Offset(56, 58),
      Paint()
        ..color = ink
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );

    // Subtle telemetry signal arcs
    final signalPaint = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(104, 24), radius: 8),
      -mathPiOver4 * 3,
      mathPiOver2,
      false,
      signalPaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(104, 24), radius: 14),
      -mathPiOver4 * 3,
      mathPiOver2,
      false,
      signalPaint,
    );
  }

  static const double mathPiOver4 = 0.78539816339;
  static const double mathPiOver2 = 1.57079632679;

  @override
  bool shouldRepaint(covariant _SubstationIllustrationPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
