import 'package:flutter/material.dart';

import '../../../features/clock/logic/countdown_controller.dart';
import 'widgets/countdown_display_section.dart';
import 'widgets/countdown_target_section.dart';
import 'widgets/data_management_section.dart';
import 'widgets/starting_point_section.dart';
import 'widgets/time_format_section.dart';

/// Countdown configuration module screen.
class CountdownScreen extends StatelessWidget {
  const CountdownScreen({
    super.key,
    required this.controller,
  });

  final CountdownController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Countdown'),
      ),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              StartingPointSection(controller: controller),
              const SizedBox(height: 12),
              CountdownTargetSection(controller: controller),
              const SizedBox(height: 12),
              CountdownDisplaySection(controller: controller),
              const SizedBox(height: 12),
              TimeFormatSection(controller: controller),
              const SizedBox(height: 12),
              DataManagementSection(controller: controller),
            ],
          );
        },
      ),
    );
  }
}
