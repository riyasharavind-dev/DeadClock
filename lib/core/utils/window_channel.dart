import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Platform channel for native desktop window interactions on Windows.
class WindowChannel {
  const WindowChannel._();

  static const MethodChannel _channel = MethodChannel('deadclock/window');

  /// Initiates a native OS window drag on Windows.
  static Future<void> startDragging() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.windows) {
      return;
    }
    try {
      await _channel.invokeMethod<void>('startDragging');
    } on MissingPluginException {
      // Ignored in tests or environments without the native runner channel.
    }
  }

  /// Opens the Settings module in a separate desktop window.
  static Future<void> openSettings(ThemeMode currentThemeMode) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.windows) {
      return;
    }
    try {
      await _channel.invokeMethod<void>(
        'openSettings',
        currentThemeMode.name,
      );
    } on MissingPluginException {
      // Ignored in tests or environments without the native runner channel.
    }
  }

  /// Notifies the primary Clock window of a theme change from Settings.
  static Future<void> setThemeMode(ThemeMode themeMode) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.windows) {
      return;
    }
    try {
      await _channel.invokeMethod<void>('setThemeMode', themeMode.name);
    } on MissingPluginException {
      // Ignored in tests or environments without the native runner channel.
    }
  }

  /// Listens for theme changes sent from the Settings window.
  static void listenForThemeChanges(ValueChanged<ThemeMode> onChanged) {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.windows) {
      return;
    }
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onThemeChanged' && call.arguments is String) {
        onChanged(parseThemeMode(call.arguments as String));
      }
    });
  }

  /// Parses a [ThemeMode] name string, defaulting to [ThemeMode.light].
  static ThemeMode parseThemeMode(String? value) {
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
}
