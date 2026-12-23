import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';

enum WidgetFontWeightOption { regular, medium, semibold, bold }

enum WidgetNumberStyle { tabular, normal, italic }

enum WidgetHorizontalAlignment { left, center, right }

enum WidgetVerticalAlignment { top, center, bottom }

enum WidgetTextAlignment { left, center, right }

enum WidgetBackgroundStyle { solid, elevated, minimal }

/// Serializable configuration for the DEADclock desktop widget.
class WidgetConfig {
  const WidgetConfig({
    this.fontFamily = 'System Default',
    this.numberFontSize = 16.0,
    this.numberFontWeight = WidgetFontWeightOption.medium,
    this.numberFontStyle = WidgetNumberStyle.tabular,
    this.unitLabelFontSize = 8.5,
    this.width = defaultWidth,
    this.height = defaultHeight,
    this.allowManualResizing = false,
    this.rememberPosition = true,
    this.horizontalAlignment = WidgetHorizontalAlignment.right,
    this.verticalAlignment = WidgetVerticalAlignment.top,
    this.lastX,
    this.lastY,
    this.showTitle = true,
    this.showUnitLabels = true,
    this.showUnitIcons = false,
    this.numberAlignment = WidgetTextAlignment.center,
    this.cornerRadius = 16.0,
    this.showBorder = true,
    this.borderThickness = 1.0,
    this.backgroundStyle = WidgetBackgroundStyle.solid,
  });

  static const double defaultWidth = 420.0;
  static const double defaultHeight = 130.0;
  static const double minWidth = 320.0;
  static const double maxWidth = 760.0;
  static const double minHeight = 100.0;
  static const double maxHeight = 280.0;

  static const List<String> availableFontFamilies = [
    'System Default',
    'Segoe UI',
    'Consolas',
    'Georgia',
    'Arial',
  ];

  // Typography
  final String fontFamily;
  final double numberFontSize;
  final WidgetFontWeightOption numberFontWeight;
  final WidgetNumberStyle numberFontStyle;
  final double unitLabelFontSize;

  // Size
  final double width;
  final double height;
  final bool allowManualResizing;

  // Position
  final bool rememberPosition;
  final WidgetHorizontalAlignment horizontalAlignment;
  final WidgetVerticalAlignment verticalAlignment;
  final int? lastX;
  final int? lastY;

  // Display
  final bool showTitle;
  final bool showUnitLabels;
  final bool showUnitIcons;
  final WidgetTextAlignment numberAlignment;

  // Appearance
  final double cornerRadius;
  final bool showBorder;
  final double borderThickness;
  final WidgetBackgroundStyle backgroundStyle;

  String? get resolvedFontFamily =>
      fontFamily == 'System Default' ? null : fontFamily;

  FontWeight get resolvedFontWeight {
    switch (numberFontWeight) {
      case WidgetFontWeightOption.regular:
        return FontWeight.w400;
      case WidgetFontWeightOption.medium:
        return FontWeight.w500;
      case WidgetFontWeightOption.semibold:
        return FontWeight.w600;
      case WidgetFontWeightOption.bold:
        return FontWeight.w700;
    }
  }

