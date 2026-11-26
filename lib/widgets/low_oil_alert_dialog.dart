import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../constants/app_constants.dart';
import '../constants/thresholds.dart';
import '../models/transformer_model.dart';
import '../theme/app_theme.dart';

class LowOilAlertDialog extends StatelessWidget {
  final TransformerModel transformer;
  final VoidCallback onAcknowledge;
  final VoidCallback onViewTransformer;

  const LowOilAlertDialog({
    super.key,
    required this.transformer,
    required this.onAcknowledge,
    required this.onViewTransformer,
  });

  static Future<void> show(
    BuildContext context, {
    required TransformerModel transformer,
    required VoidCallback onAcknowledge,
    required VoidCallback onViewTransformer,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => LowOilAlertDialog(
        transformer: transformer,
        onAcknowledge: onAcknowledge,
        onViewTransformer: onViewTransformer,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final oilPercent = transformer.oilLevel.toStringAsFixed(0);
    final minPercent = SensorThresholds.oilCriticalBelow.toStringAsFixed(0);

    return PopScope(
      canPop: false,
      child: AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        contentPadding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: AppColors.criticalSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      LucideIcons.droplet,
                      color: AppColors.critical,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CRITICAL ALERT',
                          style: TextStyle(
                            color: AppColors.critical,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'TRANSFORMER OIL LEVEL LOW',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.softSurfaceColor(context),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.borderColor(context)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${transformer.id} – ${transformer.name}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _LevelBox(
                            label: 'Current Oil Level',
                            value: '$oilPercent%',
                            color: AppColors.critical,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _LevelBox(
                            label: 'Minimum Configured',
                            value: '$minPercent%',
                            color: AppColors.secondaryInk(context),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      height: 10,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.pillTrackColor(context),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: (transformer.oilLevel / 100).clamp(0.08, 1.0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.critical,
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'The transformer oil level has dropped below the configured minimum. '
                'Immediate inspection by qualified maintenance personnel is recommended.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      height: 1.4,
                    ),
              ),
              const SizedBox(height: 14),
              Text(
                'Recommended Actions',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.secondaryInk(context),
                ),
              ),
              const SizedBox(height: 8),
              ...List.generate(
                AppConstants.lowOilRecommendedActions.length,
                (i) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${i + 1}. ',
                        style: TextStyle(
                          color: AppColors.primaryInk(context),
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          AppConstants.lowOilRecommendedActions[i],
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontSize: 12.5,
                                height: 1.35,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        onViewTransformer();
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primaryInk(context),
                        side: BorderSide(color: AppColors.borderColor(context)),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: const Text('View Unit'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        onAcknowledge();
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.critical,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: const Text('Acknowledge Alert'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LevelBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _LevelBox({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.cardColor(context),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
