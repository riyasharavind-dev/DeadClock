import 'package:flutter/material.dart';

import '../logic/widget_config.dart';
import '../logic/widget_config_controller.dart';

/// Widget Position section: memory, alignment presets, and position reset.
class WidgetPositionSection extends StatelessWidget {
  const WidgetPositionSection({
    super.key,
    required this.controller,
  });

  final WidgetConfigController controller;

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
          Row(
            children: [
              Expanded(
                child: Text(
                  'Widget Position',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              TextButton(
                onPressed: controller.resetPosition,
                child: const Text('Reset Position'),
              ),
            ],
          ),
          SwitchListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Remember last position',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            subtitle: Text(
              'Restore saved widget coordinates when DEADclock launches',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
            value: config.rememberPosition,
            onChanged: (value) {
              controller.updateConfig(config.copyWith(rememberPosition: value));
            },
          ),
          const SizedBox(height: 8),
          Text(
            'Horizontal Alignment',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 6),
          SegmentedButton<WidgetHorizontalAlignment>(
            segments: const [
              ButtonSegment(
                value: WidgetHorizontalAlignment.left,
                label: Text('Left'),
              ),
              ButtonSegment(
                value: WidgetHorizontalAlignment.center,
                label: Text('Center'),
              ),
              ButtonSegment(
                value: WidgetHorizontalAlignment.right,
                label: Text('Right'),
              ),
            ],
            selected: {config.horizontalAlignment},
            onSelectionChanged: (selection) {
              controller.updateConfig(
                config.copyWith(
                  horizontalAlignment: selection.first,
                  clearSavedPosition: true,
                ),
                reposition: true,
              );
            },
          ),
          const SizedBox(height: 10),
          Text(
            'Vertical Alignment',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 6),
          SegmentedButton<WidgetVerticalAlignment>(
            segments: const [
              ButtonSegment(
                value: WidgetVerticalAlignment.top,
                label: Text('Top'),
              ),
              ButtonSegment(
                value: WidgetVerticalAlignment.center,
                label: Text('Center'),
              ),
              ButtonSegment(
                value: WidgetVerticalAlignment.bottom,
                label: Text('Bottom'),
              ),
            ],
            selected: {config.verticalAlignment},
            onSelectionChanged: (selection) {
              controller.updateConfig(
                config.copyWith(
                  verticalAlignment: selection.first,
                  clearSavedPosition: true,
                ),
                reposition: true,
              );
            },
          ),
        ],
      ),
    );
  }
}
