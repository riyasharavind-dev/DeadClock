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

  /// Notifies the primary Clock window of a countdown configuration change.
  static Future<void> setCountdownConfig(String jsonConfig) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.windows) {
      return;
    }
    try {
      await _channel.invokeMethod<void>('setCountdownConfig', jsonConfig);
    } on MissingPluginException {
      // Ignored in tests or environments without the native runner channel.
    }
  }

  /// Sends Startup & Behavior configuration to the native Windows runner.
  static Future<void> applyStartupBehavior(Map<String, dynamic> config) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.windows) {
      return;
    }
    try {
      await _channel.invokeMethod<void>('applyBehaviorConfig', config);
    } on MissingPluginException {
      // Ignored in tests or environments without the native runner channel.
    }
  }

  /// Notifies the primary Clock window of Startup & Behavior changes from Settings.
  static Future<void> setStartupBehaviorConfig(String jsonConfig) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.windows) {
      return;
    }
    try {
      await _channel.invokeMethod<void>('setStartupBehaviorConfig', jsonConfig);
    } on MissingPluginException {
      // Ignored in tests or environments without the native runner channel.
    }
  }

  /// Sends Widget size/position/resize-mode configuration to the native runner.
  static Future<void> applyWidgetConfig(
    Map<String, dynamic> config, {
    bool reposition = false,
  }) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.windows) {
      return;
    }
    try {
      await _channel.invokeMethod<void>('applyWidgetConfig', {
        ...config,
        'reposition': reposition,
      });
    } on MissingPluginException {
      // Ignored in tests or environments without the native runner channel.
    }
  }

  /// Notifies the primary Clock window of Widget customization changes.
  static Future<void> setWidgetConfig(
    String jsonConfig, {
    bool reposition = false,
  }) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.windows) {
      return;
    }
    try {
      await _channel.invokeMethod<void>('setWidgetConfig', {
        'json': jsonConfig,
        'reposition': reposition,
      });
    } on MissingPluginException {
      // Ignored in tests or environments without the native runner channel.
    }
  }

  /// Listens for theme, countdown, behavior, widget, position, and power events.
  static void listenForWindowUpdates({
    required ValueChanged<ThemeMode> onThemeChanged,
    required ValueChanged<String> onCountdownConfigChanged,
    ValueChanged<String>? onStartupBehaviorChanged,
    void Function(String jsonConfig, bool reposition)? onWidgetConfigChanged,
    void Function(int x, int y)? onWidgetPositionChanged,
    void Function(double width, double height)? onWidgetSizeChanged,
    VoidCallback? onPowerResume,
  }) {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.windows) {
      return;
    }
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onThemeChanged' && call.arguments is String) {
        onThemeChanged(parseThemeMode(call.arguments as String));
      } else if (call.method == 'onCountdownConfigChanged' &&
          call.arguments is String) {
        onCountdownConfigChanged(call.arguments as String);
      } else if (call.method == 'onStartupBehaviorChanged' &&
          call.arguments is String) {
        onStartupBehaviorChanged?.call(call.arguments as String);
      } else if (call.method == 'onWidgetConfigChanged' &&
          call.arguments is Map) {
        final args = call.arguments as Map;
        final json = args['json'] as String?;
        final reposition = (args['reposition'] as bool?) ?? false;
        if (json != null) {
          onWidgetConfigChanged?.call(json, reposition);
        }
      } else if (call.method == 'onWidgetPositionChanged' &&
          call.arguments is Map) {
        final args = call.arguments as Map;
        final x = (args['x'] as num?)?.toInt();
        final y = (args['y'] as num?)?.toInt();
        if (x != null && y != null) {
          onWidgetPositionChanged?.call(x, y);
        }
      } else if (call.method == 'onWidgetSizeChanged' &&
          call.arguments is Map) {
        final args = call.arguments as Map;
        final w = (args['width'] as num?)?.toDouble();
        final h = (args['height'] as num?)?.toDouble();
        if (w != null && h != null) {
          onWidgetSizeChanged?.call(w, h);
        }
      } else if (call.method == 'onPowerResume') {
        onPowerResume?.call();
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
