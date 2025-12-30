import 'package:batalha_pokmon/services/pokeapi_service.dart';

enum MoveCategory { physical, special, status }

enum StatusType { poison, stun, burn, none }

enum ElementalType {
  normal,
  fire,
  water,
  grass,
  electric,
  ice,
  fighting,
  poison,
  ground,
  flying,
  psychic,
  bug,
  rock,
  ghost,
  dragon,
  steel,
  dark,
  fairy
}

class StatusEffect {
  final StatusType type;
  int duration;
  final int damagePerTurn;

  StatusEffect({
    required this.type,
    required this.duration,
    this.damagePerTurn = 0,
  });
}

class BattleMove {
  final String name;
  final int power;
  final int accuracy;
  final ElementalType type;
  final int energyCost;
  final bool isUltimate;
  final String description;
  final int cooldown;
  final int criticalChance; // Include percentage (0-100)
  final StatusType statusEffect;
  final int statusChance;

  const BattleMove({
    required this.name,
    required this.power,
    required this.accuracy,
    required this.type,
    required this.energyCost,
    this.isUltimate = false,
    this.description = '',
    this.cooldown = 0,
    this.criticalChance = 5,
    this.statusEffect = StatusType.none,
    this.statusChance = 0,
  });

  factory BattleMove.basicAttack() {
    return const BattleMove(
      name: 'Ataque Básico',
      power: 20,
      accuracy: 100,
      type: ElementalType.normal,
      energyCost: -10, // Generates energy
      description: 'Gera 10 de energia.',
    );
  }

  factory BattleMove.defend() {
    return const BattleMove(
      name: 'Defender',
      power: 0,
      accuracy: 100,
      type: ElementalType.normal,
      energyCost: -5, // Generates energy
      description: 'Reduz o dano recebido e gera 5 de energia.',
      cooldown: 0,
    );
  }
}

class BattlePokemon {
  final PokemonApiData baseData;
  int currentHp;
  int currentEnergy;
  List<BattleMove> equippedMoves;
  bool isDefending;
  List<StatusEffect> statusEffects;
  Map<String, int> moveCooldowns; // Tracks remaining cooldowns by move name

  BattlePokemon({
    required this.baseData,
    required this.currentHp,
    this.currentEnergy = 0,
    required this.equippedMoves,
    this.isDefending = false,
    List<StatusEffect>? statusEffects,
    Map<String, int>? moveCooldowns,
  })  : this.statusEffects = statusEffects ?? [],
        this.moveCooldowns = moveCooldowns ?? {};

  factory BattlePokemon.fromApi(PokemonApiData data, List<BattleMove> moves) {
    return BattlePokemon(
      baseData: data,
      currentHp: data.hp * 5, // Stats in API are low, scaling up for battle
      equippedMoves: moves,
    );
  }

  int get maxHp => baseData.hp * 5;

  ElementalType get elementalType {
    // Basic mapping from string to enum, defaulting to normal if unknown
    try {
      if (baseData.types.isEmpty) return ElementalType.normal;
      final typeStr = baseData.types.first.toLowerCase();
      return ElementalType.values.firstWhere(
        (e) => e.name == typeStr,
        orElse: () => ElementalType.normal,
      );
    } catch (_) {
      return ElementalType.normal;
    }
  }
}

class BattleLogEntry {
  final String text;
  final String color; // Hex string or predefined key like 'red', 'green'

  BattleLogEntry(this.text, {this.color = 'white'});
}
