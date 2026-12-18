import 'package:flutter/material.dart';

import '../services/settings_service.dart';
import 'session_notifier.dart';

class SettingsProvider extends SessionNotifier {
  final SettingsService _service;
  bool _darkMode = false;

  SettingsProvider(this._service);

  ThemeMode get themeMode => _darkMode ? ThemeMode.dark : ThemeMode.light;
  bool get darkMode => _darkMode;

  Future<void> load() async {
    try {
      _darkMode = await _service.loadDarkMode();
      notifyListeners();
    } catch (_) {
      // Light mode remains available if preferences cannot be read.
    }
  }

  Future<bool> setDarkMode(bool dark) async {
    final previous = _darkMode;
    _darkMode = dark;
    notifyListeners();
    try {
      if (await _service.saveDarkMode(dark)) return true;
    } catch (_) {}
    _darkMode = previous;
    notifyListeners();
    return false;
  }
}
