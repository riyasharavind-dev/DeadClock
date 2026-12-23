import 'package:flutter/material.dart';

import 'logic/startup_behavior_controller.dart';
import 'widgets/application_behavior_section.dart';
import 'widgets/power_performance_section.dart';
import 'widgets/startup_section.dart';
import 'widgets/system_tray_section.dart';
import 'widgets/window_behavior_section.dart';

/// Startup & Behavior settings module screen.
class StartupBehaviorScreen extends StatelessWidget {
  const StartupBehaviorScreen({
    super.key,
    required this.controller,
  });

  final StartupBehaviorController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Startup & Behavior'),
      ),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              StartupSection(controller: controller),
              const SizedBox(height: 12),
              WindowBehaviorSection(controller: controller),
              const SizedBox(height: 12),
              SystemTraySection(controller: controller),
              const SizedBox(height: 12),
              ApplicationBehaviorSection(controller: controller),
              const SizedBox(height: 12),
              PowerPerformanceSection(controller: controller),
            ],
          );
        },
      ),
    );
  }
}
