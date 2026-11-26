import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_constants.dart';
import '../providers/transformer_provider.dart';
import '../theme/app_theme.dart';

class DemoModeBadge extends StatelessWidget {
  final bool compact;

  const DemoModeBadge({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final isOffline = context.select<TransformerProvider, bool>(
      (p) => p.isConnectionLost,
    );
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: isOffline
            ? AppColors.criticalSoft
            : (isDark ? AppColors.surfaceHighlight : AppColors.lightPillTrack),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isOffline
              ? AppColors.critical.withValues(alpha: 0.45)
              : AppColors.borderColor(context),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: isOffline ? AppColors.critical : AppColors.healthy,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            isOffline ? 'LORA OFFLINE' : AppConstants.demoBadgeLabel,
            style: TextStyle(
              color: isOffline
                  ? AppColors.critical
                  : AppColors.primaryInk(context),
              fontSize: compact ? 9.5 : 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}
