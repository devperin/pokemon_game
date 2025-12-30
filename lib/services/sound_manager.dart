import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class SoundManager {
  static final SoundManager _instance = SoundManager._internal();
  factory SoundManager() => _instance;

  final AudioPlayer _bgmPlayer = AudioPlayer();

  SoundManager._internal();

  // Pre-load common sounds if necessary
  Future<void> init() async {
    // Optional: Preload sounds
  }

  Future<void> playSfx(String fileName) async {
    try {
      // In web/mobile, creating a new player for overlapping sounds is often safely handled by the plugin,
      // but for simple UI sfx, a single player or pool is often used.
      // For this MVP, we create a new player for each SFX to allow overlap (e.g., rapid clicks).
      // Note: Reusing a single player cuts off the previous sound.
      // Optimization: For heavy usage, a pool is better.
      final player = AudioPlayer();
      await player.play(AssetSource('audio/$fileName'));
      player.onPlayerComplete.listen((event) {
        player.dispose();
      });
    } catch (e) {
      debugPrint('Error playing sfx: $e');
    }
  }

  Future<void> playBgm(String fileName) async {
    try {
      await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
      await _bgmPlayer.play(AssetSource('audio/$fileName'));
    } catch (e) {
      debugPrint('Error playing bgm: $e');
    }
  }

  void stopBgm() {
    _bgmPlayer.stop();
  }
}
