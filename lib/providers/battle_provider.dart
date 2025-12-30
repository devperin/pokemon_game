import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/battle_models.dart';
import '../services/sound_manager.dart';

enum BattleTurn { user, bot }

class FloatingDamage {
  final String text;
  final String color;

  FloatingDamage(this.text, {this.color = 'white'});
}

class BattleEvent {
  final String type; // 'attack', 'damage', 'faint'
  final int? sourceIndex;
  final int? targetIndex;
  final bool isUserSource;
  final int value;

  BattleEvent(
      {required this.type,
      this.sourceIndex,
      this.targetIndex,
      this.isUserSource = true,
      this.value = 0});
}

class BattleProvider with ChangeNotifier {
  final _eventController = StreamController<BattleEvent>.broadcast();
  Stream<BattleEvent> get battleEvents => _eventController.stream;

  List<BattlePokemon> userTeam = [];
  List<BattlePokemon> botTeam = [];

  int? selectedUserIndex; // Index of selected attacker
  int? selectedBotIndex; // Index of selected target

  BattleTurn currentTurn = BattleTurn.user;
  List<BattleLogEntry> battleLog = [];
  bool isBattleOver = false;
  String? winner;

  // Events for UI
  FloatingDamage? lastFloatingDamage;
  bool showTurnIndicator = false;

  final SoundManager _soundManager = SoundManager();

  // Type Chart (simplified)
  static const Map<ElementalType, List<ElementalType>> strongAgainst = {
    ElementalType.fire: [
      ElementalType.grass,
      ElementalType.ice,
      ElementalType.bug,
      ElementalType.steel
    ],
    ElementalType.water: [
      ElementalType.fire,
      ElementalType.ground,
      ElementalType.rock
    ],
    ElementalType.grass: [
      ElementalType.water,
      ElementalType.ground,
      ElementalType.rock
    ],
    ElementalType.electric: [ElementalType.water, ElementalType.flying],
    ElementalType.ice: [
      ElementalType.grass,
      ElementalType.ground,
      ElementalType.flying,
      ElementalType.dragon
    ],
    ElementalType.fighting: [
      ElementalType.normal,
      ElementalType.ice,
      ElementalType.rock,
      ElementalType.dark,
      ElementalType.steel
    ],
    ElementalType.poison: [ElementalType.grass, ElementalType.fairy],
    ElementalType.ground: [
      ElementalType.fire,
      ElementalType.electric,
      ElementalType.poison,
      ElementalType.rock,
      ElementalType.steel
    ],
    ElementalType.flying: [
      ElementalType.grass,
      ElementalType.fighting,
      ElementalType.bug
    ],
    ElementalType.psychic: [ElementalType.fighting, ElementalType.poison],
    ElementalType.bug: [
      ElementalType.grass,
      ElementalType.psychic,
      ElementalType.dark
    ],
    ElementalType.rock: [
      ElementalType.fire,
      ElementalType.ice,
      ElementalType.flying,
      ElementalType.bug
    ],
    ElementalType.ghost: [ElementalType.psychic, ElementalType.ghost],
    ElementalType.dragon: [ElementalType.dragon],
    ElementalType.steel: [
      ElementalType.ice,
      ElementalType.rock,
      ElementalType.fairy
    ],
    ElementalType.dark: [ElementalType.psychic, ElementalType.ghost],
    ElementalType.fairy: [
      ElementalType.fighting,
      ElementalType.dragon,
      ElementalType.dark
    ],
  };

  void startBattle(
      List<BattlePokemon> userPokemons, List<BattlePokemon> botPokemons) {
    userTeam = userPokemons;
    botTeam = botPokemons;

    // Reset states
    for (var p in userTeam) _resetPokemon(p);
    for (var p in botTeam) _resetPokemon(p);

    selectedUserIndex = null;
    selectedBotIndex = null;

    currentTurn = BattleTurn.user;
    battleLog = [BattleLogEntry('Batalha iniciada!', color: 'yellow')];
    isBattleOver = false;
    winner = null;

    notifyListeners();
  }

  void selectUserPokemon(int index) {
    if (userTeam[index].currentHp > 0) {
      selectedUserIndex = index;
      notifyListeners();
    }
  }

  void selectBotPokemon(int index) {
    if (botTeam[index].currentHp > 0) {
      selectedBotIndex = index;
      notifyListeners();
    }
  }

  void _resetPokemon(BattlePokemon p) {
    p.currentHp = p.maxHp;
    p.currentEnergy = 0;
    p.isDefending = false;
    p.statusEffects = [];
    p.moveCooldowns = {};
  }

