import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/window_channel.dart';
import '../features/clock/logic/countdown_controller.dart';
import '../features/clock/screens/clock_screen.dart';
import '../settings/modules/appearance/logic/appearance_controller.dart';
import '../settings/modules/startup_behavior/logic/startup_behavior_config.dart';
import '../settings/modules/startup_behavior/logic/startup_behavior_controller.dart';
import '../settings/modules/update/logic/update_controller.dart';
import '../settings/modules/widget/logic/widget_config_controller.dart';
import '../settings/settings_screen.dart';
import 'theme/app_theme.dart';

/// Root application widget hosting the compact DEADclock floating widget.
class DeadClockApp extends StatefulWidget {
  const DeadClockApp({
    super.key,
    this.countdownController,
    this.appearanceController,
    this.startupBehaviorController,
    this.widgetConfigController,
    this.updateController,
  });

  final CountdownController? countdownController;
  final AppearanceController? appearanceController;
  final StartupBehaviorController? startupBehaviorController;
  final WidgetConfigController? widgetConfigController;
  final UpdateController? updateController;

  @override
  State<DeadClockApp> createState() => _DeadClockAppState();
}

class _DeadClockAppState extends State<DeadClockApp>
    with WidgetsBindingObserver {
  late final CountdownController _countdownController;
  late final bool _ownsCountdown;
  late final AppearanceController _appearanceController;
  late final bool _ownsAppearance;
  late final StartupBehaviorController _startupBehaviorController;
  late final bool _ownsStartupBehavior;
  late final WidgetConfigController _widgetConfigController;
  late final bool _ownsWidgetConfig;
  late final UpdateController _updateController;
  late final bool _ownsUpdate;

  @override
  void initState() {
    super.initState();
    _ownsCountdown = widget.countdownController == null;
    _countdownController = widget.countdownController ?? CountdownController();
    _ownsAppearance = widget.appearanceController == null;
    _appearanceController =
        widget.appearanceController ?? AppearanceController();
    _ownsStartupBehavior = widget.startupBehaviorController == null;
    _startupBehaviorController =
        widget.startupBehaviorController ?? StartupBehaviorController();
    _ownsWidgetConfig = widget.widgetConfigController == null;
    _widgetConfigController =
        widget.widgetConfigController ?? WidgetConfigController();
    _ownsUpdate = widget.updateController == null;
    _updateController = widget.updateController ?? UpdateController();

    WidgetsBinding.instance.addObserver(this);
    WindowChannel.listenForWindowUpdates(
      onThemeChanged: _appearanceController.setThemeMode,
      onCountdownConfigChanged: _countdownController.applyJsonConfig,
      onStartupBehaviorChanged: (raw) {
        _startupBehaviorController.applyJsonConfig(raw);
        unawaited(
          WindowChannel.applyStartupBehavior(
            _startupBehaviorController.config.toJson(),
          ),
        );
      },
      onWidgetConfigChanged: (raw, reposition) {
        _widgetConfigController.applyJsonConfig(raw);
        unawaited(
          WindowChannel.applyWidgetConfig(
            _widgetConfigController.config.toJson(),
            reposition: reposition,
          ),
        );
      },
      onWidgetPositionChanged: (x, y) {
        unawaited(_startupBehaviorController.saveWidgetPosition(x, y));
        unawaited(_widgetConfigController.saveWindowPosition(x, y));
      },
      onWidgetSizeChanged: (w, h) {
        unawaited(_widgetConfigController.saveWindowSize(w, h));
      },
      onPowerResume: _countdownController.recalculate,
    );

    unawaited(_countdownController.loadSavedConfig());
    unawaited(_initStartupAndWidget());
    unawaited(_updateController.initialize(triggerStartupCheck: true));
  }

  Future<void> _initStartupAndWidget() async {
    await _startupBehaviorController.loadSavedConfig();
    await _widgetConfigController.loadSavedConfig();

    final startupConfig = _startupBehaviorController.config;
    await WindowChannel.applyStartupBehavior(startupConfig.toJson());
    await WindowChannel.applyWidgetConfig(
      _widgetConfigController.config.toJson(),
    );

    final shouldOpenSettings = !startupConfig.startMinimized &&
        (startupConfig.launchMode == LaunchMode.settingsFirst ||
            (startupConfig.launchMode == LaunchMode.lastUsed &&
                startupConfig.lastUsedView == 'settings'));
    if (shouldOpenSettings) {
      await WindowChannel.openSettings(_appearanceController.themeMode);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _countdownController.recalculate();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_ownsCountdown) {
      _countdownController.dispose();
    }
    if (_ownsAppearance) {
      _appearanceController.dispose();
    }
    if (_ownsStartupBehavior) {
      _startupBehaviorController.dispose();
    }
    if (_ownsWidgetConfig) {
      _widgetConfigController.dispose();
    }
    if (_ownsUpdate) {
      _updateController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        _appearanceController,
        _widgetConfigController,
      ]),
      builder: (context, _) {
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _appearanceController.themeMode,
          home: Scaffold(
            body: ClockScreen(
              controller: _countdownController,
              widgetConfig: _widgetConfigController.config,
              onOpenSettings: () {
                unawaited(
                  _startupBehaviorController.updateConfig(
                    _startupBehaviorController.config.copyWith(
                      lastUsedView: 'settings',
                    ),
                  ),
                );
                WindowChannel.openSettings(_appearanceController.themeMode);
              },
            ),
          ),
        );
      },
    );
  }
}

