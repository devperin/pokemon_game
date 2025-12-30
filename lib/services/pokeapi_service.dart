import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';

class PokemonApiData {
  final int id;
  final String name;
  final List<String> types;
  final String imageUrl;
  final int hp;
  final int attack;
  final int defense;
  final int speed;
  final List<String> moveNames;
  final String rarity;

  PokemonApiData({
    required this.id,
    required this.name,
    required this.types,
    required this.imageUrl,
    required this.hp,
    required this.attack,
    required this.defense,
    required this.speed,
    required this.moveNames,
    this.rarity = 'Common',
  });

  Color get rarityColor {
    switch (rarity) {
      case 'Legendary':
      case 'legendary':
        return Colors.amber;
      case 'Epic':
      case 'epic':
        return Colors.purpleAccent;
      case 'Rare':
      case 'rare':
        return Colors.blueAccent;
      case 'Uncommon':
      case 'uncommon':
        return Colors.green;
      case 'Common':
      case 'common':
      default:
        return Colors.grey;
    }
  }
}

class PokeApiService {
  static const String _baseUrl = 'https://pokeapi.co/api/v2';
  static const int _maxPokemonId = 898;

  Future<PokemonApiData?> fetchPokemon(int id) async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/pokemon/$id'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;

        final types = (data['types'] as List)
            .map((t) => t['type']['name'] as String)
            .toList();

        final moveNames = (data['moves'] as List)
            .map((m) => m['move']['name'] as String)
            .take(20)
            .toList();

        final stats = data['stats'] as List;
        final hp = stats[0]['base_stat'] as int;
        final attack = stats[1]['base_stat'] as int;
        final defense = stats[2]['base_stat'] as int;
        final spAtk = stats[3]['base_stat'] as int;
        final spDef = stats[4]['base_stat'] as int;
        final speed = stats[5]['base_stat'] as int;

        // Calculate Rarity
        final totalStats = hp + attack + defense + spAtk + spDef + speed;
        String rarity = 'Common';
        if (totalStats >= 580) {
          rarity = 'Legendary';
        } else if (totalStats >= 480) {
          rarity = 'Epic';
        } else if (totalStats >= 380) {
          rarity = 'Rare';
        }

        final sprites = data['sprites'] as Map<String, dynamic>;
        final imageUrl =
            sprites['other']?['dream_world']?['front_default'] as String? ??
                sprites['other']?['official-artwork']?['front_default']
                    as String? ??
                sprites['front_default'] as String? ??
                '';

        return PokemonApiData(
          id: data['id'] as int,
          name: data['name'] as String,
          types: types,
          imageUrl: imageUrl,
          hp: hp,
          attack: attack,
          defense: defense,
          speed: speed,
          moveNames: moveNames,
          rarity: rarity,
        );
      }
    } catch (e) {
      debugPrint('Error fetching Pokemon $id: $e');
    }
    return null;
  }

  Future<Map<String, dynamic>?> fetchMoveDetails(String moveName) async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/move/$moveName'));
      if (response.statusCode == 200) {
        return json.decode(response.body) as Map<String, dynamic>;
      }
    } catch (e) {
      debugPrint('Error fetching move $moveName: $e');
    }
    return null;
  }

  Future<List<PokemonApiData>> fetchMultiplePokemon(List<int> ids) async {
    final results = <PokemonApiData>[];
    for (final id in ids) {
      final pokemon = await fetchPokemon(id);
      if (pokemon != null) {
        results.add(pokemon);
      }
    }
    return results;
  }

  Future<List<int>> fetchPokemonIdsByType(String type) async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/type/$type'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final pokemonList = data['pokemon'] as List;

        return pokemonList
            .map((p) {
              final url = p['pokemon']['url'] as String;
              final uriSegments = Uri.parse(url).pathSegments;
              final idStr = uriSegments.lastWhere((s) => s.isNotEmpty);
              return int.tryParse(idStr) ?? 0;
            })
            .where((id) => id > 0 && id <= _maxPokemonId)
            .toList();
      }
    } catch (e) {
      debugPrint('Error fetching type $type: $e');
    }
    return [];
  }

  static int get maxPokemonId => _maxPokemonId;
}
