import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/date_calculator.dart';

/// Coordinates countdown state and 1-second updates for the clock feature.
class CountdownController extends ChangeNotifier {
  CountdownController({
    DateTime? birthDate,
    int? lifespanYears,
    DateTime Function()? clock,
    bool autoStart = true,
  })  : _birthDate = birthDate ?? DateTime(1995, 1, 1),
        _lifespanYears = (lifespanYears ?? AppConstants.defaultLifespanYears)
            .clamp(AppConstants.minLifespanYears, AppConstants.maxLifespanYears),
        _clock = clock ?? DateTime.now {
    _refresh();
    if (autoStart) {
      start();
    }
  }

  // Temporary sample values until user customization is implemented.
  // These values produce an illustrative countdown, not a medical prediction.
  DateTime _birthDate;
  int _lifespanYears;
  final DateTime Function() _clock;
  Timer? _timer;
  late Duration _remaining;
  late CountdownBreakdown _breakdown;

  DateTime get birthDate => _birthDate;
  int get lifespanYears => _lifespanYears;
  Duration get remaining => _remaining;
  CountdownBreakdown get breakdown => _breakdown;

  DateTime get targetDate => DateCalculator.calculateTargetDate(
        birthDate: _birthDate,
        lifespanYears: _lifespanYears,
      );

  Duration remainingDuration({DateTime? now}) {
    return DateCalculator.calculateRemainingDuration(
      now: now ?? _clock(),
      targetDate: targetDate,
    );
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
    if (_birthDate == newBirthDate) return;
    _birthDate = newBirthDate;
    _refresh();
    notifyListeners();
  }

  void updateLifespanYears(int newLifespanYears) {
    final clamped = newLifespanYears.clamp(
      AppConstants.minLifespanYears,
      AppConstants.maxLifespanYears,
    );
    if (_lifespanYears == clamped) return;
    _lifespanYears = clamped;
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
