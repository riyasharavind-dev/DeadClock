import 'package:flutter/material.dart';

import '../logic/startup_behavior_controller.dart';

/// Application Behavior section: single-instance enforcement and state isolation.
class ApplicationBehaviorSection extends StatelessWidget {
  const ApplicationBehaviorSection({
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
            'Application Behavior',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 6),
          SwitchListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Single instance',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            subtitle: Text(
              'Prevent multiple DEADclock instances and duplicate tray icons',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
            value: config.singleInstance,
            onChanged: (value) {
              controller.updateConfig(config.copyWith(singleInstance: value));
            },
          ),
          const SizedBox(height: 4),
          Text(
            'Countdown state runs independently of the Settings window. '
            'Closing Settings never stops or resets the desktop widget.',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}
