import 'package:shared_preferences/shared_preferences.dart';

class SavedExpiryFilter {
  final int filter;
  final DateTime? start;
  final DateTime? end;

  const SavedExpiryFilter(this.filter, {this.start, this.end});
}

class InventoryPreferencesService {
  static const int maxRecentSearches = 5;

  final String userId;

  InventoryPreferencesService(this.userId);

  String get _filterKey => 'inventory_expiry_filter_$userId';
  String get _startKey => '${_filterKey}_start';
  String get _endKey => '${_filterKey}_end';

  Future<SavedExpiryFilter?> loadFilter() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getInt(_filterKey);
      if (saved == null) return null;

      final start = DateTime.tryParse(prefs.getString(_startKey) ?? '');
      final end = DateTime.tryParse(prefs.getString(_endKey) ?? '');

      var filter = saved >= 0 && saved <= 4 ? saved : 0;
      if (filter == 3 && (start == null || end == null)) {
        filter = 0;
      }

      return SavedExpiryFilter(filter, start: start, end: end);
    } catch (e) {
      return null;
    }
  }

  Future<bool> saveFilter(int filter, {DateTime? start, DateTime? end}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_filterKey, filter);

      if (filter == 3 && start != null && end != null) {
        await prefs.setString(_startKey, start.toIso8601String());
        await prefs.setString(_endKey, end.toIso8601String());
      }
      return true;
    } catch (e) {
      return false;
    }
  }
}