  Future<void> executeTurn(BattleMove move) async {
    if (isBattleOver || currentTurn != BattleTurn.user) return;
    if (selectedUserIndex == null || selectedBotIndex == null) return;

    final attacker = userTeam[selectedUserIndex!];
    final defender = botTeam[selectedBotIndex!];

    // User Turn
    await _processMove(attacker, defender, move, isUser: true);

    if (_checkFainted(defender)) {
      battleLog.add(
          BattleLogEntry('${defender.baseData.name} desmaiou!', color: 'red'));
      // Deselect if target fainted
      selectedBotIndex = null;
    }

    // Check Win Condition
    if (botTeam.every((p) => p.currentHp <= 0)) {
      isBattleOver = true;
      winner = 'Usuário';
      battleLog.add(BattleLogEntry('Você venceu a batalha!', color: 'gold'));
      _soundManager.playSfx('win.mp3');
      notifyListeners();
      return;
    }

    // End User Turn Phase for specific pokemon
    _endTurnPhase(attacker);

    // Switch turn to Bot
    currentTurn = BattleTurn.bot;
    showTurnIndicator = true;

    // Clear selections to indicate turn change visually
    // selectedUserIndex = null; // Optional: Keep selected for convenience? User might prefer.
    // Let's keep distinct phases.
    notifyListeners();

    // Process Status Effects for ALL Bot Pokemon at start of their turn
    bool anyBotFainted = false;
    for (var p in botTeam) {
      if (p.currentHp > 0) {
        if (_processStatusEffects(p)) {
          if (_checkFainted(p)) {
            battleLog.add(BattleLogEntry(
                '${p.baseData.name} desmaiou por status!',
                color: 'red'));
            anyBotFainted = true;
          }
        }
      }
    }

    if (anyBotFainted && botTeam.every((p) => p.currentHp <= 0)) {
      isBattleOver = true;
      winner = 'Usuário';
      battleLog.add(BattleLogEntry('Você venceu a batalha!', color: 'gold'));
      _soundManager.playSfx('win.mp3');
      notifyListeners();
      return;
    }
    notifyListeners();

    // Bot Turn Delay
    await Future.delayed(const Duration(seconds: 1));
    showTurnIndicator = false;
    notifyListeners();

    await _executeBotTurn();
  }

  Future<void> _executeBotTurn() async {
    if (isBattleOver) return;

    // Bot picks ONE random available pokemon to attack ONE random user pokemon
    final validBots = botTeam.where((p) => p.currentHp > 0).toList();
    if (validBots.isEmpty) return; // Should be over already

    final botAttacker = validBots[Random().nextInt(validBots.length)];

    final validTargets = userTeam.where((p) => p.currentHp > 0).toList();
    if (validTargets.isEmpty) return; // Should be over already

    final botTarget = validTargets[Random().nextInt(validTargets.length)];

    // AI Logic for Move
    final availableMoves = botAttacker.equippedMoves.where((m) {
      if (botAttacker.moveCooldowns.containsKey(m.name) &&
          botAttacker.moveCooldowns[m.name]! > 0) return false;
      return m.energyCost <= botAttacker.currentEnergy;
    }).toList();

    BattleMove selectedMove;
    if (availableMoves.isEmpty) {
      selectedMove = BattleMove.defend();
    } else {
      selectedMove = availableMoves[Random().nextInt(availableMoves.length)];
    }

    await _processMove(botAttacker, botTarget, selectedMove, isUser: false);

    if (_checkFainted(botTarget)) {
      battleLog.add(
          BattleLogEntry('${botTarget.baseData.name} desmaiou!', color: 'red'));
      // Deselect if user's selected attacker fainted
      if (userTeam.indexOf(botTarget) == selectedUserIndex) {
        selectedUserIndex = null;
      }
    }

    // Check Loss Condition
    if (userTeam.every((p) => p.currentHp <= 0)) {
      isBattleOver = true;
      winner = 'Bot';
      battleLog.add(BattleLogEntry('Você perdeu a batalha!', color: 'grey'));
      _soundManager.playSfx('lose.mp3');
      notifyListeners();
      return;
    }

    // End Bot Turn Phase
    _endTurnPhase(botAttacker);

    if (!isBattleOver) {
      currentTurn = BattleTurn.user;

      // User Start Turn Phase: Status Effects
      bool anyUserFainted = false;
      for (var p in userTeam) {
        if (p.currentHp > 0) {
          if (_processStatusEffects(p)) {
            if (_checkFainted(p)) {
              battleLog.add(BattleLogEntry(
                  '${p.baseData.name} desmaiou por status!',
                  color: 'red'));
              anyUserFainted = true;
              if (userTeam.indexOf(p) == selectedUserIndex)
                selectedUserIndex = null;
            }
          }
        }
      }

      if (anyUserFainted && userTeam.every((p) => p.currentHp <= 0)) {
        isBattleOver = true;
        winner = 'Bot';
        battleLog.add(BattleLogEntry('Você perdeu a batalha!', color: 'grey'));
        _soundManager.playSfx('lose.mp3');
        notifyListeners();
        return;
      }
    }
    notifyListeners();
  }

