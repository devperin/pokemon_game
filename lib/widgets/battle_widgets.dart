import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/battle_models.dart';

class BattleHealthBar extends StatelessWidget {
  final int current;
  final int max;
  final String label;

  const BattleHealthBar({
    super.key,
    required this.current,
    required this.max,
    this.label = 'HP',
  });

  @override
  Widget build(BuildContext context) {
    final double percentage = (current / max).clamp(0.0, 1.0);

    Color barColor = Colors.green;
    if (percentage < 0.5) barColor = Colors.yellow;
    if (percentage < 0.2) barColor = Colors.red;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
            Text('$current/$max', style: const TextStyle(fontSize: 10)),
          ],
        ),
        const SizedBox(height: 2),
        Container(
          height: 10,
          decoration: BoxDecoration(
            color: Colors.grey[800],
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: Colors.grey[600]!, width: 1),
          ),
          child: Stack(
            children: [
              AnimatedFractionallySizedBox(
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOut,
                widthFactor: percentage,
                child: Container(
                  decoration: BoxDecoration(
                    color: barColor,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class BattleEnergyBar extends StatelessWidget {
  final int current;
  final int max;

  const BattleEnergyBar({super.key, required this.current, this.max = 100});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('EN',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                    color: Colors.blueAccent)),
            Text('$current',
                style: const TextStyle(fontSize: 10, color: Colors.blueAccent)),
          ],
        ),
        const SizedBox(height: 2),
        Container(
          height: 6,
          decoration: BoxDecoration(
            color: Colors.grey[900],
            borderRadius: BorderRadius.circular(3),
          ),
          child: FractionallySizedBox(
            widthFactor: (current / max).clamp(0.0, 1.0),
            child: Container(
              decoration: BoxDecoration(
                  color: Colors.blueAccent,
                  borderRadius: BorderRadius.circular(3),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.blue.withOpacity(0.5), blurRadius: 4)
                  ]),
            ),
          ),
        ).animate(target: current > 0 ? 1 : 0).shimmer(duration: 1000.ms),
      ],
    );
  }
}

class PokemonBattleDisplay extends StatelessWidget {
  final BattlePokemon pokemon;
  final bool isUser;

  const PokemonBattleDisplay({
    super.key,
    required this.pokemon,
    required this.isUser,
  });

  Color _getTypeColor(String type) {
    // Simplified type color logic
    switch (type.toLowerCase()) {
      case 'fire':
      case 'fogo': // Portuguese
        return Colors.red;
      case 'water':
      case 'água': // Portuguese
        return Colors.blue;
      case 'grass':
      case 'planta': // Portuguese
        return Colors.green;
      case 'electric':
      case 'elétrico': // Portuguese
        return Colors.amber;
      case 'psychic':
      case 'psíquico':
        return Colors.purple;
      case 'ice':
      case 'gelo':
        return Colors.cyanAccent;
      case 'dragon':
      case 'dragão':
        return Colors.indigo;
      case 'dark':
      case 'sombrio':
        return Colors.grey[850]!;
      case 'fairy':
      case 'fada':
        return Colors.pinkAccent;
      case 'fighting':
      case 'lutador':
        return Colors.orange[900]!;
      default:
        return Colors.grey;
    }
  }

