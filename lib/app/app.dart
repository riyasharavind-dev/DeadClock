import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/window_channel.dart';
import '../features/clock/logic/countdown_controller.dart';
import '../features/clock/screens/clock_screen.dart';
import '../settings/modules/appearance/logic/appearance_controller.dart';
import '../settings/settings_screen.dart';
import 'theme/app_theme.dart';

/// Root application widget hosting the compact DEADclock floating widget.
class DeadClockApp extends StatefulWidget {
  const DeadClockApp({
    super.key,
    this.countdownController,
    this.appearanceController,
  });

  final CountdownController? countdownController;
  final AppearanceController? appearanceController;

  @override
  State<DeadClockApp> createState() => _DeadClockAppState();
}

class _DeadClockAppState extends State<DeadClockApp> {
  late final CountdownController _countdownController;
  late final bool _ownsCountdown;
  late final AppearanceController _appearanceController;
  late final bool _ownsAppearance;

  @override
  void initState() {
    super.initState();
    _ownsCountdown = widget.countdownController == null;
    _countdownController = widget.countdownController ?? CountdownController();
    _ownsAppearance = widget.appearanceController == null;
    _appearanceController =
        widget.appearanceController ?? AppearanceController();

    WindowChannel.listenForThemeChanges(_appearanceController.setThemeMode);
  }

  @override
  void dispose() {
    if (_ownsCountdown) {
      _countdownController.dispose();
    }
    if (_ownsAppearance) {
      _appearanceController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _appearanceController,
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
              onOpenSettings: () =>
                  WindowChannel.openSettings(_appearanceController.themeMode),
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

class _DeadClockSettingsAppState extends State<DeadClockSettingsApp> {
  late final AppearanceController _appearanceController;

  @override
  void initState() {
    super.initState();
    _appearanceController = AppearanceController(
      initialThemeMode: widget.initialThemeMode,
    );
    _appearanceController.addListener(_syncThemeToClock);
  }

  void _syncThemeToClock() {
    WindowChannel.setThemeMode(_appearanceController.themeMode);
  }

  @override
  void dispose() {
    _appearanceController.removeListener(_syncThemeToClock);
    _appearanceController.dispose();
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
            appearanceController: _appearanceController,
          ),
        );
      },
    );
  }
}
