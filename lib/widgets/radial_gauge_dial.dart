import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/transformer_model.dart';
import '../theme/app_theme.dart';
import '../utilities/formatters.dart';

/// Minimalist radial tick-mark dial gauge modeled after clean smart-control UI.
class RadialGaugeDial extends StatelessWidget {
  final String valueText;
  final String unitText;
  final String minLabel;
  final String maxLabel;
  final String statusLabel;
  final double progress;
  final HealthStatus status;

  const RadialGaugeDial({
    super.key,
    required this.valueText,
    required this.unitText,
    required this.minLabel,
    required this.maxLabel,
    required this.statusLabel,
    required this.progress,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final clamped = progress.clamp(0.0, 1.0);
    final activeColor = status == HealthStatus.healthy
        ? AppColors.primaryInk(context)
        : Formatters.healthColor(status);

    return SizedBox(
      height: 270,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Top status label above the center tick
          Positioned(
            top: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: status == HealthStatus.healthy
                    ? Colors.transparent
                    : activeColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                statusLabel,
                style: TextStyle(
                  color: status == HealthStatus.healthy
                      ? AppColors.primaryInk(context)
                      : activeColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          // Radial tick marks & indicator triangle
          Positioned.fill(
            top: 18,
            child: CustomPaint(
              painter: _DialTicksPainter(
                progress: clamped,
                activeColor: activeColor,
                inactiveColor: isDark
                    ? AppColors.border
                    : const Color(0xFFD5D8DF),
              ),
            ),
          ),

          // Min & Max labels flanking the lower arc
          Positioned(
            left: 16,
            bottom: 66,
            child: Text(
              minLabel,
              style: TextStyle(
                color: AppColors.secondaryInk(context),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Positioned(
            right: 16,
            bottom: 66,
            child: Text(
              maxLabel,
              style: TextStyle(
                color: AppColors.secondaryInk(context),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          // Soft elevated circular center disc
          Positioned(
            top: 66,
            child: Container(
              width: 168,
              height: 168,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark ? AppColors.surface : AppColors.lightSurface,
                boxShadow: isDark
                    ? [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.35),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ]
                    : const [
                        BoxShadow(
                          color: Color(0x12000000),
                          blurRadius: 26,
                          spreadRadius: 2,
                          offset: Offset(0, 10),
                        ),
                      ],
                border: Border.all(
                  color: isDark
                      ? AppColors.border
                      : const Color(0xFFF0F1F4),
                  width: 6,
                ),
              ),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      valueText,
                      style: TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.w300,
                        letterSpacing: -1.5,
                        color: AppColors.primaryInk(context),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 6, left: 2),
                      child: Text(
                        unitText,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w400,
                          color: AppColors.secondaryInk(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DialTicksPainter extends CustomPainter {
  final double progress;
  final Color activeColor;
  final Color inactiveColor;

  _DialTicksPainter({
    required this.progress,
    required this.activeColor,
    required this.inactiveColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.52);
    final outerRadius = math.min(size.width, size.height) * 0.45;
    const totalTicks = 34;
    const startAngle = math.pi * 0.80; // ~144°
    const sweepAngle = math.pi * 1.40; // ~252°

    final activeTickCount = (progress * totalTicks).round();

    for (int i = 0; i <= totalTicks; i++) {
      final t = i / totalTicks;
      final angle = startAngle + sweepAngle * t;
      final isCenterTick = i == totalTicks ~/ 2;
      final isActive = i <= activeTickCount;

      final tickLength = isCenterTick ? 11.0 : 6.0;
      final innerR = outerRadius - tickLength;

      final p1 = Offset(
        center.dx + innerR * math.cos(angle),
        center.dy + innerR * math.sin(angle),
      );
      final p2 = Offset(
        center.dx + outerRadius * math.cos(angle),
        center.dy + outerRadius * math.sin(angle),
      );

      final paint = Paint()
        ..color = isActive ? activeColor : inactiveColor
        ..strokeWidth = isCenterTick ? 2.4 : 1.7
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(p1, p2, paint);
    }

    // Small pointer dot / marker inside the arc at current value angle
    final pointerAngle = startAngle + sweepAngle * progress;
    final pointerR = outerRadius - 19;
    final pointerPos = Offset(
      center.dx + pointerR * math.cos(pointerAngle),
      center.dy + pointerR * math.sin(pointerAngle),
    );

    final dotPaint = Paint()..color = activeColor;
    canvas.drawCircle(pointerPos, 4.2, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _DialTicksPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.inactiveColor != inactiveColor;
  }
}
