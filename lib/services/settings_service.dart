import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const _themeKey = 'wholemarket_dark_mode';

  Future<bool> loadDarkMode() async =>
      (await SharedPreferences.getInstance()).getBool(_themeKey) ?? false;

  Future<bool> saveDarkMode(bool dark) async =>
      (await SharedPreferences.getInstance()).setBool(_themeKey, dark);
}
