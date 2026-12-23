import 'package:flutter/material.dart';

import '../../../core/utils/date_calculator.dart';

/// Displays the six-unit countdown row (YEARS, MONTHS, DAYS, HOURS, MINUTES, SECONDS).
class CountdownDisplay extends StatelessWidget {
  const CountdownDisplay({
    super.key,
    required this.breakdown,
  });

  final CountdownBreakdown breakdown;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final dividerColor = Theme.of(context).dividerColor;

    final units = [
      (value: breakdown.years, label: 'YEARS'),
      (value: breakdown.months, label: 'MONTHS'),
      (value: breakdown.days, label: 'DAYS'),
      (value: breakdown.hours, label: 'HOURS'),
      (value: breakdown.minutes, label: 'MINUTES'),
      (value: breakdown.seconds, label: 'SECONDS'),
    ];

    return Row(
      children: [
        for (var i = 0; i < units.length; i++) ...[
          if (i > 0)
            Container(
              width: 1,
              height: 28,
              color: dividerColor,
            ),
          Expanded(
            child: _UnitColumn(
              value: units[i].value,
              label: units[i].label,
              valueColor: colorScheme.onSurface,
              labelColor: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

class _UnitColumn extends StatelessWidget {
  const _UnitColumn({
    required this.value,
    required this.label,
    required this.valueColor,
    required this.labelColor,
  });

  final int value;
  final String label;
  final Color valueColor;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    final formatted = value.toString().padLeft(2, '0');

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          formatted,
          style: TextStyle(
            color: valueColor,
            fontSize: 23,
            fontWeight: FontWeight.w500,
            height: 1.05,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: labelColor,
            fontSize: 8.5,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.8,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
