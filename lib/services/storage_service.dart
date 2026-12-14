import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/game_settings.dart';

/// Persistence contract for TimberRoll settings, high scores, and marble skins.
abstract class GameStorage {
  Future<GameSettings> loadSettings();
  Future<void> saveSettings(GameSettings settings);
}

class LocalStorageService implements GameStorage {
  static const String _settingsKey = 'timber_roll_settings_v1';

  @override
  Future<GameSettings> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_settingsKey);
    if (raw == null || raw.isEmpty) return const GameSettings();
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return GameSettings.fromJson(map);
    } catch (_) {
      return const GameSettings();
    }
  }

  @override
  Future<void> saveSettings(GameSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_settingsKey, jsonEncode(settings.toJson()));
  }
}
