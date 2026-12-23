import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'startup_behavior_config.dart';
import 'windows_startup_service.dart';

/// Manages Startup & Behavior settings, persistence, and native sync.
class StartupBehaviorController extends ChangeNotifier {
  StartupBehaviorController({
    StartupBehaviorStore? store,
    WindowsStartupService? startupService,
  })  : _store = store ?? const StartupBehaviorStore(),
        _startupService = startupService ?? const WindowsStartupService();

  final StartupBehaviorStore _store;
  final WindowsStartupService _startupService;

  StartupBehaviorConfig _config = const StartupBehaviorConfig();
  String? _startupError;

  StartupBehaviorConfig get config => _config;
  String? get startupError => _startupError;

  Future<void> loadSavedConfig() async {
    _config = await _store.load();
    notifyListeners();
  }

  Future<void> setLaunchAtStartup(bool enabled) async {
    _startupError = null;
    final error = await _startupService.setLaunchAtStartup(enabled);
    if (error != null) {
      _startupError = error;
      notifyListeners();
      return;
    }
    await updateConfig(_config.copyWith(launchAtStartup: enabled));
  }

  Future<void> updateConfig(
    StartupBehaviorConfig next, {
    bool persist = true,
  }) async {
    if (next == _config) return;
    _config = next;
    notifyListeners();
    if (persist) {
      await _store.save(_config);
    }
  }

  Future<void> saveWidgetPosition(int x, int y) async {
    if (!_config.rememberWidgetPosition) return;
    if (_config.lastWidgetX == x && _config.lastWidgetY == y) return;
    await updateConfig(
      _config.copyWith(lastWidgetX: x, lastWidgetY: y),
      persist: true,
    );
  }

  void applyJsonConfig(String rawJson) {
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! Map<String, dynamic>) return;
      final incoming = StartupBehaviorConfig.fromJson(decoded);
      if (incoming == _config) return;
      _config = incoming;
      notifyListeners();
    } catch (_) {
      // Ignore malformed cross-window payloads.
    }
  }
}
