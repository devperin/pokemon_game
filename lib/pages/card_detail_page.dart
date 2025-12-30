import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:batalha_pokmon/models/pokemon_card.dart';
import 'package:batalha_pokmon/widgets/stats_bar.dart';
import 'package:batalha_pokmon/theme.dart';

class CardDetailPage extends StatelessWidget {
  final PokemonCard card;

  const CardDetailPage({super.key, required this.card});

  Color _getRarityColor() {
    switch (card.rarity) {
      case CardRarity.common:
        return RarityColors.common;
      case CardRarity.uncommon:
        return RarityColors.uncommon;
      case CardRarity.rare:
        return RarityColors.rare;
      case CardRarity.legendary:
        return RarityColors.legendary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final rarityColor = card.isShiny ? RarityColors.shiny : _getRarityColor();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                children: [
                  Container(
                    height: MediaQuery.of(context).size.height *
                        0.45, // Responsive height
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment.center,
                        radius: 0.8,
                        colors: [
                          rarityColor.withValues(alpha: 0.5),
                          Theme.of(context).colorScheme.surface,
                        ],
                      ),
                    ),
                    child: Hero(
                      tag: 'card_${card.id}_detail',
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: card.imageUrl.endsWith('.svg')
                            ? SvgPicture.network(
                                card.imageUrl,
                                fit: BoxFit.contain,
                                placeholderBuilder: (context) => Center(
                                  child: CircularProgressIndicator(
                                      color: rarityColor),
                                ),
                              )
                            : CachedNetworkImage(
                                imageUrl: card.imageUrl,
                                fit: BoxFit.contain,
                                placeholder: (context, url) => Center(
                                  child: CircularProgressIndicator(
                                      color: rarityColor),
                                ),
                                errorWidget: (context, url, error) => Icon(
                                  Icons.catching_pokemon,
                                  size: 120,
                                  color: rarityColor.withValues(alpha: 0.5),
                                ),
                              ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 16,
                    left: 16,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .surface
                            .withValues(alpha: 0.9),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: Icon(Icons.arrow_back,
                            color: Theme.of(context).colorScheme.onSurface),
                        onPressed: () => context.pop(),
                      ),
                    ),
                  ),
                  if (card.isShiny)
                    Positioned(
                      top: 16,
                      right: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                        decoration: BoxDecoration(
                          color: RarityColors.shiny,
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          boxShadow: [
                            BoxShadow(
                              color: RarityColors.shiny.withValues(alpha: 0.5),
                              blurRadius: 8,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.auto_awesome,
                                color: Colors.white, size: 18),
                            const SizedBox(width: AppSpacing.xs),
                            Text(
                              'SHINY',
                              style: context.textStyles.labelLarge?.bold
                                  .withColor(Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              Padding(
                padding: AppSpacing.paddingLg,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                card.name,
                                style: context.textStyles.headlineMedium?.bold
                                    .withColor(rarityColor),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                '#${card.id.toString().padLeft(3, '0')}',
                                style:
                                    context.textStyles.titleMedium?.withColor(
                                  Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.sm,
                          ),
                          decoration: BoxDecoration(
                            color: rarityColor.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: Border.all(color: rarityColor, width: 2),
                          ),
                          child: Text(
                            card.rarityLabel,
                            style: context.textStyles.labelLarge?.bold
                                .withColor(rarityColor),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Tipos',
                      style: context.textStyles.titleMedium?.bold,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      children: card.types
                          .map((type) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                  vertical: AppSpacing.sm,
                                ),
                                decoration: BoxDecoration(
                                  color: rarityColor.withValues(alpha: 0.15),
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.md),
                                  border: Border.all(
                                      color:
                                          rarityColor.withValues(alpha: 0.5)),
                                ),
                                child: Text(
                                  type,
                                  style: context.textStyles.bodyMedium
                                      ?.withColor(rarityColor),
                                ),
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      'Estatísticas',
                      style: context.textStyles.titleMedium?.bold,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      padding: AppSpacing.paddingMd,
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Column(
                        children: [
                          StatsBar(
                            label: 'HP',
                            value: card.hp,
                            color: Colors.green,
                          ),
                          StatsBar(
                            label: 'Ataque',
                            value: card.attack,
                            color: Colors.red,
                          ),
                          StatsBar(
                            label: 'Defesa',
                            value: card.defense,
                            color: Colors.blue,
                          ),
                          StatsBar(
                            label: 'Velocidade',
                            value: card.speed,
                            color: Colors.orange,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      'Habilidades',
                      style: context.textStyles.titleMedium?.bold,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (card.abilities.isEmpty)
                      const Text('Nenhuma habilidade conhecida.')
                    else
                      ...card.abilities.map((ability) => Container(
                            margin: const EdgeInsets.symmetric(
                                vertical: AppSpacing.xs),
                            padding: AppSpacing.paddingMd,
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              border: Border.all(
                                color: Theme.of(context)
                                    .colorScheme
                                    .outlineVariant,
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        ability.name,
                                        style: context
                                            .textStyles.titleMedium?.bold,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Poder: ${ability.power} | Precisão: ${ability.accuracy}%',
                                        style: context.textStyles.bodySmall,
                                      ),
                                      Text(
                                        'Custo: ${ability.energyCost} EN',
                                        style: context.textStyles.bodySmall
                                            ?.withColor(Colors.blueAccent),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[800],
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    ability.type,
                                    style: const TextStyle(
                                        color: Colors.white, fontSize: 12),
                                  ),
                                ),
                              ],
                            ),
                          )),
                    const SizedBox(height: AppSpacing.xl),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
