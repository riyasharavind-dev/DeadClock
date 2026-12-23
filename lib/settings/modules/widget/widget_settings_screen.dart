import 'package:flutter/material.dart';

import 'logic/widget_config_controller.dart';
import 'widgets/typography_section.dart';
import 'widgets/widget_appearance_section.dart';
import 'widgets/widget_display_section.dart';
import 'widgets/widget_position_section.dart';
import 'widgets/widget_size_section.dart';

/// Widget customization settings module screen.
class WidgetSettingsScreen extends StatelessWidget {
  const WidgetSettingsScreen({
    super.key,
    required this.controller,
  });

  final WidgetConfigController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Widget'),
      ),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TypographySection(controller: controller),
              const SizedBox(height: 12),
              WidgetSizeSection(controller: controller),
              const SizedBox(height: 12),
              WidgetPositionSection(controller: controller),
              const SizedBox(height: 12),
              WidgetDisplaySection(controller: controller),
              const SizedBox(height: 12),
              WidgetAppearanceSection(controller: controller),
            ],
          );
        },
      ),
    );
  }
}
