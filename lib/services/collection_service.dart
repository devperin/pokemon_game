import 'package:batalha_pokmon/models/user_collection.dart';
import 'package:batalha_pokmon/models/pokemon_card.dart';
import 'package:batalha_pokmon/services/local_storage_service.dart';
import 'package:flutter/foundation.dart';

class CollectionService {
  final LocalStorageService _storage = LocalStorageService();

  Future<UserCollection> loadCollection(String userId) async {
    try {
      final data = await _storage.getJson(LocalStorageService.collectionKey);
      if (data != null) {
        return UserCollection.fromJson(data);
      }
    } catch (e) {
      debugPrint('Error loading collection: $e');
    }
    return UserCollection(userId: userId);
  }

  Future<void> saveCollection(UserCollection collection) async {
    try {
      await _storage.saveJson(
        LocalStorageService.collectionKey,
        collection.toJson(),
      );
    } catch (e) {
      debugPrint('Error saving collection: $e');
    }
  }

  Future<void> addCards(String userId, List<PokemonCard> cards) async {
    try {
      final collection = await loadCollection(userId);
      for (final card in cards) {
        collection.addCard(card);
      }
      await saveCollection(collection.copyWith(updatedAt: DateTime.now()));
    } catch (e) {
      debugPrint('Error adding cards to collection: $e');
    }
  }

  Future<void> removeCards(String userId, List<PokemonCard> cards) async {
    try {
      final collection = await loadCollection(userId);
      for (final card in cards) {
        collection.removeCard(card);
      }
      await saveCollection(collection.copyWith(updatedAt: DateTime.now()));
    } catch (e) {
      debugPrint('Error removing cards from collection: $e');
    }
  }

  Future<int> getCardCount(String userId, int cardId) async {
    try {
      final collection = await loadCollection(userId);
      return collection.getCardCount(cardId);
    } catch (e) {
      debugPrint('Error getting card count: $e');
      return 0;
    }
  }

  Future<bool> hasCard(String userId, int cardId) async {
    try {
      final collection = await loadCollection(userId);
      return collection.hasCard(cardId);
    } catch (e) {
      debugPrint('Error checking if user has card: $e');
      return false;
    }
  }

  // Updated to return List<PokemonCard> directly
  Future<List<PokemonCard>> getAllCards(String userId) async {
    try {
      final collection = await loadCollection(userId);
      return collection.cards;
    } catch (e) {
      debugPrint('Error getting all cards: $e');
      return [];
    }
  }
}
