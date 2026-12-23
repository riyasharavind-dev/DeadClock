import 'package:flutter/material.dart';

/// Manages the active [ThemeMode] for DEADclock.
///
/// Defaults to [ThemeMode.light].
class AppearanceController extends ChangeNotifier {
  AppearanceController({ThemeMode initialThemeMode = ThemeMode.light})
      : _themeMode = initialThemeMode;

  ThemeMode _themeMode;

  ThemeMode get themeMode => _themeMode;

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }
}