  WidgetConfig copyWith({
    String? fontFamily,
    double? numberFontSize,
    WidgetFontWeightOption? numberFontWeight,
    WidgetNumberStyle? numberFontStyle,
    double? unitLabelFontSize,
    double? width,
    double? height,
    bool? allowManualResizing,
    bool? rememberPosition,
    WidgetHorizontalAlignment? horizontalAlignment,
    WidgetVerticalAlignment? verticalAlignment,
    int? lastX,
    int? lastY,
    bool clearSavedPosition = false,
    bool? showTitle,
    bool? showUnitLabels,
    bool? showUnitIcons,
    WidgetTextAlignment? numberAlignment,
    double? cornerRadius,
    bool? showBorder,
    double? borderThickness,
    WidgetBackgroundStyle? backgroundStyle,
  }) {
    return WidgetConfig(
      fontFamily: fontFamily ?? this.fontFamily,
      numberFontSize:
          (numberFontSize ?? this.numberFontSize).clamp(12.0, 28.0),
      numberFontWeight: numberFontWeight ?? this.numberFontWeight,
      numberFontStyle: numberFontStyle ?? this.numberFontStyle,
      unitLabelFontSize:
          (unitLabelFontSize ?? this.unitLabelFontSize).clamp(7.0, 13.0),
      width: (width ?? this.width).clamp(minWidth, maxWidth),
      height: (height ?? this.height).clamp(minHeight, maxHeight),
      allowManualResizing: allowManualResizing ?? this.allowManualResizing,
      rememberPosition: rememberPosition ?? this.rememberPosition,
      horizontalAlignment: horizontalAlignment ?? this.horizontalAlignment,
      verticalAlignment: verticalAlignment ?? this.verticalAlignment,
      lastX: clearSavedPosition ? null : (lastX ?? this.lastX),
      lastY: clearSavedPosition ? null : (lastY ?? this.lastY),
      showTitle: showTitle ?? this.showTitle,
      showUnitLabels: showUnitLabels ?? this.showUnitLabels,
      showUnitIcons: showUnitIcons ?? this.showUnitIcons,
      numberAlignment: numberAlignment ?? this.numberAlignment,
      cornerRadius: (cornerRadius ?? this.cornerRadius).clamp(0.0, 28.0),
      showBorder: showBorder ?? this.showBorder,
      borderThickness: (borderThickness ?? this.borderThickness).clamp(0.5, 4.0),
      backgroundStyle: backgroundStyle ?? this.backgroundStyle,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fontFamily': fontFamily,
      'numberFontSize': numberFontSize,
      'numberFontWeight': numberFontWeight.name,
      'numberFontStyle': numberFontStyle.name,
      'unitLabelFontSize': unitLabelFontSize,
      'width': width,
      'height': height,
      'allowManualResizing': allowManualResizing,
      'rememberPosition': rememberPosition,
      'horizontalAlignment': horizontalAlignment.name,
      'verticalAlignment': verticalAlignment.name,
      'lastX': lastX,
      'lastY': lastY,
      'showTitle': showTitle,
      'showUnitLabels': showUnitLabels,
      'showUnitIcons': showUnitIcons,
      'numberAlignment': numberAlignment.name,
      'cornerRadius': cornerRadius,
      'showBorder': showBorder,
      'borderThickness': borderThickness,
      'backgroundStyle': backgroundStyle.name,
    };
  }

  factory WidgetConfig.fromJson(Map<String, dynamic> json) {
    return WidgetConfig(
      fontFamily: (json['fontFamily'] as String?) ?? 'System Default',
      numberFontSize:
          ((json['numberFontSize'] as num?)?.toDouble() ?? 16.0).clamp(12.0, 28.0),
      numberFontWeight:
          _parseEnum(WidgetFontWeightOption.values, json['numberFontWeight'],
              WidgetFontWeightOption.medium),
      numberFontStyle: _parseEnum(WidgetNumberStyle.values,
          json['numberFontStyle'], WidgetNumberStyle.tabular),
      unitLabelFontSize:
          ((json['unitLabelFontSize'] as num?)?.toDouble() ?? 8.5)
              .clamp(7.0, 13.0),
      width: ((json['width'] as num?)?.toDouble() ?? defaultWidth)
          .clamp(minWidth, maxWidth),
      height: ((json['height'] as num?)?.toDouble() ?? defaultHeight)
          .clamp(minHeight, maxHeight),
      allowManualResizing: (json['allowManualResizing'] as bool?) ?? false,
      rememberPosition: (json['rememberPosition'] as bool?) ?? true,
      horizontalAlignment: _parseEnum(WidgetHorizontalAlignment.values,
          json['horizontalAlignment'], WidgetHorizontalAlignment.right),
      verticalAlignment: _parseEnum(WidgetVerticalAlignment.values,
          json['verticalAlignment'], WidgetVerticalAlignment.top),
      lastX: (json['lastX'] as num?)?.toInt(),
      lastY: (json['lastY'] as num?)?.toInt(),
      showTitle: (json['showTitle'] as bool?) ?? true,
      showUnitLabels: (json['showUnitLabels'] as bool?) ?? true,
      showUnitIcons: (json['showUnitIcons'] as bool?) ?? false,
      numberAlignment: _parseEnum(WidgetTextAlignment.values,
          json['numberAlignment'], WidgetTextAlignment.center),
      cornerRadius:
          ((json['cornerRadius'] as num?)?.toDouble() ?? 16.0).clamp(0.0, 28.0),
      showBorder: (json['showBorder'] as bool?) ?? true,
      borderThickness:
          ((json['borderThickness'] as num?)?.toDouble() ?? 1.0).clamp(0.5, 4.0),
      backgroundStyle: _parseEnum(WidgetBackgroundStyle.values,
          json['backgroundStyle'], WidgetBackgroundStyle.solid),
    );
  }

