import 'package:flutter/material.dart';

import '../../features/clock/logic/countdown_controller.dart';
import 'modules/appearance/appearance_screen.dart';
import 'modules/appearance/logic/appearance_controller.dart';
import 'modules/countdown/countdown_screen.dart';
import 'modules/startup_behavior/logic/startup_behavior_controller.dart';
import 'modules/startup_behavior/startup_behavior_screen.dart';
import 'modules/update/logic/update_controller.dart';
import 'modules/update/update_screen.dart';
import 'modules/widget/logic/widget_config_controller.dart';
import 'modules/widget/widget_settings_screen.dart';

/// Descriptor for an independent Settings module.
class SettingsModule {
  const SettingsModule({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.builder,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final WidgetBuilder builder;
}

/// Builds the ordered list of registered Settings modules.
class SettingsNavigation {
  const SettingsNavigation._();

  static List<SettingsModule> buildModules({
    required CountdownController countdownController,
    required AppearanceController appearanceController,
    required StartupBehaviorController startupBehaviorController,
    required WidgetConfigController widgetConfigController,
    required UpdateController updateController,
  }) {
    return [
      SettingsModule(
        id: 'countdown',
        title: 'Countdown',
        subtitle: 'Birth date, lifespan, display units, and format',
        icon: Icons.hourglass_empty_outlined,
        builder: (_) => CountdownScreen(controller: countdownController),
      ),
      SettingsModule(
        id: 'widget',
        title: 'Widget',
        subtitle: 'Typography, size, position, display, and style',
        icon: Icons.widgets_outlined,
        builder: (_) =>
            WidgetSettingsScreen(controller: widgetConfigController),
      ),
      SettingsModule(
        id: 'appearance',
        title: 'Appearance',
        subtitle: 'Light, Dark, or System theme',
        icon: Icons.palette_outlined,
        builder: (_) => AppearanceScreen(controller: appearanceController),
      ),
      SettingsModule(
        id: 'startup_behavior',
        title: 'Startup & Behavior',
        subtitle: 'Startup, tray, window behavior, and power options',
        icon: Icons.tune_outlined,
        builder: (_) =>
            StartupBehaviorScreen(controller: startupBehaviorController),
      ),
      SettingsModule(
        id: 'update',
        title: 'Update',
        subtitle: 'Check for GitHub releases and updates',
        icon: Icons.system_update_alt_outlined,
        builder: (_) => UpdateScreen(controller: updateController),
      ),
    ];
  }

  static Future<void> openModule(
    BuildContext context,
    SettingsModule module,
  ) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(builder: module.builder),
    );
  }
}
