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
  String get _searchKey => 'inventory_recent_searches_$userId';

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

  Future<List<String>> loadRecentSearches() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList(_searchKey) ?? [];
      return saved
          .where((text) => text.trim().isNotEmpty)
          .take(maxRecentSearches)
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<String>> addRecentSearch(String text) async {
    final search = text.trim();
    final searches = await loadRecentSearches();
    if (search.isEmpty) return searches;

    searches.removeWhere((item) => item.toLowerCase() == search.toLowerCase());
    searches.insert(0, search);
    if (searches.length > maxRecentSearches) {
      searches.removeRange(maxRecentSearches, searches.length);
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_searchKey, searches);
    } catch (e) {
      return searches;
    }
    return searches;
  }

  Future<void> clearRecentSearches() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_searchKey);
    } catch (e) {
      return;
    }
  }
}