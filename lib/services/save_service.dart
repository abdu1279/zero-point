import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/game_state.dart';

class SaveService {
  static const _kSaveKey = 'zero_point_save_v1';
  static const _kSettingsKey = 'zero_point_settings_v1';

  static final SaveService instance = SaveService._();
  SaveService._();

  SharedPreferences? _prefs;
  GameSettings _settings = const GameSettings();
  SaveData? _cachedSave;

  GameSettings get settings => _settings;
  bool get hasSave => _cachedSave != null;
  SaveData? get cachedSave => _cachedSave;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
    final rawSettings = _prefs!.getString(_kSettingsKey);
    if (rawSettings != null) {
      try {
        _settings = GameSettings.fromJson(
            jsonDecode(rawSettings) as Map<String, dynamic>);
      } catch (_) {
        _settings = const GameSettings();
      }
    }
    final rawSave = _prefs!.getString(_kSaveKey);
    if (rawSave != null) {
      try {
        _cachedSave = SaveData.decode(rawSave);
      } catch (_) {
        _cachedSave = null;
      }
    }
  }

  Future<void> saveSettings(GameSettings settings) async {
    _settings = settings;
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setString(_kSettingsKey, jsonEncode(settings.toJson()));
  }

  Future<void> saveGame(SaveData data) async {
    _cachedSave = data;
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setString(_kSaveKey, data.encode());
  }

  Future<SaveData?> loadGame() async {
    if (_cachedSave != null) return _cachedSave;
    _prefs ??= await SharedPreferences.getInstance();
    final raw = _prefs!.getString(_kSaveKey);
    if (raw == null) return null;
    try {
      _cachedSave = SaveData.decode(raw);
      return _cachedSave;
    } catch (_) {
      return null;
    }
  }

  Future<void> clearSave() async {
    _cachedSave = null;
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.remove(_kSaveKey);
  }
}
