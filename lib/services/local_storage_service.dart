import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

class LocalStorageService {
  static const String _userKey = 'user';
  static const String _collectionKey = 'collection';
  static const String _missionsKey = 'missions';
  static const String _lastTimeRewardKey = 'lastTimeReward';

  Future<void> saveString(String key, String value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, value);
    } catch (e) {
      debugPrint('Error saving string to local storage: $e');
    }
  }

  Future<String?> getString(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(key);
    } catch (e) {
      debugPrint('Error getting string from local storage: $e');
      return null;
    }
  }

  Future<void> saveJson(String key, Map<String, dynamic> data) async {
    try {
      final jsonString = json.encode(data);
      await saveString(key, jsonString);
    } catch (e) {
      debugPrint('Error saving JSON to local storage: $e');
    }
  }

  Future<Map<String, dynamic>?> getJson(String key) async {
    try {
      final jsonString = await getString(key);
      if (jsonString != null) {
        return json.decode(jsonString) as Map<String, dynamic>;
      }
    } catch (e) {
      debugPrint('Error getting JSON from local storage: $e');
    }
    return null;
  }

  Future<void> remove(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(key);
    } catch (e) {
      debugPrint('Error removing key from local storage: $e');
    }
  }

  Future<void> clear() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
    } catch (e) {
      debugPrint('Error clearing local storage: $e');
    }
  }

  static String get userKey => _userKey;
  static String get collectionKey => _collectionKey;
  static String get missionsKey => _missionsKey;
  static String get lastTimeRewardKey => _lastTimeRewardKey;
}
