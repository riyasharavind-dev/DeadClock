import 'dart:io';

import 'package:flutter/services.dart';

/// Utilities for reading the installed version from pubspec.yaml and comparing
/// semantic versions against GitHub release tags.
class VersionUtils {
  const VersionUtils._();

  static final RegExp _pubspecVersionPattern =
      RegExp(r'^version:\s*([^\s#]+)', multiLine: true);

  /// Loads the application version string from `pubspec.yaml`.
  ///
  /// Returns the raw `version` value (e.g. `1.0.0+1`) or `null` if unavailable.
  static Future<String?> loadInstalledVersionRaw() async {
    String? content;
    try {
      content = await rootBundle.loadString('pubspec.yaml');
    } catch (_) {
      final file = File('pubspec.yaml');
      if (await file.exists()) {
        content = await file.readAsString();
      }
    }
    if (content == null) return null;

    final match = _pubspecVersionPattern.firstMatch(content);
    return match?.group(1)?.trim();
  }

  /// Strips build metadata (`+...`) and leading `v`/`V` for display or parsing.
  static String stripBuildAndPrefix(String version) {
    var clean = version.trim();
    if (clean.startsWith('v') || clean.startsWith('V')) {
      clean = clean.substring(1);
    }
    final plusIndex = clean.indexOf('+');
    if (plusIndex != -1) {
      clean = clean.substring(0, plusIndex);
    }
    return clean;
  }

  /// Compares two version strings (e.g. `1.0.0` vs `v1.1.0`).
  ///
  /// Returns `> 0` if [a] is newer than [b], `< 0` if older, `0` if equal.
  static int compareVersions(String a, String b) {
    final parsedA = _ParsedVersion.parse(a);
    final parsedB = _ParsedVersion.parse(b);

    final maxCore = parsedA.core.length > parsedB.core.length
        ? parsedA.core.length
        : parsedB.core.length;

    for (var i = 0; i < maxCore; i++) {
      final partA = i < parsedA.core.length ? parsedA.core[i] : 0;
      final partB = i < parsedB.core.length ? parsedB.core[i] : 0;
      if (partA != partB) {
        return partA.compareTo(partB);
      }
    }

    // A release without pre-release tag is newer than one with a pre-release tag.
    if (parsedA.preRelease == null && parsedB.preRelease != null) return 1;
    if (parsedA.preRelease != null && parsedB.preRelease == null) return -1;
    if (parsedA.preRelease != null && parsedB.preRelease != null) {
      return parsedA.preRelease!.compareTo(parsedB.preRelease!);
    }

    return 0;
  }
}

class _ParsedVersion {
  const _ParsedVersion({required this.core, this.preRelease});

  final List<int> core;
  final String? preRelease;

  factory _ParsedVersion.parse(String raw) {
    final cleaned = VersionUtils.stripBuildAndPrefix(raw);
    final dashIndex = cleaned.indexOf('-');
    final corePart = dashIndex == -1 ? cleaned : cleaned.substring(0, dashIndex);
    final preRelease =
        dashIndex == -1 ? null : cleaned.substring(dashIndex + 1);

    final segments = corePart
        .split('.')
        .map((segment) => int.tryParse(segment.trim()) ?? 0)
        .toList();

    return _ParsedVersion(core: segments, preRelease: preRelease);
  }
}
