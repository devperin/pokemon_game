import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:batalha_pokmon/providers/game_provider.dart';
import 'package:batalha_pokmon/models/pokemon_card.dart';
// import 'package:batalha_pokmon/services/pokeapi_service.dart'; // Removed unused import
import 'package:batalha_pokmon/services/translation_service.dart'; // Import TranslationService
import 'package:batalha_pokmon/widgets/pokemon_card_widget.dart';
import 'package:batalha_pokmon/theme.dart';

class CollectionPage extends StatefulWidget {
  const CollectionPage({super.key});

  @override
  State<CollectionPage> createState() => _CollectionPageState();
}

class _CollectionPageState extends State<CollectionPage> {
  CardRarity? _selectedRarity;
  String? _selectedType; // New Type Filter
  bool _isLoading = true;
  List<PokemonCard> _collectionCards = [];

  // List of types for the filter (fetched from TranslationService keys)
  final List<String> _types = TranslationService.typeTranslations.keys.toList()
    ..sort();

  @override
  void initState() {
    super.initState();
    _loadCollection();
  }

  Future<void> _loadCollection() async {
    setState(() => _isLoading = true);

    final gameProvider = context.read<GameProvider>();
    final collection = gameProvider.collection;

    if (collection == null || collection.cards.isEmpty) {
      setState(() {
        _collectionCards = [];
        _isLoading = false;
      });
      return;
    }

    // Now simply use the card objects from the provider!
    // This supports our new persistence architecture.
    setState(() {
      _collectionCards = List.from(collection.cards);
      _isLoading = false;
    });
  }

  List<PokemonCard> get _filteredCards {
    return _collectionCards.where((c) {
      final rarityMatch =
          _selectedRarity == null || c.rarity == _selectedRarity;
      final typeMatch = _selectedType == null ||
          c.types.contains(TranslationService.translateType(_selectedType!));
      return rarityMatch && typeMatch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.5),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => context.pop(),
          ),
        ),
        title: Text('Minha Coleção',
            style: context.textStyles.titleLarge?.bold.copyWith(
              color: Colors.white,
              shadows: [const Shadow(color: Colors.black, blurRadius: 4)],
            )),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // Background Gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
                  Theme.of(context).colorScheme.surface,
                ],
                stops: const [0.0, 0.3],
              ),
            ),
          ),

          Consumer<GameProvider>(
            builder: (context, gameProvider, child) {
              final collection = gameProvider.collection;

              return SafeArea(
                child: Column(
                  children: [
                    // Stats Header
                    Container(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .surface
                            .withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _InfoChip(
                            icon: Icons.collections,
                            label: 'Total',
                            value: collection?.totalCards.toString() ?? '0',
                          ),
                          _InfoChip(
                            icon: Icons.auto_awesome,
                            label: 'Únicas',
                            value: collection?.uniqueCards.toString() ?? '0',
                          ),
                        ],
                      ),
                    ),

                    // Filters Section
                    Container(
                      color: Theme.of(context).colorScheme.surface,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Rarity Filters
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            child: Row(
                              children: [
                                _FilterChip(
                                  label: 'Todas',
                                  isSelected: _selectedRarity == null,
                                  onTap: () =>
                                      setState(() => _selectedRarity = null),
                                ),
                                _FilterChip(
                                  label: 'Comum',
                                  color: RarityColors.common,
                                  isSelected:
                                      _selectedRarity == CardRarity.common,
                                  onTap: () => setState(() =>
                                      _selectedRarity = CardRarity.common),
                                ),
                                _FilterChip(
                                  label: 'Incomum',
                                  color: RarityColors.uncommon,
                                  isSelected:
                                      _selectedRarity == CardRarity.uncommon,
                                  onTap: () => setState(() =>
                                      _selectedRarity = CardRarity.uncommon),
                                ),
                                _FilterChip(
                                  label: 'Raro',
                                  color: RarityColors.rare,
                                  isSelected:
                                      _selectedRarity == CardRarity.rare,
                                  onTap: () => setState(
                                      () => _selectedRarity = CardRarity.rare),
                                ),
                                _FilterChip(
                                  label: 'Lendário',
                                  color: RarityColors.legendary,
                                  isSelected:
                                      _selectedRarity == CardRarity.legendary,
                                  onTap: () => setState(() =>
                                      _selectedRarity = CardRarity.legendary),
                                ),
                              ],
                            ),
                          ),

                          // Type Filters
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.only(
                                left: 16, right: 16, bottom: 8),
                            child: Row(
                              children: [
                                _FilterChip(
                                  label: 'Todos Tipos',
                                  isSelected: _selectedType == null,
                                  onTap: () =>
                                      setState(() => _selectedType = null),
                                  isSmall: true,
                                ),
                                ..._types.map((typeKey) {
                                  final localizedName =
                                      TranslationService.translateType(typeKey);
                                  return _FilterChip(
                                    label: localizedName,
                                    isSelected: _selectedType == typeKey,
                                    onTap: () =>
                                        setState(() => _selectedType = typeKey),
                                    isSmall: true,
                                    // Optional: Add type-specific colors here if available
                                  );
                                }),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Content Grid
                    Expanded(
                      child: _isLoading
                          ? Center(
                              child: CircularProgressIndicator(
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            )
                          : _collectionCards.isEmpty
                              ? _buildEmptyState(context)
                              : GridView.builder(
                                  padding: const EdgeInsets.all(16),
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount:
                                        2, // Adjusted for mobile readability
                                    crossAxisSpacing: 12,
                                    mainAxisSpacing: 12,
                                    childAspectRatio: 0.7,
                                  ),
                                  itemCount: _filteredCards.length,
                                  itemBuilder: (context, index) {
                                    final card = _filteredCards[index];
                                    final count =
                                        collection?.getCardCount(card.id) ?? 0;

                                    return Stack(
                                      children: [
                                        PokemonCardWidget(
                                          card: card,
                                          showStats: true,
                                          onTap: () {
                                            gameProvider.trackCardView();
                                            context.push('/card-detail',
                                                extra: card);
                                          },
                                        ),
                                        if (count > 1)
                                          Positioned(
                                            top: 8,
                                            right: 8,
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 4,
                                              ),
                                              decoration: BoxDecoration(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .primary,
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: Colors.black
                                                          .withValues(
                                                              alpha: 0.3),
                                                      blurRadius: 4,
                                                    )
                                                  ]),
                                              child: Text(
                                                'x$count',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    );
                                  },
                                ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inbox,
            size: 80,
            color: Theme.of(context)
                .colorScheme
                .onSurfaceVariant
                .withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Sua coleção está vazia',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: () => context.push('/pack-opening'),
            icon: const Icon(Icons.catching_pokemon),
            label: const Text('Abrir Pacotes'),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(icon,
              color: Theme.of(context).colorScheme.primary, size: 20),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            Text(
              value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
          ],
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final Color? color;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isSmall;

  const _FilterChip({
    required this.label,
    this.color,
    required this.isSelected,
    required this.onTap,
    this.isSmall = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final chipColor = color ?? theme.colorScheme.primary;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(
            horizontal: isSmall ? 12 : 16,
            vertical: isSmall ? 6 : 8,
          ),
          decoration: BoxDecoration(
            color: isSelected ? chipColor : theme.cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? chipColor : theme.dividerColor,
              width: 1,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: chipColor.withValues(alpha: 0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    )
                  ]
                : null,
          ),
          child: Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color:
                  isSelected ? Colors.white : theme.textTheme.bodyMedium?.color,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              fontSize: isSmall ? 12 : 14,
            ),
          ),
        ),
      ),
    );
  }
}
