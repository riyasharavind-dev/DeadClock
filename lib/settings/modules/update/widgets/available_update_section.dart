import 'package:flutter/material.dart';

import '../logic/update_controller.dart';
import '../logic/version_utils.dart';

/// Displays details, download progress, and install action for a newer release.
class AvailableUpdateSection extends StatelessWidget {
  const AvailableUpdateSection({
    super.key,
    required this.controller,
  });

  final UpdateController controller;

  @override
  Widget build(BuildContext context) {
    final release = controller.latestRelease;
    final showSection = release != null &&
        (controller.status == UpdateStatus.updateAvailable ||
            controller.status == UpdateStatus.downloading ||
            controller.status == UpdateStatus.installing ||
            controller.status == UpdateStatus.manualInstallRequired);

    if (!showSection) {
      return const SizedBox.shrink();
    }

    final colorScheme = Theme.of(context).colorScheme;
    final versionText = VersionUtils.stripBuildAndPrefix(release.tagName);
    final publishedText = _formatDate(release.publishedAt);
    final notesText = release.body.trim().isEmpty
        ? 'No release notes provided.'
        : release.body.trim();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colorScheme.primary),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Available Update — v$versionText',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Released: $publishedText',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              FilledButton(
                onPressed: controller.isBusy || controller.selectedAsset == null
                    ? null
                    : controller.downloadAndInstallUpdate,
                child: const Text('Update Now'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            notesText,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
          ),
          if (controller.status == UpdateStatus.downloading ||
              controller.status == UpdateStatus.installing) ...[
            const SizedBox(height: 12),
            LinearProgressIndicator(value: controller.downloadProgress),
            const SizedBox(height: 6),
            Text(
              _progressLabel(controller),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
          if (controller.statusMessage != null &&
              controller.status != UpdateStatus.downloading) ...[
            const SizedBox(height: 10),
            Text(
              controller.statusMessage!,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ],
      ),
    );
  }

  String _progressLabel(UpdateController controller) {
    final receivedMb = (controller.downloadedBytes / (1024 * 1024)).toStringAsFixed(1);
    if (controller.totalBytes > 0) {
      final totalMb = (controller.totalBytes / (1024 * 1024)).toStringAsFixed(1);
      final pct = ((controller.downloadProgress ?? 0) * 100).round();
      return '${controller.statusMessage ?? 'Downloading...'} ($pct% · $receivedMb / $totalMb MB)';
    }
    return '${controller.statusMessage ?? 'Downloading...'} ($receivedMb MB)';
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return 'Unknown date';
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
