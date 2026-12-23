import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/date_calculator.dart';
import 'countdown_config.dart';

/// Coordinates countdown state, absolute target timestamp, and 1-second updates.
class CountdownController extends ChangeNotifier {
  CountdownController({
    DateTime? birthDate,
    int? lifespanYears,
    CountdownConfig? initialConfig,
    CountdownConfigStore? store,
    DateTime Function()? clock,
    bool autoStart = true,
  })  : _config = initialConfig ??
            CountdownConfig.defaults().copyWith(
              birthDate: birthDate,
              lifespanYears: lifespanYears,
            ),
        _store = store ?? const CountdownConfigStore(),
        _clock = clock ?? DateTime.now {
    _refresh();
    if (autoStart) {
      start();
    }
  }

  CountdownConfig _config;
  final CountdownConfigStore _store;
  final DateTime Function() _clock;
  Timer? _timer;
  late Duration _remaining;
  late CountdownBreakdown _breakdown;

  CountdownConfig get config => _config;
  DateTime get birthDate => _config.birthDate;
  int get lifespanYears => _config.lifespanYears;
  Duration get remaining => _remaining;
  CountdownBreakdown get breakdown => _breakdown;

  /// Absolute target timestamp computed from birthDate + lifespanYears.
  DateTime get targetDate => DateCalculator.calculateTargetDate(
        birthDate: _config.birthDate,
        lifespanYears: _config.lifespanYears,
      );

  int get currentAge => DateCalculator.calculateAge(
        birthDate: _config.birthDate,
        now: _clock(),
      );

  Duration remainingDuration({DateTime? now}) {
    return DateCalculator.calculateRemainingDuration(
      now: now ?? _clock(),
      targetDate: targetDate,
    );
  }

  Future<void> loadSavedConfig() async {
    final loaded = await _store.load();
    if (loaded == _config) return;
    _config = loaded;
    _refresh();
    notifyListeners();
  }

  Future<void> restoreSavedConfig() async {
    final loaded = await _store.load();
    _config = loaded;
    _refresh();
    notifyListeners();
  }

  Future<void> updateConfig(
    CountdownConfig newConfig, {
    bool persist = true,
  }) async {
    if (newConfig == _config) return;
    _config = newConfig;
    _refresh();
    notifyListeners();
    if (persist) {
      await _store.save(_config);
    }
  }

  Future<void> resetToDefaults() async {
    await updateConfig(CountdownConfig.defaults(), persist: true);
  }

  void applyJsonConfig(String rawJson) {
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! Map<String, dynamic>) return;
      final incoming = CountdownConfig.fromJson(decoded);
      if (incoming == _config) return;
      _config = incoming;
      _refresh();
      notifyListeners();
    } catch (_) {
      // Ignore malformed cross-window payloads.
    }
  }

  void start() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  void updateBirthDate(DateTime newBirthDate) {
    unawaited(updateConfig(_config.copyWith(birthDate: newBirthDate)));
  }

  void updateLifespanYears(int newLifespanYears) {
    final clamped = newLifespanYears.clamp(
      AppConstants.minLifespanYears,
      AppConstants.maxLifespanYears,
    );
    unawaited(updateConfig(_config.copyWith(lifespanYears: clamped)));
  }

  void recalculate() {
    _refresh();
    notifyListeners();
  }

  void _refresh() {
    final now = _clock();
    final target = targetDate;
    _remaining = DateCalculator.calculateRemainingDuration(
      now: now,
      targetDate: target,
    );
    _breakdown = DateCalculator.calculateBreakdown(
      now: now,
      targetDate: target,
    );
  }

  void _tick() {
    _refresh();
    notifyListeners();
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }
}
