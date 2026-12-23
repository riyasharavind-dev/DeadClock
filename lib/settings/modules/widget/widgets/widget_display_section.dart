import 'package:flutter/material.dart';

import '../logic/widget_config.dart';
import '../logic/widget_config_controller.dart';

/// Widget Display section: title, unit labels, unit icons, and number alignment.
class WidgetDisplaySection extends StatelessWidget {
  const WidgetDisplaySection({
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
          Text(
            'Widget Display',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 6),
          SwitchListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Show title',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            value: config.showTitle,
            onChanged: (value) {
              controller.updateConfig(config.copyWith(showTitle: value));
            },
          ),
          SwitchListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Show unit labels',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            value: config.showUnitLabels,
            onChanged: (value) {
              controller.updateConfig(config.copyWith(showUnitLabels: value));
            },
          ),
          SwitchListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Show unit icons',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            value: config.showUnitIcons,
            onChanged: (value) {
              controller.updateConfig(config.copyWith(showUnitIcons: value));
            },
          ),
          const SizedBox(height: 8),
          Text(
            'Number Alignment',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 6),
          SegmentedButton<WidgetTextAlignment>(
            segments: const [
              ButtonSegment(
                value: WidgetTextAlignment.left,
                label: Text('Left'),
              ),
              ButtonSegment(
                value: WidgetTextAlignment.center,
                label: Text('Center'),
              ),
              ButtonSegment(
                value: WidgetTextAlignment.right,
                label: Text('Right'),
              ),
            ],
            selected: {config.numberAlignment},
            onSelectionChanged: (selection) {
              controller.updateConfig(
                config.copyWith(numberAlignment: selection.first),
              );
            },
          ),
        ],
      ),
    );
  }
}
