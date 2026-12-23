import 'package:flutter/material.dart';

import '../features/clock/logic/countdown_controller.dart';
import 'modules/appearance/logic/appearance_controller.dart';
import 'modules/startup_behavior/logic/startup_behavior_controller.dart';
import 'modules/update/logic/update_controller.dart';
import 'modules/widget/logic/widget_config_controller.dart';
import 'settings_navigation.dart';

/// Top-level Settings container displaying registered modules in order.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.countdownController,
    required this.appearanceController,
    required this.startupBehaviorController,
    required this.widgetConfigController,
    required this.updateController,
  });

  final CountdownController countdownController;
  final AppearanceController appearanceController;
  final StartupBehaviorController startupBehaviorController;
  final WidgetConfigController widgetConfigController;
  final UpdateController updateController;

  @override
  Widget build(BuildContext context) {
    final modules = SettingsNavigation.buildModules(
      countdownController: countdownController,
      appearanceController: appearanceController,
      startupBehaviorController: startupBehaviorController,
      widgetConfigController: widgetConfigController,
      updateController: updateController,
    );
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: modules.length,
        separatorBuilder: (context, index) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final module = modules[index];
          return InkWell(
            onTap: () => SettingsNavigation.openModule(context, module),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: colorScheme.outlineVariant),
              ),
              child: Row(
                children: [
                  Icon(module.icon, size: 22),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          module.title,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          module.subtitle,
                          style:
                              Theme.of(context).textTheme.labelMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
