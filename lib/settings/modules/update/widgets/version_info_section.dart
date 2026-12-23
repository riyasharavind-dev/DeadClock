import 'package:flutter/material.dart';

import '../logic/update_controller.dart';

/// Displays installed version, latest available version, status, and last check time.
class VersionInfoSection extends StatelessWidget {
  const VersionInfoSection({
    super.key,
    required this.controller,
  });

  final UpdateController controller;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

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
            'Version Information',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 10),
          _InfoRow(
            label: 'Current installed version',
            value: controller.installedVersion,
          ),
          const SizedBox(height: 6),
          _InfoRow(
            label: 'Latest available version',
            value: controller.latestVersionDisplay,
          ),
          const SizedBox(height: 6),
          _InfoRow(
            label: 'Update status',
            value: controller.statusLabel,
          ),
          const SizedBox(height: 6),
          _InfoRow(
            label: 'Last checked',
            value: _formatTimestamp(controller.lastCheckedAt),
          ),
          if (controller.statusMessage != null &&
              (controller.status == UpdateStatus.noReleases ||
                  controller.status == UpdateStatus.error)) ...[
            const SizedBox(height: 10),
            Text(
              controller.statusMessage!,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: controller.status == UpdateStatus.error
                        ? colorScheme.error
                        : colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatTimestamp(DateTime? dt) {
    if (dt == null) return 'Never';
    final local = dt.toLocal();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$y-$m-$d $hh:$mm';
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}
