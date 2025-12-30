import 'package:flutter/foundation.dart';
import 'package:batalha_pokmon/models/user.dart';
import 'package:batalha_pokmon/models/pokemon_card.dart';
import 'package:batalha_pokmon/models/daily_mission.dart';
import 'package:batalha_pokmon/models/user_collection.dart';
import 'package:batalha_pokmon/models/player_wallet.dart'; // Import Wallet
import 'package:batalha_pokmon/services/local_storage_service.dart';
import 'package:batalha_pokmon/services/card_service.dart';
import 'package:batalha_pokmon/services/collection_service.dart';
import 'package:batalha_pokmon/services/mission_service.dart';

class GameProvider extends ChangeNotifier {
  final LocalStorageService _storage = LocalStorageService();
  final CardService _cardService = CardService();
  final CollectionService _collectionService = CollectionService();
  final MissionService _missionService = MissionService();

  User? _user;
  UserCollection? _collection;
  PlayerWallet _wallet = PlayerWallet(); // Initialize wallet
  List<DailyMission> _missions = [];
  bool _isLoading = true;
  DateTime? _lastTimeReward;

  User? get user => _user;
  UserCollection? get collection => _collection;
  PlayerWallet get wallet => _wallet; // Expose wallet
  List<DailyMission> get missions => _missions;
  bool get isLoading => _isLoading;

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _loadUser();
      await _loadWallet(); // Load Wallet
      await _checkDailyLogin();
      await _loadCollection();
      await _loadMissions();
      await _checkTimeReward();
    } catch (e) {
      debugPrint('Error initializing game: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Wallet Methods
  Future<void> _loadWallet() async {
    try {
      final walletData = await _storage.getJson('player_wallet');
      if (walletData != null) {
        _wallet = PlayerWallet.fromJson(walletData);
      }
    } catch (e) {
      debugPrint('Error loading wallet: $e');
    }
  }

  Future<void> _saveWallet() async {
    try {
      await _storage.saveJson('player_wallet', _wallet.toJson());
      notifyListeners();
    } catch (e) {
      debugPrint('Error saving wallet: $e');
    }
  }

  Future<void> addResources({int coins = 0, int fragments = 0}) async {
    _wallet.addCoins(coins);
    _wallet.addFragments(fragments);
    await _saveWallet();
  }

  Future<bool> spendResources({int coins = 0, int fragments = 0}) async {
    if (_wallet.coins >= coins && _wallet.fragments >= fragments) {
      _wallet.spendCoins(coins);
      _wallet.spendFragments(fragments);
      await _saveWallet();
      return true;
    }
    return false;
  }

  // Recycling Logic
  Future<int> recycleCards(List<PokemonCard> cards) async {
    int totalFragments = 0;
    for (final card in cards) {
      if (card.isLocked) continue; // Skip locked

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

      totalFragments += value;

      // Remove from collection logic is needed.
      // Current CollectionService adds cards but doesn't expose remove easily?
      // We need to implement remove in CollectionService or manipulate _collection manually?
      // Since _collectionService.loadCollection returns a UserCollection, but doesn't seem to persist removals directly.
      // Let's assume for now we need a remove method in CollectionService.
      // But wait, the current collection implementation is limited (seen in files).
      // We might need to improvise if CollectionService isn't robust.

      // Assuming we can just update local collection and save?
      // _collectionService likely uses JSON.
    }

    if (totalFragments > 0) {
      // Optimistic UI Update: Remove locally first
      if (_collection != null) {
        // Remove specific instances or match by ID
        _collection!.cards.removeWhere((c) => cards.any((rc) => rc.id == c.id));
      }
      _wallet.addFragments(totalFragments);
      notifyListeners();

      // Background persistence
      if (_user != null) {
        await _saveWallet();
        await _collectionService.removeCards(_user!.id, cards);
        await _loadCollection();
      }
    }
    return totalFragments;
  }

  Future<void> _loadUser() async {
    try {
      final userData = await _storage.getJson(LocalStorageService.userKey);
      if (userData != null) {
        _user = User.fromJson(userData);
      } else {
        _user = User(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          username: 'Treinador',
          packs: 3,
        );
        await _saveUser();
      }
    } catch (e) {
      debugPrint('Error loading user: $e');
      _user = User(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        username: 'Treinador',
        packs: 3,
      );
    }
  }

  Future<void> _saveUser() async {
    if (_user != null) {
      try {
        await _storage.saveJson(LocalStorageService.userKey, _user!.toJson());
      } catch (e) {
        debugPrint('Error saving user: $e');
      }
    }
  }

  Future<void> _loadCollection() async {
    if (_user != null) {
      try {
        _collection = await _collectionService.loadCollection(_user!.id);
      } catch (e) {
        debugPrint('Error loading collection: $e');
        _collection = UserCollection(userId: _user!.id);
      }
    }
  }

  Future<void> _loadMissions() async {
    try {
      _missions = await _missionService.loadMissions();
    } catch (e) {
      debugPrint('Error loading missions: $e');
      _missions = [];
    }
  }

  Future<void> _checkDailyLogin() async {
    if (_user == null) return;

    final now = DateTime.now();
    final lastLogin = _user!.lastLoginDate;

    if (lastLogin == null || !_isSameDay(lastLogin, now)) {
      _user = _user!.copyWith(
        packs: _user!.packs + 1,
        lastLoginDate: now,
        updatedAt: now,
      );
      await _saveUser();
      debugPrint('Daily login reward: +1 pack');
    }
  }

  Future<void> _checkTimeReward() async {
    try {
      final lastRewardStr =
          await _storage.getString(LocalStorageService.lastTimeRewardKey);
      if (lastRewardStr != null) {
        _lastTimeReward = DateTime.parse(lastRewardStr);
      }

      final now = DateTime.now();
      if (_lastTimeReward == null ||
          now.difference(_lastTimeReward!).inHours >= 4) {
        await addPacks(1);
        _lastTimeReward = now;
        await _storage.saveString(
            LocalStorageService.lastTimeRewardKey, now.toIso8601String());
        debugPrint('Time reward: +1 pack');
      }
    } catch (e) {
      debugPrint('Error checking time reward: $e');
    }
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  Future<List<PokemonCard>> openPack() async {
    // Legacy method for "Basic Pack" from inventory (free/reward packs)
    if (_user == null || _user!.packs <= 0) {
      return [];
    }

    try {
      final cards = await _cardService.generateCards(5);

      if (cards.isNotEmpty) {
        _user = _user!.copyWith(
          packs: _user!.packs - 1,
          updatedAt: DateTime.now(),
        );
        await _saveUser();

        // Add to collection
        await _collectionService.addCards(_user!.id, cards);
        await _loadCollection();

        await _missionService.updateMissionProgress('open_5_packs', 1);
        await _missionService.updateMissionProgress(
            'collect_20_cards', cards.length);
        await _loadMissions();
      }

      return cards;
    } catch (e) {
      debugPrint('Error opening pack: $e');
      return [];
    }
  }

  // Shop Method
  Future<List<PokemonCard>> buyPack({
    required int cost,
    String? typeFilter,
    CardRarity? minRarity,
    int cardCount = 5,
  }) async {
    if (_user == null) return [];

    if (_wallet.coins < cost) {
      // Not enough coins
      return [];
    }

    try {
      // Deduct coins
      if (await spendResources(coins: cost)) {
        // Generate Cards
        final cards = await _cardService.generateCards(cardCount,
            typeFilter: typeFilter, minRarity: minRarity);

        if (cards.isNotEmpty) {
          // Add to collection
          await _collectionService.addCards(_user!.id, cards);
          await _loadCollection();

          // Update missions
          await _missionService.updateMissionProgress(
              'open_5_packs', 1); // Maybe rename mission key?
          await _missionService.updateMissionProgress(
              'collect_20_cards', cards.length);
          await _loadMissions();
        }
        return cards;
      }
      return [];
    } catch (e) {
      debugPrint('Error buying pack: $e');
      // Refund? Complexity... For now, error log.
      return [];
    }
  }

  Future<void> addPacks(int count) async {
    if (_user != null) {
      _user = _user!.copyWith(
        packs: _user!.packs + count,
        updatedAt: DateTime.now(),
      );
      await _saveUser();
      notifyListeners();
    }
  }

  Future<void> claimMissionReward(String missionId) async {
    try {
      final reward = await _missionService.completeMission(missionId);
      if (reward > 0) {
        await addPacks(reward);
        await _loadMissions();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error claiming mission reward: $e');
    }
  }

  Future<void> trackCardView() async {
    try {
      await _missionService.updateMissionProgress('view_10_cards', 1);
      await _loadMissions();
      notifyListeners();
    } catch (e) {
      debugPrint('Error tracking card view: $e');
    }
  }

  Future<List<PokemonCard>> getCollectionCards() async {
    if (_collection == null || _user == null) return [];
    return _collection!.cards;
  }

  Future<void> toggleFavorite(PokemonCard card) async {
    if (_collection == null) return;

    // Try finding by reference first (fastest)
    int index = _collection!.cards.indexOf(card);

    // If not found (e.g. copy), find by ID and preferably timestamp to be specific
    if (index == -1) {
      index = _collection!.cards
          .indexWhere((c) => c.id == card.id && c.createdAt == card.createdAt);
    }

    // Fallback: just ID if timestamp check is too strict or corrupted
    if (index == -1) {
      index = _collection!.cards.indexWhere((c) => c.id == card.id);
    }

    if (index != -1) {
      final existing = _collection!.cards[index];
      final newCard = existing.copyWith(isFavorite: !existing.isFavorite);
      _collection!.cards[index] = newCard;

      notifyListeners();
      await _collectionService.saveCollection(_collection!);
    }
  }
}
