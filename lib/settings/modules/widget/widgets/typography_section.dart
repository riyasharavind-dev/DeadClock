import 'package:flutter/material.dart';

import '../logic/widget_config.dart';
import '../logic/widget_config_controller.dart';

/// Typography section: font family, sizes, weight, and number style.
class TypographySection extends StatelessWidget {
  const TypographySection({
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
            'Typography',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Font Family',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              DropdownButton<String>(
                value: WidgetConfig.availableFontFamilies
                        .contains(config.fontFamily)
                    ? config.fontFamily
                    : 'System Default',
                underline: const SizedBox.shrink(),
                items: WidgetConfig.availableFontFamilies
                    .map(
                      (family) => DropdownMenuItem<String>(
                        value: family,
                        child: Text(family),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    controller.updateConfig(config.copyWith(fontFamily: value));
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          _SliderRow(
            label: 'Font Size',
            valueLabel: '${config.numberFontSize.round()} px',
            value: config.numberFontSize,
            min: 12,
            max: 28,
            divisions: 16,
            onChanged: (v) {
              controller.updateConfig(
                config.copyWith(numberFontSize: v.roundToDouble()),
              );
            },
          ),
          const SizedBox(height: 8),
          Text(
            'Font Weight',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 6),
          SegmentedButton<WidgetFontWeightOption>(
            segments: const [
              ButtonSegment(
                value: WidgetFontWeightOption.regular,
                label: Text('Regular'),
              ),
              ButtonSegment(
                value: WidgetFontWeightOption.medium,
                label: Text('Medium'),
              ),
              ButtonSegment(
                value: WidgetFontWeightOption.semibold,
                label: Text('Semibold'),
              ),
              ButtonSegment(
                value: WidgetFontWeightOption.bold,
                label: Text('Bold'),
              ),
            ],
            selected: {config.numberFontWeight},
            onSelectionChanged: (selection) {
              controller.updateConfig(
                config.copyWith(numberFontWeight: selection.first),
              );
            },
          ),
          const SizedBox(height: 10),
          Text(
            'Number Font Style',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 6),
          SegmentedButton<WidgetNumberStyle>(
            segments: const [
              ButtonSegment(
                value: WidgetNumberStyle.tabular,
                label: Text('Tabular'),
              ),
              ButtonSegment(
                value: WidgetNumberStyle.normal,
                label: Text('Normal'),
              ),
              ButtonSegment(
                value: WidgetNumberStyle.italic,
                label: Text('Italic'),
              ),
            ],
            selected: {config.numberFontStyle},
            onSelectionChanged: (selection) {
              controller.updateConfig(
                config.copyWith(numberFontStyle: selection.first),
              );
            },
          ),
          const SizedBox(height: 10),
          _SliderRow(
            label: 'Unit Label Font Size',
            valueLabel: '${config.unitLabelFontSize.toStringAsFixed(1)} px',
            value: config.unitLabelFontSize,
            min: 7.0,
            max: 13.0,
            divisions: 12,
            onChanged: (v) {
              controller.updateConfig(
                config.copyWith(unitLabelFontSize: (v * 2).round() / 2.0),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  final String label;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            Text(
              valueLabel,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: divisions,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