/// Root application widget for the separate DEADclock Settings window.
class DeadClockSettingsApp extends StatefulWidget {
  const DeadClockSettingsApp({
    super.key,
    this.initialThemeMode = ThemeMode.light,
  });

  final ThemeMode initialThemeMode;

  @override
  State<DeadClockSettingsApp> createState() => _DeadClockSettingsAppState();
}

class _DeadClockSettingsAppState extends State<DeadClockSettingsApp>
    with WidgetsBindingObserver {
  late final CountdownController _countdownController;
  late final AppearanceController _appearanceController;
  late final StartupBehaviorController _startupBehaviorController;
  late final WidgetConfigController _widgetConfigController;
  late final UpdateController _updateController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _countdownController = CountdownController(autoStart: false);
    _countdownController.addListener(_syncCountdownToClock);
    unawaited(_countdownController.loadSavedConfig());

    _appearanceController = AppearanceController(
      initialThemeMode: widget.initialThemeMode,
    );
    _appearanceController.addListener(_syncThemeToClock);

    _startupBehaviorController = StartupBehaviorController();
    _startupBehaviorController.addListener(_syncStartupBehaviorToClock);
    unawaited(_startupBehaviorController.loadSavedConfig());

    _widgetConfigController = WidgetConfigController();
    _widgetConfigController.addListener(_syncWidgetConfigToClock);
    unawaited(_widgetConfigController.loadSavedConfig());

    _updateController = UpdateController();
    unawaited(_updateController.initialize());
  }

  void _syncThemeToClock() {
    WindowChannel.setThemeMode(_appearanceController.themeMode);
  }

  void _syncCountdownToClock() {
    WindowChannel.setCountdownConfig(
      jsonEncode(_countdownController.config.toJson()),
    );
  }

  void _syncStartupBehaviorToClock() {
    final config = _startupBehaviorController.config;
    WindowChannel.setStartupBehaviorConfig(jsonEncode(config.toJson()));
    unawaited(WindowChannel.applyStartupBehavior(config.toJson()));
  }

  void _syncWidgetConfigToClock() {
    final config = _widgetConfigController.config;
    WindowChannel.setWidgetConfig(
      jsonEncode(config.toJson()),
      reposition: _widgetConfigController.positionResetRequested,
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _countdownController.recalculate();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _countdownController.removeListener(_syncCountdownToClock);
    _countdownController.dispose();
    _appearanceController.removeListener(_syncThemeToClock);
    _appearanceController.dispose();
    _startupBehaviorController.removeListener(_syncStartupBehaviorToClock);
    _startupBehaviorController.dispose();
    _widgetConfigController.removeListener(_syncWidgetConfigToClock);
    _widgetConfigController.dispose();
    _updateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _appearanceController,
      builder: (context, _) {
        return MaterialApp(
          title: '${AppConstants.appName} — Settings',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _appearanceController.themeMode,
          home: SettingsScreen(
            countdownController: _countdownController,
            appearanceController: _appearanceController,
            startupBehaviorController: _startupBehaviorController,
            widgetConfigController: _widgetConfigController,
            updateController: _updateController,
          ),
        );
      },
    );
  }
}
