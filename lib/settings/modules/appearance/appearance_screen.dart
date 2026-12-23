import 'package:flutter/material.dart';

import 'logic/appearance_controller.dart';
import 'widgets/theme_option_tile.dart';

/// Appearance settings module allowing Light, Dark, or System theme selection.
class AppearanceScreen extends StatelessWidget {
  const AppearanceScreen({
    super.key,
    required this.controller,
  });

  final AppearanceController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Appearance'),
      ),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final current = controller.themeMode;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ThemeOptionTile(
                title: 'Light',
                subtitle: 'Clean solid light theme',
                selected: current == ThemeMode.light,
                onTap: () => controller.setThemeMode(ThemeMode.light),
              ),
              const SizedBox(height: 10),
              ThemeOptionTile(
                title: 'Dark',
                subtitle: 'Solid dark charcoal theme',
                selected: current == ThemeMode.dark,
                onTap: () => controller.setThemeMode(ThemeMode.dark),
              ),
              const SizedBox(height: 10),
              ThemeOptionTile(
                title: 'System',
                subtitle: 'Follow the operating system theme',
                selected: current == ThemeMode.system,
                onTap: () => controller.setThemeMode(ThemeMode.system),
              ),
            ],
          );
        },
      ),
    );
  }
}
