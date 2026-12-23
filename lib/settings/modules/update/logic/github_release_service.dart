import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// Represents a downloadable file attached to a GitHub Release.
class GitHubReleaseAsset {
  const GitHubReleaseAsset({
    required this.name,
    required this.downloadUrl,
    required this.size,
    required this.contentType,
  });

  final String name;
  final String downloadUrl;
  final int size;
  final String contentType;

  factory GitHubReleaseAsset.fromJson(Map<String, dynamic> json) {
    return GitHubReleaseAsset(
      name: (json['name'] as String?) ?? '',
      downloadUrl: (json['browser_download_url'] as String?) ?? '',
      size: (json['size'] as num?)?.toInt() ?? 0,
      contentType: (json['content_type'] as String?) ?? '',
    );
  }
}

/// Represents a published GitHub Release.
class GitHubRelease {
  const GitHubRelease({
    required this.tagName,
    required this.name,
    required this.body,
    required this.publishedAt,
    required this.htmlUrl,
    required this.assets,
    required this.isPrerelease,
    required this.isDraft,
  });

  final String tagName;
  final String name;
  final String body;
  final DateTime? publishedAt;
  final String htmlUrl;
  final List<GitHubReleaseAsset> assets;
  final bool isPrerelease;
  final bool isDraft;

  factory GitHubRelease.fromJson(Map<String, dynamic> json) {
    final rawAssets = (json['assets'] as List<dynamic>?) ?? const [];
    final assets = rawAssets
        .whereType<Map<String, dynamic>>()
        .map(GitHubReleaseAsset.fromJson)
        .where((asset) => asset.name.isNotEmpty && asset.downloadUrl.isNotEmpty)
        .toList();

    final rawPublished = json['published_at'] as String?;

    return GitHubRelease(
      tagName: (json['tag_name'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      body: (json['body'] as String?) ?? '',
      publishedAt:
          rawPublished != null ? DateTime.tryParse(rawPublished)?.toLocal() : null,
      htmlUrl: (json['html_url'] as String?) ?? '',
      assets: assets,
      isPrerelease: (json['prerelease'] as bool?) ?? false,
      isDraft: (json['draft'] as bool?) ?? false,
    );
  }
}

/// Result returned by [GitHubReleaseService.fetchReleases].
class GitHubReleasesResult {
  const GitHubReleasesResult({
    required this.latestRelease,
    required this.previousReleases,
    required this.noReleasesAvailable,
  });

  final GitHubRelease? latestRelease;
  final List<GitHubRelease> previousReleases;
  final bool noReleasesAvailable;
}

/// Exception thrown when GitHub release retrieval fails.
class GitHubReleaseException implements Exception {
  const GitHubReleaseException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Communicates with the official GitHub Releases API for DEADclock.
class GitHubReleaseService {
  const GitHubReleaseService();

  static const String latestReleaseUrl =
      'https://api.github.com/repos/riyasharavind-dev/DeadClock/releases/latest';
  static const String releasesListUrl =
      'https://api.github.com/repos/riyasharavind-dev/DeadClock/releases?per_page=10';

  static const Duration _requestTimeout = Duration(seconds: 15);

  /// Fetches the latest published release and previous release history.
  Future<GitHubReleasesResult> fetchReleases() async {
    final client = HttpClient()..connectionTimeout = _requestTimeout;
    try {
      final latestResponse = await _getJson(client, Uri.parse(latestReleaseUrl));

      if (latestResponse.statusCode == HttpStatus.notFound) {
        return const GitHubReleasesResult(
          latestRelease: null,
          previousReleases: [],
          noReleasesAvailable: true,
        );
      }

      if (latestResponse.statusCode == HttpStatus.forbidden ||
          latestResponse.statusCode == 429) {
        throw const GitHubReleaseException(
          'GitHub API rate limit reached. Please try again later.',
        );
      }

      if (latestResponse.statusCode < 200 || latestResponse.statusCode >= 300) {
        throw GitHubReleaseException(
          'GitHub API returned status ${latestResponse.statusCode}.',
        );
      }

      final decodedLatest = jsonDecode(latestResponse.body);
      if (decodedLatest is! Map<String, dynamic>) {
        throw const GitHubReleaseException(
          'Unexpected response format from GitHub Releases API.',
        );
      }

      final latestRelease = GitHubRelease.fromJson(decodedLatest);
      if (latestRelease.isDraft || latestRelease.tagName.trim().isEmpty) {
        return const GitHubReleasesResult(
          latestRelease: null,
          previousReleases: [],
          noReleasesAvailable: true,
        );
      }

      final previousReleases = await _fetchPreviousReleases(
        client,
        excludeTag: latestRelease.tagName,
      );

      return GitHubReleasesResult(
        latestRelease: latestRelease,
        previousReleases: previousReleases,
        noReleasesAvailable: false,
      );
    } on SocketException {
      throw const GitHubReleaseException(
        'Network error: Unable to reach GitHub. Check your internet connection.',
      );
    } on TimeoutException {
      throw const GitHubReleaseException(
        'Request timed out while checking GitHub for updates.',
      );
    } on FormatException {
      throw const GitHubReleaseException(
        'Failed to parse release data from GitHub.',
      );
    } finally {
      client.close(force: true);
    }
  }

  Future<List<GitHubRelease>> _fetchPreviousReleases(
    HttpClient client, {
    required String excludeTag,
  }) async {
    try {
      final response = await _getJson(client, Uri.parse(releasesListUrl));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return const [];
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! List) return const [];

      return decoded
          .whereType<Map<String, dynamic>>()
          .map(GitHubRelease.fromJson)
          .where((r) => !r.isDraft && r.tagName != excludeTag && r.tagName.isNotEmpty)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<_HttpJsonResponse> _getJson(HttpClient client, Uri uri) async {
    final request = await client.getUrl(uri).timeout(_requestTimeout);
    request.headers.set(HttpHeaders.acceptHeader, 'application/vnd.github+json');
    request.headers.set(HttpHeaders.userAgentHeader, 'DEADclock-Updater');
    final response = await request.close().timeout(_requestTimeout);
    final body = await response.transform(utf8.decoder).join().timeout(_requestTimeout);
    return _HttpJsonResponse(statusCode: response.statusCode, body: body);
  }
}

class _HttpJsonResponse {
  const _HttpJsonResponse({required this.statusCode, required this.body});

  final int statusCode;
  final String body;
}
