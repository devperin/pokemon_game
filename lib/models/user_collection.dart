import 'package:batalha_pokmon/models/pokemon_card.dart';

class UserCollection {
  final String userId;
  final List<PokemonCard> cards;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserCollection({
    required this.userId,
    List<PokemonCard>? cards,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : cards = cards ?? [],
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  int get totalCards => cards.length;
  // Unique means distinct species (IDs).
  int get uniqueCards => cards.map((c) => c.id).toSet().length;

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'cards': cards.map((c) => c.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory UserCollection.fromJson(Map<String, dynamic> json) => UserCollection(
        userId: json['userId'] as String,
        cards: (json['cards'] as List<dynamic>?)
            ?.map((e) => PokemonCard.fromJson(e as Map<String, dynamic>))
            .toList(),
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );

  UserCollection copyWith({
    String? userId,
    List<PokemonCard>? cards,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      UserCollection(
        userId: userId ?? this.userId,
        cards: cards ?? List.from(this.cards),
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  void addCard(PokemonCard card) {
    cards.add(card);
  }

  void removeCard(PokemonCard card) {
    // Remove specific instance if possible, or by ID/stats equality.
    // Ideally we'd have unique instance IDs (UUIDs) but for now let's remove object reference
    // or finding first match if we pass a constructed object.

    // Since we pass generic "copies" in UI often, we need robust removal.
    // If the UI passes the ACTUAL object from the list, .remove(card) works.
    // If it is a copy, we might have issues.
    // Assuming UI passes objects from getCollectionCards(), they are references or fresh copies?
    // In new GameProvider, we will serve REAL objects from this list.

    // BUT we need a fallback for "remove by ID/properties" if references break.
    // For now, let's try direct remove, and if needed, find index.
    cards.remove(card);
  }

  // Helper to remove by ID (destroys first found)
  void removeCardById(int id) {
    final index = cards.indexWhere((c) => c.id == id);
    if (index != -1) {
      cards.removeAt(index);
    }
  }

  int getCardCount(int cardId) => cards.where((c) => c.id == cardId).length;
  bool hasCard(int cardId) => cards.any((c) => c.id == cardId);
}
