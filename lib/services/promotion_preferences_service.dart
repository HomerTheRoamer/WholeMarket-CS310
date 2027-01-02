import 'package:shared_preferences/shared_preferences.dart';

class PromotionPreferencesService {
  final String userId;

  PromotionPreferencesService(this.userId);

  String get _filterKey => 'promotion_active_only_$userId';

  Future<bool> loadActiveOnly() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_filterKey) ?? false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> saveActiveOnly(bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.setBool(_filterKey, value);
    } catch (e) {
      return false;
    }
  }
}
