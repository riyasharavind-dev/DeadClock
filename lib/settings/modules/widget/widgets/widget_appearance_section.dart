import 'package:flutter/material.dart';

import '../logic/widget_config.dart';
import '../logic/widget_config_controller.dart';

/// Widget Appearance section: corner radius, border, and background style.
class WidgetAppearanceSection extends StatelessWidget {
  const WidgetAppearanceSection({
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
            'Widget Appearance',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Corner Radius',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              Text(
                '${config.cornerRadius.round()} px',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
          Slider(
            value: config.cornerRadius.clamp(0.0, 28.0),
            min: 0,
            max: 28,
            divisions: 28,
            onChanged: (v) {
              controller.updateConfig(
                config.copyWith(cornerRadius: v.roundToDouble()),
              );
            },
          ),
          SwitchListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Show border',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            value: config.showBorder,
            onChanged: (value) {
              controller.updateConfig(config.copyWith(showBorder: value));
            },
          ),
          if (config.showBorder) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Border Thickness',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                Text(
                  '${config.borderThickness.toStringAsFixed(1)} px',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
            Slider(
              value: config.borderThickness.clamp(0.5, 4.0),
              min: 0.5,
              max: 4.0,
              divisions: 7,
              onChanged: (v) {
                controller.updateConfig(
                  config.copyWith(borderThickness: (v * 2).round() / 2.0),
                );
              },
            ),
          ],
          const SizedBox(height: 6),
          Text(
            'Background Style',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 6),
          SegmentedButton<WidgetBackgroundStyle>(
            segments: const [
              ButtonSegment(
                value: WidgetBackgroundStyle.solid,
                label: Text('Solid'),
              ),
              ButtonSegment(
                value: WidgetBackgroundStyle.elevated,
                label: Text('Elevated'),
              ),
              ButtonSegment(
                value: WidgetBackgroundStyle.minimal,
                label: Text('Minimal'),
              ),
            ],
            selected: {config.backgroundStyle},
            onSelectionChanged: (selection) {
              controller.updateConfig(
                config.copyWith(backgroundStyle: selection.first),
              );
            },
          ),
        ],
      ),
    );
  }
}
