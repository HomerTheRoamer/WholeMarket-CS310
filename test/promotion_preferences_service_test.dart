import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wholemarket/services/promotion_preferences_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late PromotionPreferencesService service;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    service = PromotionPreferencesService('user1');
  });

  test('Returns false when no preference is saved', () async {
    expect(await service.loadActiveOnly(), isFalse);
  });

  test('Saves and restores active only preference', () async {
    expect(await service.saveActiveOnly(true), isTrue);

    final restoredService = PromotionPreferencesService('user1');

    expect(await restoredService.loadActiveOnly(), isTrue);
  });

  test('Updates an existing preference', () async {
    await service.saveActiveOnly(true);
    await service.saveActiveOnly(false);

    expect(await service.loadActiveOnly(), isFalse);
  });

  test('Keeps preferences separate for different users', () async {
    final otherService = PromotionPreferencesService('user2');

    await service.saveActiveOnly(true);
    await otherService.saveActiveOnly(false);

    expect(await service.loadActiveOnly(), isTrue);
    expect(await otherService.loadActiveOnly(), isFalse);
  });

  test('Returns false when saved data is invalid', () async {
    SharedPreferences.setMockInitialValues({
      'promotion_active_only_user1': 'invalid',
    });

    expect(await service.loadActiveOnly(), isFalse);
  });
}
