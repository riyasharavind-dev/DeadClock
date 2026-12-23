import 'package:flutter/material.dart';

import '../logic/startup_behavior_config.dart';
import '../logic/startup_behavior_controller.dart';

/// Startup section: Windows login launch, start minimized, and launch mode.
class StartupSection extends StatelessWidget {
  const StartupSection({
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
            'Startup',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 6),
          SwitchListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Launch at Windows startup',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            subtitle: Text(
              'Launch automatically after Windows login',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
            value: config.launchAtStartup,
            onChanged: controller.setLaunchAtStartup,
          ),
          if (controller.startupError != null) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                controller.startupError!,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: colorScheme.error,
                    ),
              ),
            ),
          ],
          SwitchListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Start minimized',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            subtitle: Text(
              'Start in the background without showing the widget immediately',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
            value: config.startMinimized,
            onChanged: (value) {
              controller.updateConfig(config.copyWith(startMinimized: value));
            },
          ),
          const SizedBox(height: 8),
          Text(
            'Launch Mode',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 6),
          SegmentedButton<LaunchMode>(
            segments: const [
              ButtonSegment<LaunchMode>(
                value: LaunchMode.desktopWidget,
                label: Text('Desktop Widget'),
              ),
              ButtonSegment<LaunchMode>(
                value: LaunchMode.settingsFirst,
                label: Text('Settings First'),
              ),
              ButtonSegment<LaunchMode>(
                value: LaunchMode.lastUsed,
                label: Text('Last Used'),
              ),
            ],
            selected: {config.launchMode},
            onSelectionChanged: (selection) {
              controller.updateConfig(
                config.copyWith(launchMode: selection.first),
              );
            },
          ),
        ],
      ),
    );
  }
}
