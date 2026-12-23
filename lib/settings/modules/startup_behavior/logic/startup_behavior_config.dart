import 'dart:convert';
import 'dart:io';

/// Application launch mode options.
enum LaunchMode {
  desktopWidget,
  settingsFirst,
  lastUsed,
}

/// Serializable configuration for the Startup & Behavior module.
class StartupBehaviorConfig {
  const StartupBehaviorConfig({
    this.launchAtStartup = false,
    this.startMinimized = false,
    this.launchMode = LaunchMode.desktopWidget,
    this.closeToTray = true,
    this.minimizeToTray = true,
    this.showTrayIcon = true,
    this.rememberWidgetPosition = true,
    this.singleInstance = true,
    this.lowResourceMode = true,
    this.lastWidgetX,
    this.lastWidgetY,
    this.lastUsedView = 'widget',
  });

  final bool launchAtStartup;
  final bool startMinimized;
  final LaunchMode launchMode;
  final bool closeToTray;
  final bool minimizeToTray;
  final bool showTrayIcon;
  final bool rememberWidgetPosition;
  final bool singleInstance;
  final bool lowResourceMode;
  final int? lastWidgetX;
  final int? lastWidgetY;
  final String lastUsedView;

  StartupBehaviorConfig copyWith({
    bool? launchAtStartup,
    bool? startMinimized,
    LaunchMode? launchMode,
    bool? closeToTray,
    bool? minimizeToTray,
    bool? showTrayIcon,
    bool? rememberWidgetPosition,
    bool? singleInstance,
    bool? lowResourceMode,
    int? lastWidgetX,
    int? lastWidgetY,
    String? lastUsedView,
  }) {
    return StartupBehaviorConfig(
      launchAtStartup: launchAtStartup ?? this.launchAtStartup,
      startMinimized: startMinimized ?? this.startMinimized,
      launchMode: launchMode ?? this.launchMode,
      closeToTray: closeToTray ?? this.closeToTray,
      minimizeToTray: minimizeToTray ?? this.minimizeToTray,
      showTrayIcon: showTrayIcon ?? this.showTrayIcon,
      rememberWidgetPosition:
          rememberWidgetPosition ?? this.rememberWidgetPosition,
      singleInstance: singleInstance ?? this.singleInstance,
      lowResourceMode: lowResourceMode ?? this.lowResourceMode,
      lastWidgetX: lastWidgetX ?? this.lastWidgetX,
      lastWidgetY: lastWidgetY ?? this.lastWidgetY,
      lastUsedView: lastUsedView ?? this.lastUsedView,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'launchAtStartup': launchAtStartup,
      'startMinimized': startMinimized,
      'launchMode': launchMode.name,
      'closeToTray': closeToTray,
      'minimizeToTray': minimizeToTray,
      'showTrayIcon': showTrayIcon,
      'rememberWidgetPosition': rememberWidgetPosition,
      'singleInstance': singleInstance,
      'lowResourceMode': lowResourceMode,
      'lastWidgetX': lastWidgetX,
      'lastWidgetY': lastWidgetY,
      'lastUsedView': lastUsedView,
    };
  }

  factory StartupBehaviorConfig.fromJson(Map<String, dynamic> json) {
    return StartupBehaviorConfig(
      launchAtStartup: (json['launchAtStartup'] as bool?) ?? false,
      startMinimized: (json['startMinimized'] as bool?) ?? false,
      launchMode: _parseLaunchMode(json['launchMode'] as String?),
      closeToTray: (json['closeToTray'] as bool?) ?? true,
      minimizeToTray: (json['minimizeToTray'] as bool?) ?? true,
      showTrayIcon: (json['showTrayIcon'] as bool?) ?? true,
      rememberWidgetPosition:
          (json['rememberWidgetPosition'] as bool?) ?? true,
      singleInstance: (json['singleInstance'] as bool?) ?? true,
      lowResourceMode: (json['lowResourceMode'] as bool?) ?? true,
      lastWidgetX: (json['lastWidgetX'] as num?)?.toInt(),
      lastWidgetY: (json['lastWidgetY'] as num?)?.toInt(),
      lastUsedView: (json['lastUsedView'] as String?) ?? 'widget',
    );
  }

  static LaunchMode _parseLaunchMode(String? raw) {
    switch (raw) {
      case 'settingsFirst':
        return LaunchMode.settingsFirst;
      case 'lastUsed':
        return LaunchMode.lastUsed;
      case 'desktopWidget':
      default:
        return LaunchMode.desktopWidget;
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is StartupBehaviorConfig &&
        other.launchAtStartup == launchAtStartup &&
        other.startMinimized == startMinimized &&
        other.launchMode == launchMode &&
        other.closeToTray == closeToTray &&
        other.minimizeToTray == minimizeToTray &&
        other.showTrayIcon == showTrayIcon &&
        other.rememberWidgetPosition == rememberWidgetPosition &&
        other.singleInstance == singleInstance &&
        other.lowResourceMode == lowResourceMode &&
        other.lastWidgetX == lastWidgetX &&
        other.lastWidgetY == lastWidgetY &&
        other.lastUsedView == lastUsedView;
  }

  @override
  int get hashCode => Object.hash(
        launchAtStartup,
        startMinimized,
        launchMode,
        closeToTray,
        minimizeToTray,
        showTrayIcon,
        rememberWidgetPosition,
        singleInstance,
        lowResourceMode,
        lastWidgetX,
        lastWidgetY,
        lastUsedView,
      );
}

/// Persists [StartupBehaviorConfig] locally in `%APPDATA%\DEADclock\`.
class StartupBehaviorStore {
  const StartupBehaviorStore();

  File _file() {
    final appData = Platform.environment['APPDATA'];
    final baseDir = (appData != null && appData.isNotEmpty)
        ? '$appData${Platform.pathSeparator}DEADclock'
        : '${Directory.systemTemp.path}${Platform.pathSeparator}DEADclock';
    return File('$baseDir${Platform.pathSeparator}startup_behavior.json');
  }

  Future<StartupBehaviorConfig> load() async {
    try {
      final file = _file();
      if (!await file.exists()) {
        return const StartupBehaviorConfig();
      }
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map<String, dynamic>) {
        return const StartupBehaviorConfig();
      }
      return StartupBehaviorConfig.fromJson(decoded);
    } catch (_) {
      return const StartupBehaviorConfig();
    }
  }

  Future<void> save(StartupBehaviorConfig config) async {
    try {
      final file = _file();
      if (!await file.parent.exists()) {
        await file.parent.create(recursive: true);
      }
      await file.writeAsString(jsonEncode(config.toJson()));
    } catch (_) {
      // Ignore storage errors to avoid interrupting the running app.
    }
  }
}
