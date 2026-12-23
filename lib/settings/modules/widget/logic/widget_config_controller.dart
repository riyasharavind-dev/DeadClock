import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'widget_config.dart';

/// Manages Widget customization state, persistence, and live updates.
class WidgetConfigController extends ChangeNotifier {
  WidgetConfigController({WidgetConfigStore? store})
      : _store = store ?? const WidgetConfigStore();

  final WidgetConfigStore _store;

  WidgetConfig _config = const WidgetConfig();
  bool _positionResetRequested = false;

  WidgetConfig get config => _config;
  bool get positionResetRequested => _positionResetRequested;

  Future<void> loadSavedConfig() async {
    _config = await _store.load();
    notifyListeners();
  }

  Future<void> updateConfig(
    WidgetConfig next, {
    bool persist = true,
    bool reposition = false,
  }) async {
    if (next == _config && !reposition) return;
    _config = next;
    _positionResetRequested = reposition;
    notifyListeners();
    _positionResetRequested = false;
    if (persist) {
      await _store.save(_config);
    }
  }

  Future<void> resetSize() async {
    await updateConfig(
      _config.copyWith(
        width: WidgetConfig.defaultWidth,
        height: WidgetConfig.defaultHeight,
      ),
    );
  }

  Future<void> resetPosition() async {
    await updateConfig(
      _config.copyWith(clearSavedPosition: true),
      reposition: true,
    );
  }

  Future<void> saveWindowPosition(int x, int y) async {
    if (!_config.rememberPosition) return;
    if (_config.lastX == x && _config.lastY == y) return;
    await updateConfig(
      _config.copyWith(lastX: x, lastY: y),
      persist: true,
    );
  }

  Future<void> saveWindowSize(double width, double height) async {
    if (!_config.allowManualResizing) return;
    final clampedW =
        width.clamp(WidgetConfig.minWidth, WidgetConfig.maxWidth).roundToDouble();
    final clampedH =
        height.clamp(WidgetConfig.minHeight, WidgetConfig.maxHeight).roundToDouble();
    if (_config.width == clampedW && _config.height == clampedH) return;
    await updateConfig(
      _config.copyWith(width: clampedW, height: clampedH),
      persist: true,
    );
  }

  void applyJsonConfig(String rawJson) {
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! Map<String, dynamic>) return;
      final incoming = WidgetConfig.fromJson(decoded);
      if (incoming == _config) return;
      _config = incoming;
      notifyListeners();
    } catch (_) {
      // Ignore malformed cross-window payloads.
    }
  }
}
