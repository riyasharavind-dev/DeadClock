import 'package:flutter/material.dart';

import '../../../core/utils/date_calculator.dart';
import '../../../settings/modules/widget/logic/widget_config.dart';
import '../logic/countdown_config.dart';

/// Displays the configured countdown units (Years, Months, Weeks, Days, Hours)
/// distributed evenly across the widget width.
class CountdownDisplay extends StatelessWidget {
  const CountdownDisplay({
    super.key,
    required this.breakdown,
    required this.config,
    this.widgetConfig = const WidgetConfig(),
  });

  final CountdownBreakdown breakdown;
  final CountdownConfig config;
  final WidgetConfig widgetConfig;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final dividerColor = Theme.of(context).dividerColor;

    final units = <({int value, String label, IconData icon})>[
      if (config.showYears)
        (
          value: breakdown.years,
          label: 'YEARS',
          icon: Icons.calendar_today_outlined,
        ),
      if (config.showMonths)
        (
          value: breakdown.months,
          label: 'MONTHS',
          icon: Icons.date_range_outlined,
        ),
      if (config.showWeeks)
        (
          value: breakdown.weeks,
          label: 'WEEKS',
          icon: Icons.view_week_outlined,
        ),
      if (config.showDays)
        (
          value: breakdown.days,
          label: 'DAYS',
          icon: Icons.today_outlined,
        ),
      if (config.showHours)
        (
          value: breakdown.hours,
          label: 'HOURS',
          icon: Icons.schedule_outlined,
        ),
    ];

    final effectiveUnits = units.isEmpty
        ? [
            (
              value: breakdown.days,
              label: 'DAYS',
              icon: Icons.today_outlined,
            ),
          ]
        : units;

    return Row(
      children: [
        for (var i = 0; i < effectiveUnits.length; i++) ...[
          if (i > 0)
            Container(
              width: 1,
              height: 30,
              color: dividerColor,
            ),
          Expanded(
            child: _UnitColumn(
              value: effectiveUnits[i].value,
              label: effectiveUnits[i].label,
              icon: effectiveUnits[i].icon,
              zeroPad: config.zeroPadNumbers,
              widgetConfig: widgetConfig,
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
    required this.icon,
    required this.zeroPad,
    required this.widgetConfig,
    required this.valueColor,
    required this.labelColor,
  });

  final int value;
  final String label;
  final IconData icon;
  final bool zeroPad;
  final WidgetConfig widgetConfig;
  final Color valueColor;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    final formatted = DateCalculator.formatUnitValue(value, zeroPad: zeroPad);
    final crossAxis = switch (widgetConfig.numberAlignment) {
      WidgetTextAlignment.left => CrossAxisAlignment.start,
      WidgetTextAlignment.center => CrossAxisAlignment.center,
      WidgetTextAlignment.right => CrossAxisAlignment.end,
    };
    final textAlign = switch (widgetConfig.numberAlignment) {
      WidgetTextAlignment.left => TextAlign.left,
      WidgetTextAlignment.center => TextAlign.center,
      WidgetTextAlignment.right => TextAlign.right,
    };
    final fontFeatures = widgetConfig.numberFontStyle == WidgetNumberStyle.tabular
        ? const [FontFeature.tabularFigures()]
        : null;
    final fontStyle = widgetConfig.numberFontStyle == WidgetNumberStyle.italic
        ? FontStyle.italic
        : FontStyle.normal;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: crossAxis,
        children: [
          Text(
            formatted,
            maxLines: 1,
            softWrap: false,
            style: TextStyle(
              color: valueColor,
              fontFamily: widgetConfig.resolvedFontFamily,
              fontSize: widgetConfig.numberFontSize,
              fontWeight: widgetConfig.resolvedFontWeight,
              fontStyle: fontStyle,
              height: 1.15,
              fontFeatures: fontFeatures,
            ),
            textAlign: textAlign,
          ),
          if (widgetConfig.showUnitLabels || widgetConfig.showUnitIcons) ...[
            const SizedBox(height: 5),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widgetConfig.showUnitIcons) ...[
                  Icon(
                    icon,
                    size: widgetConfig.unitLabelFontSize + 2,
                    color: labelColor,
                  ),
                  if (widgetConfig.showUnitLabels) const SizedBox(width: 3),
                ],
                if (widgetConfig.showUnitLabels)
                  Text(
                    label,
                    style: TextStyle(
                      color: labelColor,
                      fontFamily: widgetConfig.resolvedFontFamily,
                      fontSize: widgetConfig.unitLabelFontSize,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.9,
                    ),
                    textAlign: textAlign,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
