import 'package:flutter/material.dart';
import 'package:batalha_pokmon/models/daily_mission.dart';
import 'package:batalha_pokmon/theme.dart';

class MissionCard extends StatelessWidget {
  final DailyMission mission;
  final VoidCallback? onClaim;

  const MissionCard({
    super.key,
    required this.mission,
    this.onClaim,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: AppSpacing.verticalSm,
      padding: AppSpacing.paddingMd,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _getMissionIcon(),
                color: Theme.of(context).colorScheme.primary,
                size: 24,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mission.title,
                      style: context.textStyles.titleMedium?.bold,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      mission.description,
                      style: context.textStyles.bodySmall?.withColor(
                        Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Progresso',
                          style: context.textStyles.labelSmall,
                        ),
                        Text(
                          '${mission.progress}/${mission.target}',
                          style: context.textStyles.labelSmall?.bold,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      child: LinearProgressIndicator(
                        value: mission.progressPercentage,
                        backgroundColor: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Theme.of(context).colorScheme.primary,
                        ),
                        minHeight: 8,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              if (mission.completed && onClaim != null)
                ElevatedButton.icon(
                  onPressed: onClaim,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                  icon: const Icon(Icons.card_giftcard, size: 18),
                  label: Text('+${mission.reward}'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  IconData _getMissionIcon() {
    switch (mission.type) {
      case MissionType.viewCards:
        return Icons.visibility;
      case MissionType.openPacks:
        return Icons.shopping_bag;
      case MissionType.collectCards:
        return Icons.collections;
    }
  }
}
