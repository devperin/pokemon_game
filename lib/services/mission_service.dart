import 'dart:convert';
import 'package:batalha_pokmon/models/daily_mission.dart';
import 'package:batalha_pokmon/services/local_storage_service.dart';
import 'package:flutter/foundation.dart';

class MissionService {
  final LocalStorageService _storage = LocalStorageService();

  Future<List<DailyMission>> loadMissions() async {
    try {
      final jsonString =
          await _storage.getString(LocalStorageService.missionsKey);
      if (jsonString != null) {
        final List<dynamic> jsonList = json.decode(jsonString);
        final missions = jsonList
            .map((json) => DailyMission.fromJson(json as Map<String, dynamic>))
            .toList();

        final now = DateTime.now();
        final activeMissions =
            missions.where((m) => m.expiresAt.isAfter(now)).toList();

        if (activeMissions.length != missions.length) {
          await _generateAndSaveDailyMissions();
          return await loadMissions();
        }

        return activeMissions;
      }
    } catch (e) {
      debugPrint('Error loading missions: $e');
    }

    await _generateAndSaveDailyMissions();
    return await loadMissions();
  }

  Future<void> _generateAndSaveDailyMissions() async {
    final now = DateTime.now();
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

    final missions = [
      DailyMission(
        id: 'view_10_cards',
        title: 'Explorador de Cartas',
        description: 'Visualize 10 cartas diferentes',
        type: MissionType.viewCards,
        target: 10,
        reward: 1,
        expiresAt: endOfDay,
      ),
      DailyMission(
        id: 'open_5_packs',
        title: 'Colecionador',
        description: 'Abra 5 pacotes de cartas',
        type: MissionType.openPacks,
        target: 5,
        reward: 2,
        expiresAt: endOfDay,
      ),
      DailyMission(
        id: 'collect_20_cards',
        title: 'Mestre Pokémon',
        description: 'Colete 20 cartas novas',
        type: MissionType.collectCards,
        target: 20,
        reward: 3,
        expiresAt: endOfDay,
      ),
    ];

    await saveMissions(missions);
  }

  Future<void> saveMissions(List<DailyMission> missions) async {
    try {
      final jsonList = missions.map((m) => m.toJson()).toList();
      final jsonString = json.encode(jsonList);
      await _storage.saveString(LocalStorageService.missionsKey, jsonString);
    } catch (e) {
      debugPrint('Error saving missions: $e');
    }
  }

  Future<void> updateMissionProgress(String missionId, int progress) async {
    try {
      final missions = await loadMissions();
      final index = missions.indexWhere((m) => m.id == missionId);

      if (index != -1) {
        final mission = missions[index];
        final newProgress =
            (mission.progress + progress).clamp(0, mission.target);
        final completed = newProgress >= mission.target;

        missions[index] = mission.copyWith(
          progress: newProgress,
          completed: completed,
          updatedAt: DateTime.now(),
        );

        await saveMissions(missions);
      }
    } catch (e) {
      debugPrint('Error updating mission progress: $e');
    }
  }

  Future<int> completeMission(String missionId) async {
    try {
      final missions = await loadMissions();
      final index = missions.indexWhere((m) => m.id == missionId);

      if (index != -1) {
        final mission = missions[index];
        if (mission.completed) {
          return mission.reward;
        }
      }
    } catch (e) {
      debugPrint('Error completing mission: $e');
    }
    return 0;
  }
}
