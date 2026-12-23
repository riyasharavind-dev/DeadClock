import 'package:flutter/material.dart';

import '../../../../features/clock/logic/countdown_config.dart';
import '../../../../features/clock/logic/countdown_controller.dart';

/// Countdown Display section: independent toggles for all six countdown units.
class CountdownDisplaySection extends StatelessWidget {
  const CountdownDisplaySection({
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
            'Countdown Display',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            'Choose which units appear on the countdown widget.',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 6),
          _UnitToggle(
            label: 'Years',
            value: config.showYears,
            canDisable: config.visibleUnitCount > 1,
            onChanged: (v) => _update(config.copyWith(showYears: v)),
          ),
          _UnitToggle(
            label: 'Months',
            value: config.showMonths,
            canDisable: config.visibleUnitCount > 1,
            onChanged: (v) => _update(config.copyWith(showMonths: v)),
          ),
          _UnitToggle(
            label: 'Weeks',
            value: config.showWeeks,
            canDisable: config.visibleUnitCount > 1,
            onChanged: (v) => _update(config.copyWith(showWeeks: v)),
          ),
          _UnitToggle(
            label: 'Days',
            value: config.showDays,
            canDisable: config.visibleUnitCount > 1,
            onChanged: (v) => _update(config.copyWith(showDays: v)),
          ),
          _UnitToggle(
            label: 'Hours',
            value: config.showHours,
            canDisable: config.visibleUnitCount > 1,
            onChanged: (v) => _update(config.copyWith(showHours: v)),
          ),
        ],
      ),
    );
  }

  void _update(CountdownConfig next) {
    controller.updateConfig(next);
  }
}

class _UnitToggle extends StatelessWidget {
  const _UnitToggle({
    required this.label,
    required this.value,
    required this.canDisable,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final bool canDisable;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      title: Text(
        label,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      value: value,
      onChanged: (!value || canDisable) ? onChanged : null,
    );
  }
}
