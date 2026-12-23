import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/date_calculator.dart';
import '../../../../features/clock/logic/countdown_controller.dart';

/// Countdown Target section: Estimated Lifespan input and calculated end date.
class CountdownTargetSection extends StatefulWidget {
  const CountdownTargetSection({
    super.key,
    required this.controller,
  });

  final CountdownController controller;

  @override
  State<CountdownTargetSection> createState() => _CountdownTargetSectionState();
}

class _CountdownTargetSectionState extends State<CountdownTargetSection> {
  late final TextEditingController _lifespanController;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _lifespanController = TextEditingController(
      text: widget.controller.lifespanYears.toString(),
    );
  }

  @override
  void didUpdateWidget(covariant CountdownTargetSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    final controllerValue = widget.controller.lifespanYears.toString();
    if (_validationError == null &&
        _lifespanController.text != controllerValue) {
      _lifespanController.text = controllerValue;
    }
  }

  @override
  void dispose() {
    _lifespanController.dispose();
    super.dispose();
  }

  void _onChanged(String raw) {
    if (raw.trim().isEmpty) {
      setState(() {
        _validationError =
            'Enter a value between ${AppConstants.minLifespanYears} and ${AppConstants.maxLifespanYears}.';
      });
      return;
    }

    final parsed = int.tryParse(raw.trim());
    if (parsed == null ||
        parsed < AppConstants.minLifespanYears ||
        parsed > AppConstants.maxLifespanYears) {
      setState(() {
        _validationError =
            'Must be between ${AppConstants.minLifespanYears} and ${AppConstants.maxLifespanYears} years.';
      });
      return;
    }

    setState(() {
      _validationError = null;
    });
    widget.controller.updateLifespanYears(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final endDateText = DateCalculator.formatDateTime(
      widget.controller.targetDate,
      use24HourFormat: widget.controller.config.use24HourFormat,
    );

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
            'Countdown Target',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _lifespanController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: _onChanged,
            decoration: InputDecoration(
              labelText: 'Estimated Lifespan (Years)',
              hintText: '${AppConstants.defaultLifespanYears}',
              errorText: _validationError,
              border: const OutlineInputBorder(),
              isDense: true,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Estimated end date',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                ),
              ),
              Text(
                endDateText,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
