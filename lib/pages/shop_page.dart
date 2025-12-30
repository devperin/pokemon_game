import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:batalha_pokmon/providers/game_provider.dart';
import 'package:batalha_pokmon/models/pokemon_card.dart';
// content of pack_widget and theme not used? Check usage.
// Actually theme is likely used for colors if I referenced Theme.of(context).
// pack_widget is NOT used (I implemented custom card for ShopItem).

class ShopItem {
  final String id;
  final String name;
  final String description;
  final int cost;
  final Color color;
  final String? typeFilter;
  final CardRarity? minRarity;
  final int cardCount;

  const ShopItem({
    required this.id,
    required this.name,
    required this.description,
    required this.cost,
    required this.color,
    this.typeFilter,
    this.minRarity,
    this.cardCount = 5,
  });
}

class ShopPage extends StatelessWidget {
  const ShopPage({super.key});

  static const List<ShopItem> shopItems = [
    ShopItem(
      id: 'basic_pack',
      name: 'Pacote Básico',
      description: 'Cartas aleatórias. Perfeito para iniciantes.',
      cost: 100,
      color: Colors.blue,
      minRarity: null,
    ),
    ShopItem(
      id: 'fire_pack',
      name: 'Pacote de Fogo',
      description: 'Garante Pokémon do tipo Fogo.',
      cost: 200,
      color: Colors.orange,
      typeFilter: 'fire',
    ),
    ShopItem(
      id: 'water_pack',
      name: 'Pacote de Água',
      description: 'Garante Pokémon do tipo Água.',
      cost: 200,
      color: Colors.blueAccent,
      typeFilter: 'water',
    ),
    ShopItem(
      id: 'grass_pack',
      name: 'Pacote de Planta',
      description: 'Garante Pokémon do tipo Planta.',
      cost: 200,
      color: Colors.green,
      typeFilter: 'grass',
    ),
    ShopItem(
      id: 'electric_pack',
      name: 'Pacote Elétrico',
      description: 'Garante Pokémon do tipo Elétrico.',
      cost: 200,
      color: Colors.yellow,
      typeFilter: 'electric',
    ),
    ShopItem(
      id: 'elite_pack',
      name: 'Pacote de Elite',
      description: 'Chance maior de cartas Raras ou Lendárias.',
      cost: 500,
      color: Colors.purple,
      minRarity: CardRarity.rare, // Minimum Rare!
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final gameProvider = context.watch<GameProvider>();
    final wallet = gameProvider.wallet;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Loja de Cartas'),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              children: [
                const Icon(Icons.monetization_on,
                    color: Colors.amber, size: 20),
                const SizedBox(width: 4),
                Text(
                  '${wallet.coins}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
          )
        ],
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.75,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: shopItems.length,
        itemBuilder: (context, index) {
          final item = shopItems[index];
          return _buildShopItem(context, item, wallet.coins >= item.cost);
        },
      ),
    );
  }

  Widget _buildShopItem(BuildContext context, ShopItem item, bool canAfford) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _confirmPurchase(context, item, canAfford),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Pack Icon/Representation
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: item.color.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.inventory_2,
                      size: 48,
                      color: item.color,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                item.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                item.description,
                style: const TextStyle(fontSize: 10, color: Colors.grey),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: canAfford
                      ? Colors.amber.withValues(alpha: 0.2)
                      : Colors.red.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.monetization_on,
                        size: 14,
                        color: canAfford ? Colors.amber[800] : Colors.red),
                    const SizedBox(width: 4),
                    Text(
                      '${item.cost}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: canAfford ? Colors.amber[900] : Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmPurchase(
      BuildContext context, ShopItem item, bool canAfford) async {
    if (!canAfford) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Moedas insuficientes!')),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Comprar ${item.name}?'),
        content: Text('Isso custará ${item.cost} moedas.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Comprar'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      _performPurchase(context, item);
    }
  }

  Future<void> _performPurchase(BuildContext context, ShopItem item) async {
    final gameProvider = context.read<GameProvider>();

    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final cards = await gameProvider.buyPack(
        cost: item.cost,
        typeFilter: item.typeFilter,
        minRarity: item.minRarity,
        cardCount: item.cardCount,
      );

      if (context.mounted) {
        Navigator.pop(context); // Pop loading

        if (cards.isNotEmpty) {
          // Navigate to opening page with result
          context.push('/pack-opening', extra: cards);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Erro ao comprar pacote. Tente novamente.')),
          );
        }
      }
    } catch (e) {
      if (context.mounted) Navigator.pop(context); // Pop loading
      debugPrint('Shop Error: $e');
    }
  }
}
