import 'package:flutter/material.dart';
import 'package:batalha_pokmon/theme.dart';

class PackWidget extends StatelessWidget {
  final VoidCallback? onTap;
  final bool disabled;

  const PackWidget({
    super.key,
    this.onTap,
    this.disabled = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: disabled ? null : onTap,
      child: Container(
        width: 180,
        height: 240,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: disabled
                ? [
                    Colors.grey.withValues(alpha: 0.3),
                    Colors.grey.withValues(alpha: 0.1),
                  ]
                : [
                    Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.8),
                    Theme.of(context)
                        .colorScheme
                        .secondary
                        .withValues(alpha: 0.6),
                  ],
          ),
          border: Border.all(
            color:
                disabled ? Colors.grey : Theme.of(context).colorScheme.primary,
            width: 3,
          ),
          boxShadow: disabled
              ? []
              : [
                  BoxShadow(
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.4),
                    blurRadius: 20,
                    spreadRadius: 4,
                  ),
                ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.catching_pokemon,
              size: 80,
              color: disabled
                  ? Colors.grey
                  : isDark
                      ? DarkModeColors.darkOnPrimary
                      : LightModeColors.lightOnPrimary,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'PACOTE',
              style: context.textStyles.titleLarge?.bold.withColor(
                disabled
                    ? Colors.grey
                    : isDark
                        ? DarkModeColors.darkOnPrimary
                        : LightModeColors.lightOnPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '5 CARTAS',
              style: context.textStyles.bodyMedium?.withColor(
                disabled
                    ? Colors.grey
                    : isDark
                        ? DarkModeColors.darkOnPrimary.withValues(alpha: 0.8)
                        : LightModeColors.lightOnPrimary.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
