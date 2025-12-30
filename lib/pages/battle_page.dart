import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/battle_provider.dart';
import '../models/battle_models.dart';
import '../widgets/battle_widgets.dart';
import 'package:flame/game.dart'; // Import Flame
import '../game/effects_game.dart'; // Import EffectsGame
import '../widgets/type_chart_dialog.dart'; // New Import

class BattlePage extends StatefulWidget {
  const BattlePage({super.key});

  @override
  State<BattlePage> createState() => _BattlePageState();
}

class _BattlePageState extends State<BattlePage> {
  // Animation States
  int? _attackingUserIndex;
  int? _attackingBotIndex;

  // Effects Game
  late final EffectsGame _effectsGame;
  final GlobalKey _stackKey = GlobalKey();

  // Card Position Keys
  final List<GlobalKey> _userCardKeys = [];
  final List<GlobalKey> _botCardKeys = [];

  // Damage Text State
  // Keys: 'user_0', 'bot_1'
  final Map<String, String> _damageTexts = {};

  @override
  void initState() {
    super.initState();
    _effectsGame = EffectsGame();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<BattleProvider>();
      provider.battleEvents.listen(_handleBattleEvent);

      // Initialize keys based on team size
      // We assume team size is fixed at 3 for this simplified version or listener updates it
      // For safety, we'll populate them in build or ensure they exist.
      // But typically teams are set once.
    });
  }

  // Helper to get card center relative to the GameWidget (Stack)
  Vector2? _getCardCenter(int index, bool isUser) {
    final keys = isUser ? _userCardKeys : _botCardKeys;
    if (index >= keys.length) return null;

    final key = keys[index];
    final RenderBox? cardBox =
        key.currentContext?.findRenderObject() as RenderBox?;
    final RenderBox? stackBox =
        _stackKey.currentContext?.findRenderObject() as RenderBox?;

    if (cardBox != null && stackBox != null) {
      final cardPos = cardBox.localToGlobal(Offset.zero);
      final stackPos = stackBox.localToGlobal(Offset.zero);
      final relPos = cardPos - stackPos;

      return Vector2(
        relPos.dx + cardBox.size.width / 2,
        relPos.dy + cardBox.size.height / 2,
      );
    }
    return null;
  }

  void _handleBattleEvent(BattleEvent event) async {
    if (event.type == 'attack') {
      // Attack Animation
      if (event.isUserSource) {
        setState(() => _attackingUserIndex = event.sourceIndex);

        // Trigger Flame Attack Animation
        if (event.sourceIndex != null && event.targetIndex != null) {
          final start = _getCardCenter(event.sourceIndex!, true);
          final end = _getCardCenter(event.targetIndex!, false);
          if (start != null && end != null) {
            _effectsGame.playAttackAnimation(start, end, Colors.blueAccent);
          }
        }

        await Future.delayed(const Duration(milliseconds: 250));

        // Show damage on Target (Bot)
        if (event.targetIndex != null) {
          _showDamageText('bot_${event.targetIndex}', event.value);
          final targetPos = _getCardCenter(event.targetIndex!, false);
          if (targetPos != null) {
            _effectsGame.playDamageEffect(targetPos);
          }
        }

        await Future.delayed(const Duration(milliseconds: 250));
        if (mounted) setState(() => _attackingUserIndex = null);
      } else {
        setState(() => _attackingBotIndex = event.sourceIndex);

        // Trigger Flame Attack Animation
        if (event.sourceIndex != null && event.targetIndex != null) {
          final start = _getCardCenter(event.sourceIndex!, false);
          final end = _getCardCenter(event.targetIndex!, true);
          if (start != null && end != null) {
            _effectsGame.playAttackAnimation(start, end, Colors.redAccent);
          }
        }

        await Future.delayed(const Duration(milliseconds: 250));

        // Show damage on Target (User)
        if (event.targetIndex != null) {
          _showDamageText('user_${event.targetIndex}', event.value);
          final targetPos = _getCardCenter(event.targetIndex!, true);
          if (targetPos != null) {
            _effectsGame.playDamageEffect(targetPos);
          }
        }

        await Future.delayed(const Duration(milliseconds: 250));
        if (mounted) setState(() => _attackingBotIndex = null);
      }
    } else if (event.type == 'damage') {
      // Pure damage event (e.g. status)
      final prefix = event.isUserSource
          ? 'user'
          : 'bot'; // isUserSource here means the victim?
      // Wait, in processStatusEffects: isUserSource = userTeam.contains(pokemon). So yes, it is the one taking damage.
      _showDamageText('${prefix}_${event.sourceIndex}', event.value);
    }
  }

  void _showDamageText(String key, int damage) {
    if (!mounted) return;
    setState(() {
      _damageTexts[key] = "-$damage";
    });

    // Remove after delay
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) {
        setState(() {
          _damageTexts.remove(key);
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        title: const Text('Batalha Pokémon 3v3'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => showDialog(
              context: context,
              builder: (context) => const BattleTypeChartDialog(),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.exit_to_app),
            onPressed: () => _showExitDialog(context),
          ),
        ],
      ),
      body: Consumer<BattleProvider>(
        builder: (context, provider, child) {
          if (provider.isBattleOver) {
            return _buildGameOver(context, provider);
          }

          return Stack(
            key: _stackKey,
            children: [
              // Background Gradient
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black,
                        Colors.blueGrey[900]!,
                        Colors.black,
                      ],
                    ),
                  ),
                ),
              ),

              Column(
                children: [
                  // Battle Arena (Upper Part) - Flex 7
                  Expanded(
                    flex: 7,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      child: Column(
                        children: [
                          // Bot Team
                          Expanded(
                            flex: 4,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: List.generate(provider.botTeam.length,
                                  (index) {
                                // Ensure keys exist
                                while (_botCardKeys.length <= index)
                                  _botCardKeys.add(GlobalKey());
                                return Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8.0),
                                    child: _buildPokemonSlot(
                                      keySlot: _botCardKeys[index],
                                      pokemon: provider.botTeam[index],
                                      index: index,
                                      isUser: false,
                                      isSelected:
                                          provider.selectedBotIndex == index,
                                      isAttacking: _attackingBotIndex == index,
                                      onTap: () =>
                                          provider.selectBotPokemon(index),
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ),

                          Spacer(), // FORCE SPACE

                          // Turn Indicator (Centered)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12.0),
                            child: _buildTurnIndicator(provider),
                          ),

                          Spacer(), // FORCE SPACE

                          // User Team
                          Expanded(
                            flex: 4,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment
                                  .center, // Center in bottom zone
                              children: List.generate(provider.userTeam.length,
                                  (index) {
                                // Ensure keys exist
                                while (_userCardKeys.length <= index)
                                  _userCardKeys.add(GlobalKey());
                                return Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8.0),
                                    child: _buildPokemonSlot(
                                      keySlot: _userCardKeys[index],
                                      pokemon: provider.userTeam[index],
                                      index: index,
                                      isUser: true,
                                      isSelected:
                                          provider.selectedUserIndex == index,
                                      isAttacking: _attackingUserIndex == index,
                                      onTap: () =>
                                          provider.selectUserPokemon(index),
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Controls & Log (Lower Part) - Flex 4
                  Expanded(
                    flex: 4,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Color(0xFF1E1E1E),
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(20)),
                      ),
                      child: Column(
                        children: [
                          // Battle Log
                          _buildBattleLog(provider.battleLog),
                          const Divider(color: Colors.white24, height: 1),
                          // Actions Grid
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: _buildActionGrid(context, provider),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              // Flame visual effects overlay
              Positioned.fill(
                child: IgnorePointer(
                  child: GameWidget(game: _effectsGame),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTurnIndicator(BattleProvider provider) {
    bool isMyTurn = provider.currentTurn == BattleTurn.user;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16),
      width: double.infinity,
      height: 50,
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
          decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isMyTurn
                    ? [Colors.blue[900]!.withOpacity(0.8), Colors.blue[600]!]
                    : [Colors.red[900]!.withOpacity(0.8), Colors.red[600]!],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: isMyTurn
                      ? Colors.blueAccent.withOpacity(0.6)
                      : Colors.redAccent.withOpacity(0.6),
                  blurRadius: 15,
                  spreadRadius: 2,
                )
              ],
              border:
                  Border.all(color: Colors.white.withOpacity(0.3), width: 1)),
          child: Text(
            isMyTurn
                ? (provider.selectedUserIndex == null
                    ? "Sua Vez! Escolha um Pokémon"
                    : "Escolha um Ataque!")
                : "TURNO DO OPONENTE",
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 16,
                letterSpacing: 1.2),
          ),
        ),
      ),
    )
        .animate(target: isMyTurn ? 1 : 0)
        .shimmer(duration: 2000.ms, color: Colors.white24);
  }

  Widget _buildBattleLog(List<BattleLogEntry> logs) {
    return Container(
      height: 80, // Increased height
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black38,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: ListView.builder(
        reverse:
            true, // Show newest at bottom? No, reverse: true means bottom-up.
        // We want new entries to appear at the bottom.
        // Usually, chat logs use reverse: true and insert at 0.
        // But here we append to list. So standard list.
        // But we want to auto-scroll.
        padding: EdgeInsets.zero,
        itemCount: logs.length,
        itemBuilder: (ctx, index) {
          // Show last 4 logs
          int actualIndex = logs.length - 1 - index;
          if (actualIndex < 0) return const SizedBox.shrink();
          if (index > 3) return const SizedBox.shrink();

          final log = logs[actualIndex];
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(children: [
              Icon(Icons.chevron_right, size: 12, color: _getColor(log.color)),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  log.text,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    color: _getColor(log.color),
                    fontSize: 12,
                    shadows: const [Shadow(color: Colors.black, blurRadius: 2)],
                  ),
                ),
              ),
            ]).animate().fadeIn(duration: 300.ms).slideX(begin: -0.1),
          );
        },
      ),
    );
  }

  Widget _buildActionGrid(BuildContext context, BattleProvider provider) {
    if (provider.selectedUserIndex == null) {
      return Center(
          child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.touch_app, color: Colors.blueAccent, size: 40)
              .animate(onPlay: (c) => c.repeat())
              .moveY(
                  begin: 0, end: -10, duration: 800.ms, curve: Curves.easeInOut)
              .then()
              .moveY(begin: -10, end: 0, duration: 800.ms),
          const SizedBox(height: 10),
          const Text("Selecione um Pokémon seu para atacar.",
              style: TextStyle(color: Colors.grey, fontSize: 16)),
        ],
      ));
    }

    final userPoke = provider.userTeam[provider.selectedUserIndex!];

    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 2.5,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: userPoke.equippedMoves.length,
      itemBuilder: (ctx, index) {
        final move = userPoke.equippedMoves[index];
        final isMyTurn = provider.currentTurn == BattleTurn.user;
        final hasEnergy = userPoke.currentEnergy >= move.energyCost;
        final cooldown = userPoke.moveCooldowns[move.name] ?? 0;
        final onCooldown = cooldown > 0;
        final hasTarget = provider.selectedBotIndex != null;

        final canUse = isMyTurn && hasEnergy && !onCooldown && hasTarget;

        return AnimatedContainer(
          duration: 200.ms,
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: canUse
                  ? [
                      BoxShadow(
                          color: _getMoveColor(move.type).withOpacity(0.4),
                          blurRadius: 10,
                          offset: Offset(0, 4))
                    ]
                  : []),
          child: ElevatedButton(
            onPressed: canUse ? () => provider.executeTurn(move) : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: _getMoveColor(move.type),
              disabledBackgroundColor: Colors.grey[850],
              foregroundColor: Colors.white,
              disabledForegroundColor: Colors.grey[600],
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              padding: const EdgeInsets.all(8),
              elevation: canUse ? 6 : 0,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(move.name,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                            color: canUse ? Colors.white : Colors.grey[500])),
                    const SizedBox(height: 4),
                    Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                            color: Colors.black26,
                            borderRadius: BorderRadius.circular(4)),
                        child: hasEnergy
                            ? Text(
                                move.energyCost > 0
                                    ? '-${move.energyCost} EN'
                                    : '+${move.energyCost.abs()} EN',
                                style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: move.energyCost <= 0
                                        ? Colors.greenAccent
                                        : (canUse
                                            ? Colors.cyanAccent
                                            : Colors.grey)))
                            : Text("NO ENERGY",
                                style: TextStyle(
                                    color: Colors.redAccent,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold)))
                  ],
                ),
                if (onCooldown)
                  Container(
                    decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(16)),
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.timer, color: Colors.white70, size: 20),
                        Text(
                          "$cooldown",
                          style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ).animate(target: canUse ? 1 : 0).scale(
            begin: Offset(0.95, 0.95), end: Offset(1, 1), duration: 200.ms);
      },
    );
  }

  Color _getColor(String colorName) {
    switch (colorName) {
      case 'red':
        return Colors.redAccent;
      case 'green':
        return Colors.greenAccent;
      case 'yellow':
        return Colors.yellowAccent;
      case 'cyan':
        return Colors.cyanAccent;
      case 'orange':
        return Colors.orangeAccent;
      case 'purple':
        return Colors.purpleAccent;
      case 'gold':
        return Colors.amber;
      case 'grey':
        return Colors.grey;
      default:
        return Colors.white;
    }
  }

  Color _getMoveColor(ElementalType type) {
    switch (type) {
      case ElementalType.fire:
        return Colors.red[700]!;
      case ElementalType.water:
        return Colors.blue[700]!;
      case ElementalType.grass:
        return Colors.green[700]!;
      case ElementalType.electric:
        return Colors.amber[700]!;
      case ElementalType.psychic:
        return Colors.pink[700]!;
      case ElementalType.fighting:
        return Colors.orange[800]!;
      case ElementalType.normal:
        return Colors.grey[700]!;
      default:
        return Colors.indigo[600]!;
    }
  }

  void _showExitDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text('Sair da Batalha?',
            style: TextStyle(color: Colors.white)),
        content: const Text('Seu progresso será perdido.',
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar')),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.go('/');
            },
            child: const Text('Sair', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _buildGameOver(BuildContext context, BattleProvider provider) {
    final isWin = provider.winner == 'Usuário';
    return Center(
      child: Container(
        padding: const EdgeInsets.all(32),
        margin: const EdgeInsets.all(24),
        decoration: BoxDecoration(
            color: Colors.grey[900],
            borderRadius: BorderRadius.circular(20),
            border:
                Border.all(color: isWin ? Colors.amber : Colors.red, width: 2),
            boxShadow: [
              BoxShadow(
                  color: (isWin ? Colors.amber : Colors.red).withOpacity(0.5),
                  blurRadius: 20)
            ]),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isWin ? Icons.emoji_events : Icons.sentiment_very_dissatisfied,
              size: 80,
              color: isWin ? Colors.amber : Colors.red,
            ).animate().scale(duration: 500.ms, curve: Curves.elasticOut),
            const SizedBox(height: 20),
            Text(
              isWin ? 'VITÓRIA' : 'DERROTA',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: isWin ? Colors.amber : Colors.red,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              isWin
                  ? 'Você provou ser um mestre Pokémon!'
                  : 'Não desista! Tente novamente.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: () => context.go('/'),
              icon: const Icon(Icons.home),
              label: const Text('Voltar ao Início'),
              style: ElevatedButton.styleFrom(
                backgroundColor: isWin ? Colors.amber[700] : Colors.red[700],
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPokemonSlot({
    GlobalKey? keySlot,
    required BattlePokemon pokemon,
    required int index,
    required bool isUser,
    required bool isSelected,
    required bool isAttacking,
    required VoidCallback onTap,
  }) {
    final key = isUser ? 'user_$index' : 'bot_$index';
    final damageText = _damageTexts[key];

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.hardEdge, // Prevent overlap
        alignment: Alignment.center,
        children: [
          // Pokemon Card
          Opacity(
            opacity: pokemon.currentHp > 0 ? 1.0 : 0.4,
            child: AnimatedContainer(
              key: keySlot,
              duration: 300.ms,
              decoration: isSelected
                  ? BoxDecoration(
                      border: Border.all(
                          color: isUser ? Colors.blueAccent : Colors.redAccent,
                          width: 3),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                            color: (isUser ? Colors.blue : Colors.red)
                                .withOpacity(0.6),
                            blurRadius: 20,
                            spreadRadius: 2)
                      ],
                    )
                  : BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                          BoxShadow(
                              color: Colors.black54,
                              blurRadius: 10,
                              offset: Offset(0, 4))
                        ]),
              child: PokemonBattleDisplay(
                pokemon: pokemon,
                isUser: isUser,
              ),
            ),
          )
              .animate(target: isAttacking ? 1 : 0)
              .moveY(
                  begin: 0,
                  end: isUser ? -50 : 50,
                  duration: 200.ms,
                  curve: Curves.easeOut)
              .then()
              .moveY(begin: isUser ? -50 : 50, end: 0, duration: 200.ms)
              .animate(target: isSelected ? 1 : 0) // Pulse effect when selected
              .scale(
                  begin: Offset(1, 1),
                  end: Offset(1.05, 1.05),
                  duration: 1000.ms,
                  curve: Curves.easeInOut)
              .then(delay: 100.ms)
              .scale(
                  begin: Offset(1.05, 1.05),
                  end: Offset(1, 1),
                  duration: 1000.ms,
                  curve:
                      Curves.easeInOut), // Manual loop effect via state toggle?
          // Actually, for continuous pulse, we need onPlay.
          // But managing controller for each slot is complex in a ListView builder scenario without stateful widgets.
          // Simple scale transition on selection state change is enough for feedback.

          // Floating Damage Text
          if (damageText != null)
            Positioned(
              top: isUser ? 0 : null,
              bottom: isUser ? null : 0,
              child: Text(
                damageText,
                style: const TextStyle(
                    color: Colors.red,
                    fontSize: 28, // Larger
                    fontWeight: FontWeight.w900,
                    shadows: [
                      Shadow(
                          color: Colors.black,
                          blurRadius: 8,
                          offset: Offset(2, 2))
                    ]),
              )
                  .animate()
                  .moveY(begin: 0, end: -40, duration: 800.ms)
                  .fadeOut(delay: 400.ms)
                  .scale(
                      begin: Offset(0.5, 0.5),
                      end: Offset(1.2, 1.2),
                      duration: 200.ms),
            ),
        ],
      ),
    );
  }
}
