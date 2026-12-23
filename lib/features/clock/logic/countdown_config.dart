import 'dart:convert';
import 'dart:io';

import '../../../core/constants/app_constants.dart';

/// Serializable countdown configuration shared across Clock, Settings, and
/// future QR device transfer.
class CountdownConfig {
  const CountdownConfig({
    required this.birthDate,
    required this.lifespanYears,
    this.showYears = true,
    this.showMonths = true,
    this.showWeeks = true,
    this.showDays = true,
    this.showHours = true,
    this.use24HourFormat = true,
    this.zeroPadNumbers = true,
  });

  factory CountdownConfig.defaults() {
    return CountdownConfig(
      birthDate: DateTime(1995, 1, 1),
      lifespanYears: AppConstants.defaultLifespanYears,
    );
  }

  final DateTime birthDate;
  final int lifespanYears;
  final bool showYears;
  final bool showMonths;
  final bool showWeeks;
  final bool showDays;
  final bool showHours;
  final bool use24HourFormat;
  final bool zeroPadNumbers;

  int get visibleUnitCount =>
      (showYears ? 1 : 0) +
      (showMonths ? 1 : 0) +
      (showWeeks ? 1 : 0) +
      (showDays ? 1 : 0) +
      (showHours ? 1 : 0);

  CountdownConfig copyWith({
    DateTime? birthDate,
    int? lifespanYears,
    bool? showYears,
    bool? showMonths,
    bool? showWeeks,
    bool? showDays,
    bool? showHours,
    bool? use24HourFormat,
    bool? zeroPadNumbers,
  }) {
    return CountdownConfig(
      birthDate: birthDate ?? this.birthDate,
      lifespanYears: (lifespanYears ?? this.lifespanYears)
          .clamp(AppConstants.minLifespanYears, AppConstants.maxLifespanYears),
      showYears: showYears ?? this.showYears,
      showMonths: showMonths ?? this.showMonths,
      showWeeks: showWeeks ?? this.showWeeks,
      showDays: showDays ?? this.showDays,
      showHours: showHours ?? this.showHours,
      use24HourFormat: use24HourFormat ?? this.use24HourFormat,
      zeroPadNumbers: zeroPadNumbers ?? this.zeroPadNumbers,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'schemaVersion': 1,
      'birthDate': birthDate.toIso8601String(),
      'lifespanYears': lifespanYears,
      'showYears': showYears,
      'showMonths': showMonths,
      'showWeeks': showWeeks,
      'showDays': showDays,
      'showHours': showHours,
      'use24HourFormat': use24HourFormat,
      'zeroPadNumbers': zeroPadNumbers,
    };
  }

  factory CountdownConfig.fromJson(Map<String, dynamic> json) {
    final defaults = CountdownConfig.defaults();
    final rawBirth = json['birthDate'] as String?;
    final parsedBirth =
        rawBirth != null ? DateTime.tryParse(rawBirth) : null;
    final rawLifespan = (json['lifespanYears'] as num?)?.toInt();

    return CountdownConfig(
      birthDate: parsedBirth ?? defaults.birthDate,
      lifespanYears: (rawLifespan ?? defaults.lifespanYears).clamp(
        AppConstants.minLifespanYears,
        AppConstants.maxLifespanYears,
      ),
      showYears: (json['showYears'] as bool?) ?? true,
      showMonths: (json['showMonths'] as bool?) ?? true,
      showWeeks: (json['showWeeks'] as bool?) ?? true,
      showDays: (json['showDays'] as bool?) ?? true,
      showHours: (json['showHours'] as bool?) ?? true,
      use24HourFormat: (json['use24HourFormat'] as bool?) ?? true,
      zeroPadNumbers: (json['zeroPadNumbers'] as bool?) ?? true,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CountdownConfig &&
        other.birthDate == birthDate &&
        other.lifespanYears == lifespanYears &&
        other.showYears == showYears &&
        other.showMonths == showMonths &&
        other.showWeeks == showWeeks &&
        other.showDays == showDays &&
        other.showHours == showHours &&
        other.use24HourFormat == use24HourFormat &&
        other.zeroPadNumbers == zeroPadNumbers;
  }

  @override
  int get hashCode => Object.hash(
        birthDate,
        lifespanYears,
        showYears,
        showMonths,
        showWeeks,
        showDays,
        showHours,
        use24HourFormat,
        zeroPadNumbers,
      );
}

/// Persists [CountdownConfig] locally as JSON so settings survive restarts.
class CountdownConfigStore {
  const CountdownConfigStore();

  File _configFile() {
    final appData = Platform.environment['APPDATA'];
    final baseDir = (appData != null && appData.isNotEmpty)
        ? '$appData${Platform.pathSeparator}DEADclock'
        : '${Directory.systemTemp.path}${Platform.pathSeparator}DEADclock';
    return File('$baseDir${Platform.pathSeparator}countdown_config.json');
  }

  Future<CountdownConfig> load() async {
    try {
      final file = _configFile();
      if (!await file.exists()) {
        return CountdownConfig.defaults();
      }
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map<String, dynamic>) {
        return CountdownConfig.defaults();
      }
      return CountdownConfig.fromJson(decoded);
    } catch (_) {
      return CountdownConfig.defaults();
    }
  }

  Future<void> save(CountdownConfig config) async {
    try {
      final file = _configFile();
      if (!await file.parent.exists()) {
        await file.parent.create(recursive: true);
      }
      await file.writeAsString(jsonEncode(config.toJson()));
    } catch (_) {
      // Ignore file system errors to keep the countdown widget uninterrupted.
    }
  }
}
