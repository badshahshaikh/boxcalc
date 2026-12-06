import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/settings.dart';
import 'defaults.dart';
import 'settings_codec.dart';

/// Loads, saves and resets settings in the browser (shared_preferences).
class SettingsStore extends ChangeNotifier {
  SettingsStore({AppSettings? initial}) : _settings = initial ?? defaultSettings();

  AppSettings _settings;
  bool _loading = true;
  String? _loadError;

  AppSettings get settings => _settings;
  bool get loading => _loading;
  String? get loadError => _loadError;

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(settingsStorageKey);
      if (raw == null) {
        _settings = defaultSettings();
        _loadError = null;
      } else {
        try {
          _settings = decodeSettings(raw);
          _loadError = null;
        } on Object {
          _settings = defaultSettings();
          _loadError = 'Stored settings were invalid; defaults were loaded.';
        }
      }
    } on Object catch (_) {
      _settings = defaultSettings();
      _loadError = 'Browser storage is unavailable; defaults are in memory only.';
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> save(AppSettings next) async {
    _settings = next;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(settingsStorageKey, encodeSettings(next));
    } on Object catch (_) {
      _loadError = 'Could not save settings in browser storage.';
      notifyListeners();
    }
  }

  Future<void> reset() async {
    await save(defaultSettings());
  }
}
