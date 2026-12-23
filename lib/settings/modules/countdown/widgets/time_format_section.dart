import 'package:flutter/material.dart';

import '../../../../features/clock/logic/countdown_controller.dart';

/// Time Format section: 12-hour / 24-hour format and number formatting options.
class TimeFormatSection extends StatelessWidget {
  const TimeFormatSection({
    super.key,
    required this.controller,
  });

  final CountdownController controller;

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
            'Time Format',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Clock format',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment<bool>(
                    value: false,
                    label: Text('12-hour'),
                  ),
                  ButtonSegment<bool>(
                    value: true,
                    label: Text('24-hour'),
                  ),
                ],
                selected: {config.use24HourFormat},
                onSelectionChanged: (selection) {
                  controller.updateConfig(
                    config.copyWith(use24HourFormat: selection.first),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 6),
          SwitchListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Zero-pad numbers',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            subtitle: Text(
              'Display two-digit values (e.g. 05 instead of 5)',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
            value: config.zeroPadNumbers,
            onChanged: (value) {
              controller.updateConfig(
                config.copyWith(zeroPadNumbers: value),
              );
            },
          ),
        ],
      ),
    );
  }
}
