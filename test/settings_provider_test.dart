import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wholemarket/providers/settings_provider.dart';
import 'package:wholemarket/services/settings_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('theme survives a new settings provider', () async {
    SharedPreferences.setMockInitialValues({});
    final first = SettingsProvider(SettingsService());
    await first.load();
    expect(first.themeMode, ThemeMode.light);
    expect(await first.setDarkMode(true), isTrue);
    first.dispose();

    final reopened = SettingsProvider(SettingsService());
    await reopened.load();
    expect(reopened.themeMode, ThemeMode.dark);
    reopened.dispose();
  });
}