  IconData _getTypeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'fire':
      case 'fogo':
        return Icons.local_fire_department;
      case 'water':
      case 'água':
        return Icons.water_drop;
      case 'grass':
      case 'planta':
        return Icons.grass;
      case 'electric':
      case 'elétrico':
        return Icons.flash_on;
      case 'psychic':
      case 'psíquico':
        return Icons.psychology;
      case 'ice':
      case 'gelo':
        return Icons.ac_unit;
      case 'dragon':
      case 'dragão':
        return Icons.auto_awesome;
      case 'dark':
      case 'sombrio':
        return Icons.dark_mode;
      case 'fairy':
      case 'fada':
        return Icons.star;
      case 'fighting':
      case 'lutador':
        return Icons.sports_mma;
      case 'bug':
      case 'inseto':
        return Icons.pest_control;
      case 'flying':
      case 'voador':
        return Icons.air;
      case 'poison':
      case 'veneno':
        return Icons.science;
      case 'ground':
      case 'terra':
        return Icons.landscape;
      case 'rock':
      case 'pedra':
        return Icons.terrain;
      case 'ghost':
      case 'fantasma': // Portuguese
        return Icons.visibility_off;
      case 'steel':
      case 'metálico': // Portuguese
        return Icons.settings;
      case 'normal':
        return Icons.circle_outlined;
      default:
        return Icons.help_outline;
    }
  }

  LinearGradient _getTypeGradient(String type) {
    Color baseColor = _getTypeColor(type);
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        baseColor.withOpacity(0.4),
        baseColor.withOpacity(0.1),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final typeColor = _getTypeColor(pokemon.baseData.types.first);

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
          gradient: _getTypeGradient(pokemon.baseData.types.first),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: pokemon.baseData.rarityColor.withOpacity(0.8),
            width: 3,
          ),
          boxShadow: [
            BoxShadow(
              color: typeColor.withOpacity(0.2),
              blurRadius: 10,
              spreadRadius: 2,
            ),
            BoxShadow(
              color: Colors.black45,
              blurRadius: 4,
              offset: Offset(2, 2),
            )
          ]),
      child: Column(
        children: [
          // Header: Name + Type Icon
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (pokemon.baseData.types.isNotEmpty)
                Container(
                  padding: EdgeInsets.all(4),
                  decoration: BoxDecoration(
                      color: Colors.black26, shape: BoxShape.circle),
                  child: Icon(
                    _getTypeIcon(pokemon.baseData.types.first),
                    color: typeColor,
                    size: 14,
                  ),
                ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  pokemon.baseData.name.toUpperCase(),
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontWeight: FontWeight.w900, // Bolder
                      color: Colors.white,
                      fontSize: 12,
                      letterSpacing: 0.5,
                      shadows: [Shadow(color: Colors.black, blurRadius: 2)]),
                ),
              ),
            ],
          ),

          // Rarity Label
          Container(
            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(
                color: pokemon.baseData.rarityColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                    color: pokemon.baseData.rarityColor.withOpacity(0.5),
                    width: 0.5)),
            child: Text(pokemon.baseData.rarity.toUpperCase(),
                style: TextStyle(
                    color: pokemon.baseData.rarityColor,
                    fontSize: 8,
                    fontWeight: FontWeight.bold)),
          ),

          // Stats Row: ATK / DEF - Improved Layout
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4.0),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                  color: Colors.black38,
                  borderRadius: BorderRadius.circular(8)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Attack
                  Icon(Icons.flash_on, color: Colors.orangeAccent, size: 10),
                  const SizedBox(width: 2),
                  Text('${pokemon.baseData.attack}',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold)),

                  Container(
                      margin: EdgeInsets.symmetric(horizontal: 6),
                      width: 1,
                      height: 10,
                      color: Colors.white24),

                  // Defense
                  Icon(Icons.shield, color: Colors.blueAccent, size: 10),
                  const SizedBox(width: 2),
                  Text('${pokemon.baseData.defense}',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),

          // Image & Effects
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Add subtle glow behind image
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [
                    BoxShadow(
                        color: typeColor.withOpacity(0.3),
                        blurRadius: 30,
                        spreadRadius: 5)
                  ]),
                ),

                _buildPokemonSprite(pokemon.baseData.imageUrl)
                    .animate(
                      target: pokemon.currentHp < pokemon.maxHp * 0.3 ? 1 : 0,
                      onPlay: (controller) => controller.repeat(),
                    )
                    .shake(
                        hz: 8,
                        offset: const Offset(2, 0)) // Faster shake for Low HP
                    .tint(color: Colors.red), // Red tint for Low HP

                if (pokemon.statusEffects.isNotEmpty)
                  Positioned(
                      top: 0,
                      right: 0,
                      child: Container(
                              padding: EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle,
                                  border:
                                      Border.all(color: Colors.purpleAccent)),
                              child: Icon(Icons.bubble_chart,
                                  color: Colors.purpleAccent, size: 16))
                          .animate()
                          .scale(duration: 500.ms, curve: Curves.easeInOut))
              ],
            ),
          ),

          const SizedBox(height: 8),
          BattleHealthBar(current: pokemon.currentHp, max: pokemon.maxHp),
          const SizedBox(height: 4),
          BattleEnergyBar(current: pokemon.currentEnergy),
        ],
      ),
    );
  }

  Widget _buildPokemonSprite(String imageUrl) {
    if (imageUrl.isEmpty) {
      return const Icon(Icons.help_outline, size: 50, color: Colors.grey);
    }

    if (imageUrl.endsWith('.svg')) {
      return SvgPicture.network(
        imageUrl,
        fit: BoxFit.contain,
        placeholderBuilder: (context) =>
            const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    } else {
      return CachedNetworkImage(
        imageUrl: imageUrl,
        fit: BoxFit.contain,
        placeholder: (context, url) =>
            const Center(child: CircularProgressIndicator(strokeWidth: 2)),
        errorWidget: (context, url, error) =>
            const Icon(Icons.broken_image, color: Colors.grey),
      );
    }
  }
}
