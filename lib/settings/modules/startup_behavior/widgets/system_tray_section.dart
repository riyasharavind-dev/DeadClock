import 'package:flutter/material.dart';

import '../logic/startup_behavior_controller.dart';

/// System Tray section: notification area icon visibility and tray actions.
class SystemTraySection extends StatelessWidget {
  const SystemTraySection({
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
            'System Tray',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 6),
          SwitchListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Show system tray icon',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            subtitle: Text(
              'Click the tray icon to restore the widget or open Settings. '
              'Right-click for Open Settings, Show / Hide Widget, and Exit DEADclock.',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
            value: config.showTrayIcon,
            onChanged: (value) {
              controller.updateConfig(config.copyWith(showTrayIcon: value));
            },
          ),
        ],
      ),
    );
  }
}
