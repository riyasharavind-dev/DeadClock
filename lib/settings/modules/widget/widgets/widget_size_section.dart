import 'package:flutter/material.dart';

import '../logic/widget_config.dart';
import '../logic/widget_config_controller.dart';

/// Widget Size section: custom dimensions, manual resizing, and reset.
class WidgetSizeSection extends StatelessWidget {
  const WidgetSizeSection({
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
                  'Widget Size',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              TextButton(
                onPressed: controller.resetSize,
                child: const Text('Reset to Default'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Width (min ${WidgetConfig.minWidth.toInt()} px)',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              Text(
                '${config.width.round()} px',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
          Slider(
            value: config.width.clamp(WidgetConfig.minWidth, WidgetConfig.maxWidth),
            min: WidgetConfig.minWidth,
            max: WidgetConfig.maxWidth,
            divisions: 44,
            onChanged: (v) {
              controller.updateConfig(
                config.copyWith(width: (v / 10).round() * 10.0),
              );
            },
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Height (min ${WidgetConfig.minHeight.toInt()} px)',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              Text(
                '${config.height.round()} px',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
          Slider(
            value:
                config.height.clamp(WidgetConfig.minHeight, WidgetConfig.maxHeight),
            min: WidgetConfig.minHeight,
            max: WidgetConfig.maxHeight,
            divisions: 36,
            onChanged: (v) {
              controller.updateConfig(
                config.copyWith(height: (v / 5).round() * 5.0),
              );
            },
          ),
          SwitchListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Allow manual resizing',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            subtitle: Text(
              'Resize widget directly from its edges while enforcing minimum bounds',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
            value: config.allowManualResizing,
            onChanged: (value) {
              controller.updateConfig(
                config.copyWith(allowManualResizing: value),
              );
            },
          ),
        ],
      ),
    );
  }
}
