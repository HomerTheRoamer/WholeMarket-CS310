import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wholemarket/services/inventory_preferences_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('saved filter comes back for the same user', () async {
    SharedPreferences.setMockInitialValues({});
    final service = InventoryPreferencesService('user1');

    await service.saveFilter(2);
    final saved = await InventoryPreferencesService('user1').loadFilter();

    expect(saved?.filter, 2);
  });

  test('another user does not get the saved filter', () async {
    SharedPreferences.setMockInitialValues({});
    await InventoryPreferencesService('user1').saveFilter(2);

    final saved = await InventoryPreferencesService('user2').loadFilter();

    expect(saved, isNull);
  });

  test('invalid saved filter goes back to All', () async {
    SharedPreferences.setMockInitialValues({
      'inventory_expiry_filter_user1': 99,
    });

    final saved = await InventoryPreferencesService('user1').loadFilter();

    expect(saved?.filter, 0);
  });

  test('custom filter without dates goes back to All', () async {
    SharedPreferences.setMockInitialValues({
      'inventory_expiry_filter_user1': 3,
    });

    final saved = await InventoryPreferencesService('user1').loadFilter();

    expect(saved?.filter, 0);
  });

  test('recent searches keep the newest five without duplicates', () async {
    SharedPreferences.setMockInitialValues({});
    final service = InventoryPreferencesService('user1');

    for (final text in ['milk', 'bread', 'eggs', 'cheese', 'apple', 'tea']) {
      await service.addRecentSearch(text);
    }
    await service.addRecentSearch('Bread');

    final searches = await service.loadRecentSearches();

    expect(searches, ['Bread', 'tea', 'apple', 'cheese', 'eggs']);
  });

  test('empty search is not saved', () async {
    SharedPreferences.setMockInitialValues({});
    final service = InventoryPreferencesService('user1');

    await service.addRecentSearch('   ');

    expect(await service.loadRecentSearches(), isEmpty);
  });
}