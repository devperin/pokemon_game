import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:batalha_pokmon/providers/game_provider.dart';
import 'package:batalha_pokmon/models/pokemon_card.dart';

import 'package:batalha_pokmon/widgets/pokemon_card_widget.dart';

class RecyclingPage extends StatefulWidget {
  const RecyclingPage({super.key});

  @override
  State<RecyclingPage> createState() => _RecyclingPageState();
}

class _RecyclingPageState extends State<RecyclingPage> {
  bool _isSelectionMode = false;
  final Set<PokemonCard> _selectedCards = {};

  @override
  Widget build(BuildContext context) {
    final gameProvider = context.watch<GameProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(_isSelectionMode
            ? '${_selectedCards.length} Selecionado(s)'
            : 'Laboratório de Reciclagem'),
        leading: _isSelectionMode
            ? IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  setState(() {
                    _isSelectionMode = false;
                    _selectedCards.clear();
                  });
                },
              )
            : null,
        actions: [
          if (!_isSelectionMode)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: _ResourceChip(
                  icon: Icons.grain, // Fragments icon
                  value: gameProvider.wallet.fragments,
                  color: Colors.purpleAccent,
                ),
              ),
            ),
          if (_isSelectionMode && _selectedCards.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: TextButton.icon(
                onPressed: () => _showBatchRecycleDialog(context),
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                label: const Text('Reciclar',
                    style: TextStyle(color: Colors.redAccent)),
              ),
            ),
        ],
      ),
      body: FutureBuilder<List<PokemonCard>>(
        future: gameProvider.getCollectionCards(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Sua coleção está vazia.'));
          }

          final cards = snapshot.data!;

          return Column(
            children: [
              if (!_isSelectionMode)
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'Segure para selecionar vários',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey,
                        ),
                  ),
                ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(8),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 0.7,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: cards.length,
                  itemBuilder: (context, index) {
                    final card = cards[index];
                    final isSelected = _selectedCards.contains(card);

                    return GestureDetector(
                      onLongPress: () {
                        if (!_isSelectionMode && !card.isLocked) {
                          setState(() {
                            _isSelectionMode = true;
                            _selectedCards.add(card);
                          });
                        }
                      },
                      child: Stack(
                        children: [
                          PokemonCardWidget(
                            card: card,
                            showStats: false,
                            onTap: card.isLocked
                                ? () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content: Text(
                                              'Esta carta está bloqueada!')),
                                    );
                                  }
                                : () {
                                    if (_isSelectionMode) {
                                      setState(() {
                                        if (isSelected) {
                                          _selectedCards.remove(card);
                                          if (_selectedCards.isEmpty)
                                            _isSelectionMode = false;
                                        } else {
                                          _selectedCards.add(card);
                                        }
                                      });
                                    } else {
                                      _showRecycleDialog(context, card);
                                    }
                                  },
                          ),
                          if (isSelected)
                            Positioned.fill(
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.purpleAccent
                                      .withValues(alpha: 0.4),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                      color: Colors.purpleAccent, width: 3),
                                ),
                                child: const Center(
                                  child: Icon(Icons.check_circle,
                                      color: Colors.white, size: 40),
                                ),
                              ),
                            ),
                          if (card.isLocked)
                            const Positioned(
                              top: 4,
                              left: 4,
                              child: Icon(Icons.lock,
                                  color: Colors.white70, size: 16),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _showBatchRecycleDialog(BuildContext context) async {
    final count = _selectedCards.length;
    int totalValue = 0;

    // Calculate total
    for (var card in _selectedCards) {
      int value = 0;
      switch (card.rarity) {
        case CardRarity.common:
          value = 10;
          break;
        case CardRarity.uncommon:
          value = 25;
          break;
        case CardRarity.rare:
          value = 100;
          break;
        case CardRarity.legendary:
          value = 500;
          break;
      }
      if (card.isShiny) value *= 2;
      totalValue += value;
    }

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Reciclar $count Cartas?'),
        content: Text('Você ganhará $totalValue Fragmentos.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              _recycleBatch(context, _selectedCards.toList(), totalValue);
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }

  Future<void> _recycleBatch(
      BuildContext context, List<PokemonCard> cards, int totalValue) async {
    try {
      final gameProvider = context.read<GameProvider>();
      await gameProvider.recycleCards(cards);

      if (mounted) {
        setState(() {
          _isSelectionMode = false;
          _selectedCards.clear();
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Reciclado! +$totalValue Fragmentos')),
        );
      }
    } catch (e) {
      debugPrint('Error batch recycling: $e');
    }
  }

  // ... (keep _showRecycleDialog and _recycleCard for single selection mode)

  Future<void> _showRecycleDialog(
      BuildContext context, PokemonCard card) async {
    // Calculate value
    int value = 0;
    switch (card.rarity) {
      case CardRarity.common:
        value = 10;
        break;
      case CardRarity.uncommon:
        value = 25;
        break;
      case CardRarity.rare:
        value = 100;
        break;
      case CardRarity.legendary:
        value = 500;
        break;
    }
    if (card.isShiny) value *= 2;

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reciclar Carta'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Deseja reciclar esta carta?'),
            const SizedBox(height: 16),
            SizedBox(
              height: 250,
              width: 180,
              child: PokemonCardWidget(
                card: card,
                showStats: true, // Show all attributes as requested
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Valor: '),
                Icon(Icons.grain, size: 16, color: Colors.purpleAccent),
                Text(' $value',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.purpleAccent)),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              _recycleCard(context, card, value);
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Reciclar'),
          ),
        ],
      ),
    );
  }

  Future<void> _recycleCard(
      BuildContext context, PokemonCard card, int value) async {
    try {
      final gameProvider = context.read<GameProvider>();
      await gameProvider.recycleCards([card]); // Reuse existing batch method

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text('Reciclagem concluída! Você ganhou $value Fragmentos.')),
        );
      }
    } catch (e) {
      debugPrint('Error recycling card: $e');
    }
  }
}

class _ResourceChip extends StatelessWidget {
  final IconData icon;
  final int value;
  final Color color;

  const _ResourceChip(
      {required this.icon, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Text('$value',
              style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
