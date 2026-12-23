import 'dart:async';
import 'dart:io';

import 'github_release_service.dart';

/// Result of downloading and validating a Windows release asset.
class DownloadedAssetResult {
  const DownloadedAssetResult({
    required this.file,
    required this.asset,
  });

  final File file;
  final GitHubReleaseAsset asset;
}

/// Callback reporting download byte progress.
typedef DownloadProgressCallback = void Function(int receivedBytes, int totalBytes);

/// Selects, downloads, and validates Windows release assets from GitHub.
class UpdateDownloader {
  const UpdateDownloader();

  static const Duration _downloadTimeout = Duration(minutes: 5);

  /// Selects the most appropriate Windows release asset, or `null` if none exists.
  GitHubReleaseAsset? selectWindowsAsset(List<GitHubReleaseAsset> assets) {
    if (assets.isEmpty) return null;

    const installerExtensions = ['.exe', '.msi', '.msix'];
    for (final ext in installerExtensions) {
      for (final asset in assets) {
        final lower = asset.name.toLowerCase();
        if (lower.endsWith(ext) && !_isUnsupportedArch(lower)) {
          return asset;
        }
      }
    }

    for (final asset in assets) {
      final lower = asset.name.toLowerCase();
      if (lower.endsWith('.zip') &&
          (lower.contains('win') || lower.contains('x64')) &&
          !_isUnsupportedArch(lower)) {
        return asset;
      }
    }

    for (final asset in assets) {
      final lower = asset.name.toLowerCase();
      if (lower.endsWith('.zip') && !_isUnsupportedArch(lower)) {
        return asset;
      }
    }

    return null;
  }

  bool _isUnsupportedArch(String lowerName) {
    return lowerName.contains('macos') ||
        lowerName.contains('darwin') ||
        lowerName.contains('linux') ||
        lowerName.contains('android') ||
        lowerName.endsWith('.apk') ||
        lowerName.endsWith('.dmg') ||
        lowerName.endsWith('.appimage') ||
        lowerName.endsWith('.deb');
  }

  /// Downloads [asset] to a temporary folder and validates the resulting file.
  Future<DownloadedAssetResult> downloadAsset({
    required GitHubReleaseAsset asset,
    required String versionTag,
    required DownloadProgressCallback onProgress,
  }) async {
    final safeTag = versionTag.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final safeName = asset.name.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final targetDir = Directory(
      '${Directory.systemTemp.path}${Platform.pathSeparator}deadclock_update_$safeTag',
    );
    if (!await targetDir.exists()) {
      await targetDir.create(recursive: true);
    }

    final targetFile = File(
      '${targetDir.path}${Platform.pathSeparator}$safeName',
    );
    if (await targetFile.exists()) {
      await targetFile.delete();
    }

    final client = HttpClient()..connectionTimeout = const Duration(seconds: 20);
    IOSink? sink;
    try {
      final request = await client
          .getUrl(Uri.parse(asset.downloadUrl))
          .timeout(const Duration(seconds: 20));
      request.headers.set(HttpHeaders.userAgentHeader, 'DEADclock-Updater');

      final response = await request.close().timeout(const Duration(seconds: 20));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException(
          'Download failed with HTTP status ${response.statusCode}.',
        );
      }

      final totalBytes =
          response.contentLength > 0 ? response.contentLength : asset.size;
      var receivedBytes = 0;

      sink = targetFile.openWrite();
      await for (final chunk in response.timeout(_downloadTimeout)) {
        sink.add(chunk);
        receivedBytes += chunk.length;
        onProgress(receivedBytes, totalBytes);
      }
      await sink.flush();
      await sink.close();
      sink = null;

      await _validateDownloadedFile(targetFile, asset);
      return DownloadedAssetResult(file: targetFile, asset: asset);
    } catch (e) {
      if (sink != null) {
        await sink.close();
      }
      if (await targetFile.exists()) {
        await targetFile.delete();
      }
      rethrow;
    } finally {
      client.close(force: true);
    }
  }

  Future<void> _validateDownloadedFile(
    File file,
    GitHubReleaseAsset asset,
  ) async {
    if (!await file.exists()) {
      throw const FileSystemException('Downloaded update file is missing.');
    }

    final actualSize = await file.length();
    if (actualSize <= 0) {
      throw const FormatException('Downloaded update file is empty.');
    }

    if (asset.size > 0 && actualSize != asset.size) {
      throw FormatException(
        'Downloaded file size mismatch (expected ${asset.size} bytes, got $actualSize bytes).',
      );
    }

    final header = await _readMagicBytes(file, 4);
    final lower = asset.name.toLowerCase();

    if (lower.endsWith('.exe')) {
      if (header.length < 2 || header[0] != 0x4D || header[1] != 0x5A) {
        throw const FormatException('Downloaded .exe file failed PE header validation.');
      }
    } else if (lower.endsWith('.zip') || lower.endsWith('.msix')) {
      if (header.length < 2 || header[0] != 0x50 || header[1] != 0x4B) {
        throw const FormatException('Downloaded archive failed ZIP header validation.');
      }
    } else if (lower.endsWith('.msi')) {
      if (header.length < 4 ||
          header[0] != 0xD0 ||
          header[1] != 0xCF ||
          header[2] != 0x11 ||
          header[3] != 0xE0) {
        throw const FormatException('Downloaded .msi file failed installer header validation.');
      }
    }
  }

  Future<List<int>> _readMagicBytes(File file, int count) async {
    final raf = await file.open();
    try {
      return await raf.read(count);
    } finally {
      await raf.close();
    }
  }
}
