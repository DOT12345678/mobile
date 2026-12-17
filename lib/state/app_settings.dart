import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Аппликейшний theme горим (light/dark/system).
class AppSettings extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.light;
  bool _loaded = false;

  ThemeMode get mode => _mode;

  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final v = prefs.getString('theme_mode');
      _mode = switch (v) {
        'dark' => ThemeMode.dark,
        'system' => ThemeMode.system,
        _ => ThemeMode.light,
      };
      notifyListeners();
    } catch (_) {}
  }

  Future<void> setMode(ThemeMode mode) async {
    _mode = mode;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'theme_mode',
        mode == ThemeMode.dark
            ? 'dark'
            : mode == ThemeMode.system
            ? 'system'
            : 'light',
      );
    } catch (_) {}
  }
}

final appSettings = AppSettings();
