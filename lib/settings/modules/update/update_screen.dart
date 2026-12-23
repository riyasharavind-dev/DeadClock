import 'package:flutter/material.dart';

import 'logic/update_controller.dart';
import 'widgets/available_update_section.dart';
import 'widgets/update_history_section.dart';
import 'widgets/update_settings_section.dart';
import 'widgets/version_info_section.dart';

/// Update settings module screen backed by GitHub Releases.
class UpdateScreen extends StatelessWidget {
  const UpdateScreen({
    super.key,
    required this.controller,
  });

  final UpdateController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Update'),
      ),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              VersionInfoSection(controller: controller),
              const SizedBox(height: 12),
              UpdateSettingsSection(controller: controller),
              const SizedBox(height: 12),
              AvailableUpdateSection(controller: controller),
              if (controller.latestRelease != null &&
                  (controller.status == UpdateStatus.updateAvailable ||
                      controller.status == UpdateStatus.downloading ||
                      controller.status == UpdateStatus.installing ||
                      controller.status == UpdateStatus.manualInstallRequired))
                const SizedBox(height: 12),
              UpdateHistorySection(
                previousReleases: controller.previousReleases,
              ),
            ],
          );
        },
      ),
    );
  }
}
