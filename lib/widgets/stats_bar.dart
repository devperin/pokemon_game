import 'package:flutter/material.dart';
import 'package:batalha_pokmon/theme.dart';

class StatsBar extends StatelessWidget {
  final String label;
  final int value;
  final int maxValue;
  final Color color;

  const StatsBar({
    super.key,
    required this.label,
    required this.value,
    this.maxValue = 255,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = (value / maxValue).clamp(0.0, 1.0);

    return Padding(
      padding: AppSpacing.verticalXs,
      child: Row(
        children: [
          SizedBox(
            width: 60,
            child: Text(
              label,
              style: context.textStyles.bodySmall?.medium,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Stack(
              children: [
                Container(
                  height: 20,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    border: Border.all(
                      color: color.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: percentage,
                  child: Container(
                    height: 20,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          color,
                          color.withValues(alpha: 0.7),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          SizedBox(
            width: 40,
            child: Text(
              value.toString(),
              style: context.textStyles.bodySmall?.bold.withColor(color),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}
