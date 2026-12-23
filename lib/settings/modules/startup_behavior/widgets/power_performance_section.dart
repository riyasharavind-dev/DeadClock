import 'package:flutter/material.dart';

import '../logic/startup_behavior_controller.dart';

/// Power & Performance section: low resource mode and sleep/wake accuracy.
class PowerPerformanceSection extends StatelessWidget {
  const PowerPerformanceSection({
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
            'Power & Performance',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 6),
          SwitchListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Low Resource Usage Mode',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            subtitle: Text(
              'Reduce non-essential animations while keeping countdown updates accurate',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
            value: config.lowResourceMode,
            onChanged: (value) {
              controller.updateConfig(config.copyWith(lowResourceMode: value));
            },
          ),
          const SizedBox(height: 4),
          Text(
            'The countdown recalculates immediately on device wake using the '
            'absolute target timestamp, accounting for all elapsed sleep or shutdown time.',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}
