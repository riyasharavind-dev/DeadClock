import 'package:flutter/material.dart';

import 'modules/appearance/appearance_screen.dart';
import 'modules/appearance/logic/appearance_controller.dart';
import 'modules/update/logic/update_controller.dart';
import 'modules/update/update_screen.dart';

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
    required AppearanceController appearanceController,
    required UpdateController updateController,
  }) {
    return [
      SettingsModule(
        id: 'appearance',
        title: 'Appearance',
        subtitle: 'Light, Dark, or System theme',
        icon: Icons.palette_outlined,
        builder: (_) => AppearanceScreen(controller: appearanceController),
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
