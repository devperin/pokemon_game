import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/battle_models.dart';
import '../models/pokemon_card.dart';
import '../services/card_service.dart';
import '../services/translation_service.dart';
import '../providers/battle_provider.dart';
import '../services/pokeapi_service.dart';
import '../widgets/pokemon_card_widget.dart';
import '../providers/game_provider.dart';

class BattleSetupPage extends StatefulWidget {
  const BattleSetupPage({super.key});

  @override
  State<BattleSetupPage> createState() => _BattleSetupPageState();
}

class _BattleSetupPageState extends State<BattleSetupPage> {
  final CardService _cardService = CardService();
  List<PokemonCard> _availablePokemon = [];
  final List<BattlePokemon> _selectedTeam = [];
  bool _isLoading = true;

  // Filter State
  String _searchQuery = '';
  bool _showFavoritesOnly = false;
  CardRarity? _selectedRarity;
  String? _selectedType;
  List<PokemonCard> _filteredPokemon = [];

  final List<String> _allTypes = [
    'Fogo',
    'Água',
    'Grama',
    'Elétrico',
    'Psíquico',
    'Gelo',
    'Dragão',
    'Noturno',
    'Fada',
    'Metal',
    'Terra',
    'Rocha',
    'Lutador',
    'Fantasma',
    'Venenoso',
    'Inseto',
    'Voador',
    'Normal'
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPokemon();
    });
  }

  Future<void> _loadPokemon() async {
    final gameProvider = context.read<GameProvider>();
    final userCards = await gameProvider.getCollectionCards();

    if (mounted) {
      setState(() {
        _availablePokemon = userCards;
        _isLoading = false;
        _filterPokemon();
      });
    }
  }

  void _filterPokemon() {
    setState(() {
      _filteredPokemon = _availablePokemon.where((card) {
        // Search
        if (_searchQuery.isNotEmpty &&
            !card.name.toLowerCase().contains(_searchQuery.toLowerCase())) {
          return false;
        }

        // Favorites
        if (_showFavoritesOnly && !card.isFavorite) {
          return false;
        }

        // Rarity
        if (_selectedRarity != null && card.rarity != _selectedRarity) {
          return false;
        }

        // Type
        if (_selectedType != null &&
            !card.types
                .any((t) => t.toLowerCase() == _selectedType!.toLowerCase())) {
          return false;
        }

        return true;
      }).toList();
    });
  }

  void _toggleSelection(PokemonCard card) {
    if (_selectedTeam.any((p) => p.baseData.id == card.id)) {
      setState(() {
        _selectedTeam.removeWhere((p) => p.baseData.id == card.id);
      });
    } else {
      if (_selectedTeam.length < 3) {
        _configurePokemon(card);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sua equipe já está cheia!'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _configurePokemon(PokemonCard card) async {
    // Map CardAbility to BattleMove
    final moves = [
      BattleMove.basicAttack(),
      BattleMove.defend(),
    ];

    for (final ability in card.abilities) {
      final typeEnum = ElementalType.values.firstWhere(
        (e) =>
            TranslationService.translateType(e.name) == ability.type ||
            e.name == ability.type.toLowerCase(),
        orElse: () => ElementalType.normal,
      );

      moves.add(BattleMove(
        name: ability.name,
        power: ability.power,
        accuracy: ability.accuracy,
        type: typeEnum,
        energyCost: ability.energyCost,
        isUltimate: ability.power > 100,
      ));
    }

    final apiData = PokemonApiData(
      id: card.id,
      name: card.name,
      types: card.types,
      imageUrl: card.imageUrl,
      hp: card.hp,
      attack: card.attack,
      defense: card.defense,
      speed: card.speed,
      moveNames: [],
      rarity: card
          .rarityLabel, // Use label for display (e.g. 'Comum') or name? 'Common' matches switch default.
      // But switch cases in PokeApiService are English-like but case insensitive.
      // CardRarity.common -> 'Comum'.
      // Let's us card.rarity.name capitalized.
    );

    setState(() {
      _selectedTeam.add(BattlePokemon(
        baseData: apiData,
        currentHp: apiData.hp * 5,
        equippedMoves: moves,
      ));
    });
  }

  void _startBattle() async {
    if (_selectedTeam.length != 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione 3 Pokémon para batalhar!')),
      );
      return;
    }

    // Generate Bot Team via CardService
    final botCards = await _cardService.generateCards(3);
    final botTeam = <BattlePokemon>[];

    for (final card in botCards) {
      final moves = [
        BattleMove.basicAttack(),
        BattleMove.defend(),
      ];

      for (final ability in card.abilities) {
        final typeEnum = ElementalType.values.firstWhere(
          (e) =>
              TranslationService.translateType(e.name) == ability.type ||
              e.name == ability.type.toLowerCase(),
          orElse: () => ElementalType.normal,
        );
        moves.add(BattleMove(
          name: ability.name,
          power: ability.power,
          accuracy: ability.accuracy,
          type: typeEnum,
          energyCost: ability.energyCost,
          isUltimate: ability.power > 100,
        ));
      }

      final apiData = PokemonApiData(
        id: card.id,
        name: card.name,
        types: card.types,
        imageUrl: card.imageUrl,
        hp: card.hp,
        attack: card.attack,
        defense: card.defense,
        speed: card.speed,
        moveNames: [],
        rarity: card.rarity
            .name, // Use simple name here, capitalize effectively handled by switch
      );

      botTeam.add(BattlePokemon(
        baseData: apiData,
        currentHp: apiData.hp * 5,
        equippedMoves: moves,
      ));
    }

    if (mounted) {
      context.read<BattleProvider>().startBattle(_selectedTeam, botTeam);
      context.go('/battle/active');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Montar Equipe'),
        centerTitle: true,
        backgroundColor:
            Theme.of(context).scaffoldBackgroundColor.withOpacity(0.8),
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Column(
                children: [
                  // Team Section
                  _buildTeamSection(),

                  // Filter Section
                  _buildFilterSection(),

                  const Divider(height: 1),

                  // Available Cards Section
                  Expanded(
                    child: _filteredPokemon.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.search_off,
                                    size: 64,
                                    color: Theme.of(context).disabledColor),
                                const SizedBox(height: 16),
                                Text(
                                  _availablePokemon.isEmpty
                                      ? 'Você não possui cartas!'
                                      : 'Nenhum Pokémon encontrado.',
                                  style:
                                      Theme.of(context).textTheme.headlineSmall,
                                ),
                                if (_availablePokemon.isEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    'Abra pacotes para conseguir Pokémon',
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                  const SizedBox(height: 16),
                                  ElevatedButton(
                                    onPressed: () => context
                                        .go('/pack-opening'), // Verify route
                                    child: const Text('Abrir Pacotes'),
                                  ),
                                ]
                              ],
                            ),
                          )
                        : Container(
                            color: Theme.of(context)
                                .colorScheme
                                .surface
                                .withOpacity(0.5),
                            child: GridView.builder(
                              padding: const EdgeInsets.all(12),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                childAspectRatio: 0.65,
                                crossAxisSpacing: 10,
                                mainAxisSpacing: 10,
                              ),
                              itemCount: _filteredPokemon.length,
                              itemBuilder: (context, index) {
                                final pokemon = _filteredPokemon[index];
                                final isSelected = _selectedTeam
                                    .any((p) => p.baseData.id == pokemon.id);

                                return Stack(
                                  children: [
                                    PokemonCardWidget(
                                      card: pokemon,
                                      isSelected: isSelected,
                                      onTap: () => _toggleSelection(pokemon),
                                    ),
                                    Positioned(
                                      top: 4,
                                      right: 4,
                                      child: Material(
                                        color: Colors.transparent,
                                        child: InkWell(
                                          onTap: () async {
                                            await context
                                                .read<GameProvider>()
                                                .toggleFavorite(pokemon);
                                            _loadPokemon(); // Reload to refresh state
                                          },
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          child: Container(
                                            padding: const EdgeInsets.all(4),
                                            decoration: BoxDecoration(
                                              color:
                                                  Colors.black.withOpacity(0.5),
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(
                                              pokemon.isFavorite
                                                  ? Icons.favorite
                                                  : Icons.favorite_border,
                                              color: pokemon.isFavorite
                                                  ? Colors.red
                                                  : Colors.white,
                                              size: 16,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                                    .animate()
                                    .fade(
                                        duration: 400.ms,
                                        delay: (50 * index).ms)
                                    .scale(begin: const Offset(0.8, 0.8));
                              },
                            ),
                          ),
                  ),

                  // Action Bar
                  Container(
                    padding: const EdgeInsets.all(16.0),
                    decoration: BoxDecoration(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, -5),
                        ),
                      ],
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed:
                            _selectedTeam.length == 3 ? _startBattle : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              Theme.of(context).colorScheme.primary,
                          foregroundColor:
                              Theme.of(context).colorScheme.onPrimary,
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          _selectedTeam.length == 3
                              ? 'INICIAR BATALHA'
                              : 'SELECIONE 3 POKÉMON (${_selectedTeam.length}/3)',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildTeamSection() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).dividerColor.withOpacity(0.1),
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sua Equipe',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(3, (index) {
              if (index < _selectedTeam.length) {
                final pokemon = _selectedTeam[index];
                // Match original card data to display
                final simpleCard = PokemonCard(
                  id: pokemon.baseData.id,
                  name: pokemon.baseData.name,
                  types: pokemon.baseData.types,
                  imageUrl: pokemon.baseData.imageUrl,
                  rarity: CardRarity.common, // Info lost
                  isShiny: false, // Info lost
                  hp: pokemon.baseData.hp,
                  attack: pokemon.baseData.attack,
                  defense: pokemon.baseData.defense,
                  speed: pokemon.baseData.speed,
                  abilities: [],
                );

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: SizedBox(
                      height: 120, // Smaller version
                      child: Stack(
                        children: [
                          PokemonCardWidget(
                            card: simpleCard,
                            isSelected: true,
                            onTap: () {
                              // Unselect by finding in list
                              setState(() {
                                _selectedTeam.removeAt(index);
                              });
                            },
                            showStats: false, // Hide stats in small view
                          ),
                          Positioned(
                            right: -5,
                            top: -5,
                            child: CircleAvatar(
                              radius: 10,
                              backgroundColor: Colors.red,
                              child: const Icon(Icons.close,
                                  size: 12, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                      .animate()
                      .scale(duration: 200.ms, curve: Curves.easeOutBack),
                );
              } else {
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Container(
                      height: 120,
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest
                            .withOpacity(0.3),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color:
                              Theme.of(context).dividerColor.withOpacity(0.2),
                          style: BorderStyle.solid,
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          Icons.add,
                          color: Theme.of(context).disabledColor,
                        ),
                      ),
                    ),
                  ),
                );
              }
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterSection() {
    return Container(
      padding: const EdgeInsets.all(12),
      color: Theme.of(context).cardColor,
      child: Column(
        children: [
          // Search Bar
          TextField(
            onChanged: (value) {
              _searchQuery = value;
              _filterPokemon();
            },
            decoration: InputDecoration(
              hintText: 'Pesquisar Pokémon...',
              prefixIcon: const Icon(Icons.search),
              isDense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Theme.of(context).scaffoldBackgroundColor,
            ),
          ),
          const SizedBox(height: 12),

          // Filters Row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                // Favorites Filter
                FilterChip(
                  label:
                      const Icon(Icons.favorite, size: 16, color: Colors.red),
                  selected: _showFavoritesOnly,
                  onSelected: (bool selected) {
                    setState(() {
                      _showFavoritesOnly = selected;
                      _filterPokemon();
                    });
                  },
                  showCheckmark: false,
                  selectedColor: Colors.red.withOpacity(0.2),
                ),
                const SizedBox(width: 8),

                // Rarity Dropdown
                DropdownButtonHideUnderline(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: DropdownButton<CardRarity>(
                      value: _selectedRarity,
                      hint: const Text('Raridade'),
                      icon: const Icon(Icons.arrow_drop_down),
                      onChanged: (CardRarity? newValue) {
                        setState(() {
                          _selectedRarity = newValue;
                          _filterPokemon();
                        });
                      },
                      items: [
                        const DropdownMenuItem<CardRarity>(
                          value: null,
                          child: Text('Todas as Raridades'),
                        ),
                        ...CardRarity.values.map((CardRarity rarity) {
                          String label = '';
                          switch (rarity) {
                            case CardRarity.common:
                              label = 'Comum';
                              break;
                            case CardRarity.uncommon:
                              label = 'Incomum';
                              break;
                            case CardRarity.rare:
                              label = 'Raro';
                              break;
                            case CardRarity.legendary:
                              label = 'Lendário';
                              break;
                          }
                          return DropdownMenuItem<CardRarity>(
                            value: rarity,
                            child: Text(label),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Type Dropdown
                DropdownButtonHideUnderline(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: DropdownButton<String>(
                      value: _selectedType,
                      hint: const Text('Tipo'),
                      icon: const Icon(Icons.arrow_drop_down),
                      onChanged: (String? newValue) {
                        setState(() {
                          _selectedType = newValue;
                          _filterPokemon();
                        });
                      },
                      items: [
                        const DropdownMenuItem<String>(
                          value: null,
                          child: Text('Todos os Tipos'),
                        ),
                        ..._allTypes.map((String type) {
                          return DropdownMenuItem<String>(
                            value: type,
                            child: Text(type),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
