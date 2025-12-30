import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/pokemon_card.dart';
import '../theme.dart';

class PokemonCardWidget extends StatelessWidget {
  final PokemonCard card;
  final bool isSelected;
  final VoidCallback? onTap;
  final double scale;
  final bool showStats;

  const PokemonCardWidget({
    super.key,
    required this.card,
    this.isSelected = false,
    this.onTap,
    this.scale = 1.0,
    this.showStats = true,
  });

  Color _getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'fogo':
      case 'fire':
        return Colors.orange;
      case 'água':
      case 'water':
        return Colors.blue;
      case 'grama':
      case 'grass':
        return Colors.green;
      case 'elétrico':
      case 'electric':
        return Colors.amber;
      case 'psíquico':
      case 'psychic':
        return Colors.purple;
      case 'gelo':
      case 'ice':
        return Colors.cyanAccent;
      case 'dragão':
      case 'dragon':
        return Colors.indigo;
      case 'noturno':
      case 'dark':
        return Colors.grey[800]!;
      case 'fada':
      case 'fairy':
        return Colors.pinkAccent;
      case 'metal':
      case 'steel':
        return Colors.blueGrey;
      case 'terra':
      case 'ground':
        return Colors.brown;
      case 'rocha':
      case 'rock':
        return Colors.grey;
      case 'lutador':
      case 'fighting':
        return Colors.redAccent;
      case 'fantasma':
      case 'ghost':
        return Colors.deepPurple;
      case 'venenoso':
      case 'poison':
        return Colors.purpleAccent;
      case 'inseto':
      case 'bug':
        return Colors.lightGreen;
      case 'voador':
      case 'flying':
        return Colors.lightBlueAccent;
      default:
        return Colors.grey[400]!;
    }
  }

  Color _getRarityColor(CardRarity rarity) {
    switch (rarity) {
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
    final typeColor = _getTypeColor(card.types.first);
    final rarityColor = _getRarityColor(card.rarity);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.identity()..scale(isSelected ? 0.95 : 1.0),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          border: isSelected
              ? Border.all(color: Colors.blueAccent, width: 3)
              : Border.all(color: rarityColor.withOpacity(0.5), width: 1),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: Colors.blueAccent.withOpacity(0.4),
                blurRadius: 12,
                spreadRadius: 2,
              )
            else
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
          ],
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              typeColor.withOpacity(0.1),
              typeColor.withOpacity(0.05),
            ],
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              // Background Decor
              Positioned(
                right: -20,
                top: -20,
                child: Opacity(
                  opacity: 0.1,
                  child: Icon(
                    Icons.catching_pokemon,
                    size: 100,
                    color: typeColor,
                  ),
                ),
              ),

              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            card.name,
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: typeColor.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            card.hp.toString(),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: typeColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Image Area
                  Expanded(
                    child: Center(
                      child: Hero(
                        tag: 'pokemon_${card.id}',
                        child: _buildPokemonImage(),
                      ),
                    ),
                  ),

                  // Footer / Stats
                  if (showStats)
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.05),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatIcon(
                              Icons.flash_on, card.attack, Colors.red),
                          _buildStatIcon(
                              Icons.shield, card.defense, Colors.blue),
                          _buildStatIcon(Icons.speed, card.speed, Colors.green),
                        ],
                      ),
                    ),
                ],
              ),

              // Rarity Badge
              Positioned(
                  left: 0,
                  top: 0,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: rarityColor,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(16),
                        bottomRight: Radius.circular(8),
                      ),
                    ),
                  ))
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPokemonImage() {
    if (card.imageUrl.isEmpty) {
      return Icon(Icons.help_outline, size: 50, color: Colors.grey[400]);
    }

    if (card.imageUrl.endsWith('.svg')) {
      return SvgPicture.network(
        card.imageUrl,
        fit: BoxFit.contain,
        placeholderBuilder: (context) =>
            Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    } else {
      return CachedNetworkImage(
        imageUrl: card.imageUrl,
        fit: BoxFit.contain,
        placeholder: (context, url) =>
            Center(child: CircularProgressIndicator(strokeWidth: 2)),
        errorWidget: (context, url, error) =>
            Icon(Icons.broken_image, color: Colors.grey),
      );
    }
  }

  Widget _buildStatIcon(IconData icon, int value, Color color) {
    return Column(
      children: [
        Icon(icon, size: 14, color: color.withOpacity(0.7)),
        const SizedBox(height: 2),
        Text(
          value.toString(),
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