  Future<void> _processMove(
      BattlePokemon attacker, BattlePokemon defender, BattleMove move,
      {required bool isUser}) async {
    // Calculate Damage based on Attack vs Defense
    double effectiveness =
        _getTypeEffectiveness(move.type, defender.elementalType);

    double rawDamage = (move.power.toDouble() *
        (attacker.baseData.attack / defender.baseData.defense));
    double variance = (Random().nextInt(16) + 85) / 100.0;

    int damage = (rawDamage * effectiveness * variance).round();
    if (damage < 1) damage = 1;
    if (move.power == 0) damage = 0; // Moves like 'Defender' dealt 0 dmg

    // Emit Attack Event with Damage Value
    final sourceIndex =
        isUser ? userTeam.indexOf(attacker) : botTeam.indexOf(attacker);
    final targetIndex =
        isUser ? botTeam.indexOf(defender) : userTeam.indexOf(defender);

    _eventController.add(BattleEvent(
      type: 'attack',
      sourceIndex: sourceIndex,
      targetIndex: targetIndex,
      isUserSource: isUser,
      value: damage,
    ));

    battleLog.add(BattleLogEntry('${attacker.baseData.name} usou ${move.name}!',
        color: isUser ? 'cyan' : 'orange'));

    // Wait for animation contact
    await Future.delayed(const Duration(milliseconds: 300));

    // Apply Damage
    defender.currentHp -= damage;
    if (defender.currentHp < 0) defender.currentHp = 0;

    // Log effectiveness
    if (move.power > 0) {
      if (effectiveness > 1.0) {
        battleLog.add(BattleLogEntry('Foi super efetivo!', color: 'red'));
      } else if (effectiveness < 1.0 && effectiveness > 0) {
        battleLog
            .add(BattleLogEntry('Não foi muito efetivo...', color: 'grey'));
      }
    }

    _soundManager.playSfx('attack.mp3');

    // Energy handling
    attacker.currentEnergy -= move.energyCost;
    if (attacker.currentEnergy < 0) attacker.currentEnergy = 0;
    if (attacker.currentEnergy > 100) attacker.currentEnergy = 100;

    // Cooldown
    if (move.cooldown > 0) {
      attacker.moveCooldowns[move.name] = move.cooldown;
    }

    // Status Effect
    if (move.statusEffect != StatusType.none) {
      if (Random().nextInt(100) < move.statusChance) {
        defender.statusEffects.add(StatusEffect(
          type: move.statusEffect,
          duration: 3,
          damagePerTurn: (attacker.baseData.attack * 0.1).round(),
        ));
        battleLog.add(BattleLogEntry(
            '${defender.baseData.name} sofreu ${move.statusEffect.name}!',
            color: 'purple'));
      }
    }
  }

  double _getTypeEffectiveness(
      ElementalType attackType, ElementalType defenseType) {
    if (strongAgainst[attackType]?.contains(defenseType) ?? false) {
      return 1.5;
    }
    if (strongAgainst[defenseType]?.contains(attackType) ?? false) {
      return 0.5;
    }
    return 1.0;
  }

  void _endTurnPhase(BattlePokemon pokemon) {
    // Reduce cooldowns
    pokemon.moveCooldowns.updateAll((key, value) => value > 0 ? value - 1 : 0);
    pokemon.moveCooldowns.removeWhere((key, value) => value == 0);
  }

  bool _processStatusEffects(BattlePokemon pokemon) {
    if (pokemon.statusEffects.isEmpty) return false;

    bool tookDamage = false;
    pokemon.statusEffects.removeWhere((effect) {
      if (effect.duration > 0) {
        pokemon.currentHp -= effect.damagePerTurn;
        if (pokemon.currentHp < 0) pokemon.currentHp = 0;
        effect.duration--;
        tookDamage = true;

        // Using Event for Status Damage too
        final isUser = userTeam.contains(pokemon);
        final index =
            isUser ? userTeam.indexOf(pokemon) : botTeam.indexOf(pokemon);

        _eventController.add(BattleEvent(
            type:
                'damage', // Using 'damage' type for pure visual damage without attack anm
            sourceIndex: index,
            isUserSource: isUser,
            value: effect.damagePerTurn));

        return effect.duration <= 0;
      }
      return true;
    });
    return tookDamage;
  }

  bool _checkFainted(BattlePokemon pokemon) {
    if (pokemon.currentHp <= 0) {
      // battleLog.add(BattleLogEntry('${pokemon.baseData.name} desmaiou!', color: 'red')); // Handled outside now? OR keep it.
      // Keeping it here might duplicate if I also log it in executeTurn.
      // executeTurn already logs "desmaiou". Let's remove logging here to avoid duplicates or keep it consistent.
      // The current executeTurn logs: battleLog.add(BattleLogEntry('${defender.baseData.name} desmaiou!', color: 'red'));
      // So I should just return bool here.
      return true;
    }
    return false;
  }
}
