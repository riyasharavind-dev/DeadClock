import 'package:flutter/material.dart';

import '../logic/startup_behavior_controller.dart';

/// Window Behavior section: close/minimize to tray and widget position memory.
class WindowBehaviorSection extends StatelessWidget {
  const WindowBehaviorSection({
    super.key,
    required this.controller,
  });

  final StartupBehaviorController controller;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final config = controller.config;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Window Behavior',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 6),
          SwitchListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Close to system tray',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            subtitle: Text(
              'Close button hides Settings to the system tray instead of closing it',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
            value: config.closeToTray,
            onChanged: (value) {
              controller.updateConfig(config.copyWith(closeToTray: value));
            },
          ),
          SwitchListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Minimize to system tray',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            subtitle: Text(
              'Minimize button keeps the window running in the background',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
            value: config.minimizeToTray,
            onChanged: (value) {
              controller.updateConfig(config.copyWith(minimizeToTray: value));
            },
          ),
          SwitchListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Remember widget position',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            subtitle: Text(
              'Save and restore the last desktop widget position on launch',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
            value: config.rememberWidgetPosition,
            onChanged: (value) {
              controller.updateConfig(
                config.copyWith(rememberWidgetPosition: value),
              );
            },
          ),
        ],
      ),
    );
  }
}
