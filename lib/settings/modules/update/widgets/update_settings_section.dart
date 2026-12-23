import 'package:flutter/material.dart';

import '../logic/update_controller.dart';

/// Displays manual check button and automatic update preferences.
class UpdateSettingsSection extends StatelessWidget {
  const UpdateSettingsSection({
    super.key,
    required this.controller,
  });

  final UpdateController controller;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Update Settings',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              FilledButton.tonal(
                onPressed: controller.isBusy ? null : controller.checkForUpdates,
                child: Text(
                  controller.status == UpdateStatus.checking
                      ? 'Checking...'
                      : 'Check for Updates',
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Automatic update checking',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            subtitle: Text(
              'Periodically check GitHub Releases in the background',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
            value: controller.autoCheckEnabled,
            onChanged: controller.setAutoCheckEnabled,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Check for updates on startup',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            subtitle: Text(
              'Check for a new release when the application starts',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
            value: controller.checkOnStartup,
            onChanged: controller.setCheckOnStartup,
          ),
        ],
      ),
    );
  }
}
