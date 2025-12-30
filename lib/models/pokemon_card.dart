enum CardRarity { common, uncommon, rare, legendary }

class CardAbility {
  final String name;
  final String originalName;
  final int power;
  final int accuracy;
  final String type;
  final int energyCost;
  final String description;

  CardAbility({
    required this.name,
    required this.originalName,
    required this.power,
    required this.accuracy,
    required this.type,
    required this.energyCost,
    this.description = '',
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'originalName': originalName,
        'power': power,
        'accuracy': accuracy,
        'type': type,
        'energyCost': energyCost,
        'description': description,
      };

  factory CardAbility.fromJson(Map<String, dynamic> json) => CardAbility(
        name: json['name'] as String,
        originalName: json['originalName'] as String,
        power: json['power'] as int,
        accuracy: json['accuracy'] as int,
        type: json['type'] as String,
        energyCost: json['energyCost'] as int,
        description: json['description'] as String? ?? '',
      );
}

class PokemonCard {
  final int id;
  final String name;
  final List<String> types;
  final String imageUrl;
  final CardRarity rarity;
  final bool isShiny;
  final int hp;
  final int attack;
  final int defense;
  final int speed;
  final List<CardAbility> abilities;
  final bool isFavorite;
  final bool isLocked;
  final DateTime createdAt;
  final DateTime updatedAt;

  PokemonCard({
    required this.id,
    required this.name,
    required this.types,
    required this.imageUrl,
    required this.rarity,
    this.isShiny = false,
    required this.hp,
    required this.attack,
    required this.defense,
    required this.speed,
    List<CardAbility>? abilities,
    this.isLocked = false,
    this.isFavorite = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : this.abilities = abilities ?? [],
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'types': types,
        'imageUrl': imageUrl,
        'rarity': rarity.name,
        'isShiny': isShiny,
        'hp': hp,
        'attack': attack,
        'defense': defense,
        'speed': speed,
        'abilities': abilities.map((e) => e.toJson()).toList(),
        'isLocked': isLocked,
        'isFavorite': isFavorite,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory PokemonCard.fromJson(Map<String, dynamic> json) => PokemonCard(
        id: json['id'] as int,
        name: json['name'] as String,
        types:
            (json['types'] as List<dynamic>).map((e) => e as String).toList(),
        imageUrl: json['imageUrl'] as String,
        rarity: CardRarity.values.firstWhere((e) => e.name == json['rarity']),
        isShiny: json['isShiny'] as bool? ?? false,
        hp: json['hp'] as int,
        attack: json['attack'] as int,
        defense: json['defense'] as int,
        speed: json['speed'] as int,
        abilities: (json['abilities'] as List<dynamic>?)
                ?.map((e) => CardAbility.fromJson(e))
                .toList() ??
            [],
        isLocked: json['isLocked'] as bool? ?? false,
        isFavorite: json['isFavorite'] as bool? ?? false,
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : null,
        updatedAt: json['updatedAt'] != null
            ? DateTime.parse(json['updatedAt'] as String)
            : null,
      );

  PokemonCard copyWith({
    int? id,
    String? name,
    List<String>? types,
    String? imageUrl,
    CardRarity? rarity,
    bool? isShiny,
    int? hp,
    int? attack,
    int? defense,
    int? speed,
    List<CardAbility>? abilities,
    bool? isLocked,
    bool? isFavorite,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      PokemonCard(
        id: id ?? this.id,
        name: name ?? this.name,
        types: types ?? this.types,
        imageUrl: imageUrl ?? this.imageUrl,
        rarity: rarity ?? this.rarity,
        isShiny: isShiny ?? this.isShiny,
        hp: hp ?? this.hp,
        attack: attack ?? this.attack,
        defense: defense ?? this.defense,
        speed: speed ?? this.speed,
        abilities: abilities ?? this.abilities,
        isLocked: isLocked ?? this.isLocked,
        isFavorite: isFavorite ?? this.isFavorite,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  String get rarityLabel {
    switch (rarity) {
      case CardRarity.common:
        return 'Comum';
      case CardRarity.uncommon:
        return 'Incomum';
      case CardRarity.rare:
        return 'Raro';
      case CardRarity.legendary:
        return 'Lendário';
    }
  }
}
