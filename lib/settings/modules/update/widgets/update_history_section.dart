import 'package:flutter/material.dart';

import '../logic/github_release_service.dart';
import '../logic/version_utils.dart';

/// Displays previous GitHub Releases when available.
class UpdateHistorySection extends StatelessWidget {
  const UpdateHistorySection({
    super.key,
    required this.previousReleases,
  });

  final List<GitHubRelease> previousReleases;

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
            'Update History',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 8),
          if (previousReleases.isEmpty)
            Text(
              'No previous releases available.',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
            )
          else
            for (var i = 0; i < previousReleases.length; i++) ...[
              if (i > 0) const Divider(height: 16),
              _ReleaseHistoryRow(release: previousReleases[i]),
            ],
        ],
      ),
    );
  }
}

class _ReleaseHistoryRow extends StatelessWidget {
  const _ReleaseHistoryRow({required this.release});

  final GitHubRelease release;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final version = VersionUtils.stripBuildAndPrefix(release.tagName);
    final title = release.name.trim().isEmpty ? 'v$version' : release.name.trim();
    final date = _formatDate(release.publishedAt);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '$title (v$version)',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            Text(
              date,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
        if (release.body.trim().isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            release.body.trim(),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ],
    );
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return '';
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
