import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants.dart';

class AppSettingsService extends ChangeNotifier {
  AppSettingsService._();

  static final AppSettingsService instance = AppSettingsService._();

  bool notifications = true;
  bool location = true;
  String language = 'fr';
  ThemeMode themeMode = ThemeMode.light;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    notifications = prefs.getBool(AppConstants.keyNotificationsEnabled) ?? true;
    location = prefs.getBool(AppConstants.keyLocationEnabled) ?? true;
    language = prefs.getString(AppConstants.keyLanguage) ?? 'fr';
    final savedTheme = prefs.getString(AppConstants.keyThemeMode) ?? 'light';
    themeMode = _themeFromString(savedTheme);
    notifyListeners();
  }

  Future<void> setNotifications(bool value) async {
    notifications = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyNotificationsEnabled, value);
    notifyListeners();
  }

  Future<void> setLocation(bool value) async {
    location = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyLocationEnabled, value);
    notifyListeners();
  }

  Future<void> setLanguage(String value) async {
    language = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyLanguage, value);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode value) async {
    themeMode = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyThemeMode, _themeToString(value));
    notifyListeners();
  }

  ThemeMode _themeFromString(String value) {
    switch (value) {
      case 'dark':
        return ThemeMode.dark;
      case 'system':
        return ThemeMode.system;
      case 'light':
      default:
        return ThemeMode.light;
    }
  }

  String _themeToString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
      case ThemeMode.light:
        return 'light';
    }
  }
}