  static T _parseEnum<T extends Enum>(List<T> values, Object? raw, T fallback) {
    if (raw is! String) return fallback;
    for (final value in values) {
      if (value.name == raw) return value;
    }
    return fallback;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WidgetConfig &&
        other.fontFamily == fontFamily &&
        other.numberFontSize == numberFontSize &&
        other.numberFontWeight == numberFontWeight &&
        other.numberFontStyle == numberFontStyle &&
        other.unitLabelFontSize == unitLabelFontSize &&
        other.width == width &&
        other.height == height &&
        other.allowManualResizing == allowManualResizing &&
        other.rememberPosition == rememberPosition &&
        other.horizontalAlignment == horizontalAlignment &&
        other.verticalAlignment == verticalAlignment &&
        other.lastX == lastX &&
        other.lastY == lastY &&
        other.showTitle == showTitle &&
        other.showUnitLabels == showUnitLabels &&
        other.showUnitIcons == showUnitIcons &&
        other.numberAlignment == numberAlignment &&
        other.cornerRadius == cornerRadius &&
        other.showBorder == showBorder &&
        other.borderThickness == borderThickness &&
        other.backgroundStyle == backgroundStyle;
  }

  @override
  int get hashCode => Object.hashAll([
        fontFamily,
        numberFontSize,
        numberFontWeight,
        numberFontStyle,
        unitLabelFontSize,
        width,
        height,
        allowManualResizing,
        rememberPosition,
        horizontalAlignment,
        verticalAlignment,
        lastX,
        lastY,
        showTitle,
        showUnitLabels,
        showUnitIcons,
        numberAlignment,
        cornerRadius,
        showBorder,
        borderThickness,
        backgroundStyle,
      ]);
}

/// Persists [WidgetConfig] locally in `%APPDATA%\DEADclock\widget_config.json`.
class WidgetConfigStore {
  const WidgetConfigStore();

  File _file() {
    final appData = Platform.environment['APPDATA'];
    final baseDir = (appData != null && appData.isNotEmpty)
        ? '$appData${Platform.pathSeparator}DEADclock'
        : '${Directory.systemTemp.path}${Platform.pathSeparator}DEADclock';
    return File('$baseDir${Platform.pathSeparator}widget_config.json');
  }

  Future<WidgetConfig> load() async {
    try {
      final file = _file();
      if (!await file.exists()) {
        return const WidgetConfig();
      }
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map<String, dynamic>) {
        return const WidgetConfig();
      }
      return WidgetConfig.fromJson(decoded);
    } catch (_) {
      return const WidgetConfig();
    }
  }

  Future<void> save(WidgetConfig config) async {
    try {
      final file = _file();
      if (!await file.parent.exists()) {
        await file.parent.create(recursive: true);
      }
      await file.writeAsString(jsonEncode(config.toJson()));
    } catch (_) {
      // Ignore storage errors to avoid interrupting the running widget.
    }
  }
}
