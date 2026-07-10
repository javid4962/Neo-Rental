import 'package:flutter/material.dart';
import '../../database/database_service.dart';

class ThemeController extends ChangeNotifier {
  final DatabaseService _db = DatabaseService.instance;
  late ThemeMode _themeMode;

  ThemeController() {
    _loadTheme();
  }

  ThemeMode get themeMode => _themeMode;

  void _loadTheme() {
    final modeStr = _db.getThemeMode();
    _themeMode = _parseThemeMode(modeStr);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _db.setThemeMode(_modeToString(mode));
  }

  ThemeMode _parseThemeMode(String mode) {
    switch (mode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  String _modeToString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      default:
        return 'system';
    }
  }
}
