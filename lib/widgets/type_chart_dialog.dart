import 'package:flutter/material.dart';
import '../models/battle_models.dart';
import '../providers/battle_provider.dart';
import '../services/translation_service.dart';

class BattleTypeChartDialog extends StatelessWidget {
  const BattleTypeChartDialog({super.key});

  @override
  Widget build(BuildContext context) {
    // Get all types that have strengths defined
    final types = BattleProvider.strongAgainst.keys.toList();

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      backgroundColor: Colors.grey[900],
      child: Container(
        padding: const EdgeInsets.all(16),
        constraints: const BoxConstraints(maxHeight: 600),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Tabela de Tipos',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const Divider(color: Colors.white24),
            Expanded(
              child: ListView.builder(
                itemCount: types.length,
                itemBuilder: (context, index) {
                  final attacker = types[index];
                  final defenders =
                      BattleProvider.strongAgainst[attacker] ?? [];

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Attacker Header
                        Row(
                          children: [
                            _TypeChip(type: attacker),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward,
                                color: Colors.white54, size: 16),
                            const SizedBox(width: 8),
                            const Text("Forte contra:",
                                style: TextStyle(color: Colors.white70)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        // Defenders List
                        Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          children: defenders
                              .map((defender) =>
                                  _TypeChip(type: defender, isSmall: true))
                              .toList(),
                        ),
                        const Divider(color: Colors.white10),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  final ElementalType type;
  final bool isSmall;

  const _TypeChip({required this.type, this.isSmall = false});

  @override
  Widget build(BuildContext context) {
    final name = TranslationService.translateType(type.name);
    final color = _getTypeColor(type);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isSmall ? 8 : 12,
        vertical: isSmall ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color, width: 1),
      ),
      child: Text(
        name.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: isSmall ? 10 : 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Color _getTypeColor(ElementalType type) {
    // Simplified map since we don't have access to BattleWidgets private method.
    // Could duplicate or move to a shared utility. Duplicating for simplicity in this standalone widget.
    switch (type) {
      case ElementalType.fire:
        return Colors.red;
      case ElementalType.water:
        return Colors.blue;
      case ElementalType.grass:
        return Colors.green;
      case ElementalType.electric:
        return Colors.amber;
      case ElementalType.psychic:
        return Colors.purple;
      case ElementalType.ice:
        return Colors.cyanAccent;
      case ElementalType.dragon:
        return Colors.indigo;
      case ElementalType.dark:
        return Colors.grey[850]!;
      case ElementalType.fairy:
        return Colors.pinkAccent;
      case ElementalType.fighting:
        return Colors.orange[900]!;
      case ElementalType.bug:
        return Colors.lightGreen;
      case ElementalType.flying:
        return Colors.lightBlueAccent;
      case ElementalType.poison:
        return Colors.purpleAccent;
      case ElementalType.ground:
        return Colors.brown;
      case ElementalType.rock:
        return Colors.grey;
      case ElementalType.ghost:
        return Colors.indigoAccent;
      case ElementalType.steel:
        return Colors.blueGrey;
      case ElementalType.normal:
        return Colors.grey;
    }
  }
}
