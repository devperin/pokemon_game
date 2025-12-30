import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:batalha_pokmon/providers/game_provider.dart';

class CraftingPage extends StatelessWidget {
  const CraftingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final gameProvider = context.watch<GameProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Laboratório de Criação'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(children: [
              Icon(Icons.grain, color: Colors.purpleAccent),
              const SizedBox(width: 4),
              Text('${gameProvider.wallet.fragments}',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold))
            ]),
          )
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildCraftItem(
            context,
            gameProvider,
            title: 'Pacote Misterioso',
            description: 'Contém 5 cartas aleatórias.',
            cost: 100,
            icon: Icons.inventory_2,
            onCraft: () async {
              if (await gameProvider.spendResources(fragments: 100)) {
                await gameProvider.addPacks(1);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Pacote criado com sucesso!')));
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Fragmentos insuficientes!')));
              }
            },
          ),
          const SizedBox(height: 16),
          _buildCraftItem(
            context,
            gameProvider,
            title: 'Pequena Bolsa de Moedas',
            description: 'Contém 500 moedas.',
            cost: 50,
            icon: Icons.monetization_on,
            onCraft: () async {
              if (await gameProvider.spendResources(fragments: 50)) {
                await gameProvider.addResources(coins: 500);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Moedas criadas com sucesso!')));
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Fragmentos insuficientes!')));
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCraftItem(BuildContext context, GameProvider provider,
      {required String title,
      required String description,
      required int cost,
      required IconData icon,
      required VoidCallback onCraft}) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
              color: Colors.blueGrey[800],
              borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, size: 32, color: Colors.white),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(description),
        trailing: ElevatedButton(
          onPressed: onCraft,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.purpleAccent,
            foregroundColor: Colors.white,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('CRIAR'),
              Text('$cost Frags', style: const TextStyle(fontSize: 10)),
            ],
          ),
        ),
      ),
    );
  }
}
