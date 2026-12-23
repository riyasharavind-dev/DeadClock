import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'github_release_service.dart';
import 'update_downloader.dart';
import 'update_installer.dart';
import 'version_utils.dart';

/// Lifecycle states for the DEADclock update workflow.
enum UpdateStatus {
  idle,
  checking,
  upToDate,
  updateAvailable,
  noReleases,
  downloading,
  installing,
  manualInstallRequired,
  error,
}

/// Coordinates GitHub release checks, preferences, downloads, and installation.
class UpdateController extends ChangeNotifier {
  UpdateController({
    GitHubReleaseService? releaseService,
    UpdateDownloader? downloader,
    UpdateInstaller? installer,
  })  : _releaseService = releaseService ?? const GitHubReleaseService(),
        _downloader = downloader ?? const UpdateDownloader(),
        _installer = installer ?? const UpdateInstaller();

  final GitHubReleaseService _releaseService;
  final UpdateDownloader _downloader;
  final UpdateInstaller _installer;

  String? _installedVersion;
  UpdateStatus _status = UpdateStatus.idle;
  GitHubRelease? _latestRelease;
  List<GitHubRelease> _previousReleases = const [];
  GitHubReleaseAsset? _selectedAsset;
  DateTime? _lastCheckedAt;
  bool _autoCheckEnabled = false;
  bool _checkOnStartup = false;
  double? _downloadProgress;
  int _downloadedBytes = 0;
  int _totalBytes = 0;
  String? _statusMessage;
  bool _initialized = false;
  Timer? _autoCheckTimer;

  String get installedVersion => _installedVersion ?? 'Unknown';
  UpdateStatus get status => _status;
  GitHubRelease? get latestRelease => _latestRelease;
  List<GitHubRelease> get previousReleases => _previousReleases;
  GitHubReleaseAsset? get selectedAsset => _selectedAsset;
  DateTime? get lastCheckedAt => _lastCheckedAt;
  bool get autoCheckEnabled => _autoCheckEnabled;
  bool get checkOnStartup => _checkOnStartup;
  double? get downloadProgress => _downloadProgress;
  int get downloadedBytes => _downloadedBytes;
  int get totalBytes => _totalBytes;
  String? get statusMessage => _statusMessage;
  bool get isBusy =>
      _status == UpdateStatus.checking ||
      _status == UpdateStatus.downloading ||
      _status == UpdateStatus.installing;

  String get latestVersionDisplay {
    if (_latestRelease == null) {
      return _status == UpdateStatus.noReleases ? 'None published' : '—';
    }
    return VersionUtils.stripBuildAndPrefix(_latestRelease!.tagName);
  }

  String get statusLabel {
    switch (_status) {
      case UpdateStatus.idle:
        return 'Not checked yet';
      case UpdateStatus.checking:
        return 'Checking for updates...';
      case UpdateStatus.upToDate:
        return 'Up to date';
      case UpdateStatus.updateAvailable:
        return 'Update available';
      case UpdateStatus.noReleases:
        return 'No releases available';
      case UpdateStatus.downloading:
        return 'Downloading update...';
      case UpdateStatus.installing:
        return 'Launching installer...';
      case UpdateStatus.manualInstallRequired:
        return 'Manual installation required';
      case UpdateStatus.error:
        return 'Update check failed';
    }
  }

  /// Loads installed version and persisted preferences; optionally triggers startup check.
  Future<void> initialize({bool triggerStartupCheck = false}) async {
    if (_initialized) return;
    _initialized = true;

    _installedVersion = await VersionUtils.loadInstalledVersionRaw();
    await _loadPreferences();
    _syncAutoCheckTimer();
    notifyListeners();

    if (triggerStartupCheck && _checkOnStartup) {
      unawaited(checkForUpdates());
    }
  }

  Future<void> setAutoCheckEnabled(bool value) async {
    if (_autoCheckEnabled == value) return;
    _autoCheckEnabled = value;
    _syncAutoCheckTimer();
    notifyListeners();
    await _savePreferences();
  }

  Future<void> setCheckOnStartup(bool value) async {
    if (_checkOnStartup == value) return;
    _checkOnStartup = value;
    notifyListeners();
    await _savePreferences();
  }

  /// Queries GitHub Releases API and compares against the installed version.
  Future<void> checkForUpdates() async {
    if (isBusy) return;

    _installedVersion ??= await VersionUtils.loadInstalledVersionRaw();
    _status = UpdateStatus.checking;
    _statusMessage = null;
    notifyListeners();

    try {
      final result = await _releaseService.fetchReleases();
      _lastCheckedAt = DateTime.now();
      _previousReleases = result.previousReleases;

      if (result.noReleasesAvailable || result.latestRelease == null) {
        _latestRelease = null;
        _selectedAsset = null;
        _status = UpdateStatus.noReleases;
        _statusMessage =
            'No published GitHub Releases were found for this repository.';
        await _savePreferences();
        notifyListeners();
        return;
      }

      _latestRelease = result.latestRelease;
      _selectedAsset = _downloader.selectWindowsAsset(result.latestRelease!.assets);

      final current = _installedVersion;
      if (current == null || current.isEmpty) {
        _status = UpdateStatus.error;
        _statusMessage = 'Unable to read installed version from pubspec.yaml.';
      } else {
        final comparison = VersionUtils.compareVersions(
          result.latestRelease!.tagName,
          current,
        );
        if (comparison > 0) {
          _status = UpdateStatus.updateAvailable;
          _statusMessage = _selectedAsset == null
              ? 'A newer release is available, but no compatible Windows asset was attached.'
              : null;
        } else {
          _status = UpdateStatus.upToDate;
          _statusMessage = null;
        }
      }

      await _savePreferences();
      notifyListeners();
    } on GitHubReleaseException catch (e) {
      _lastCheckedAt = DateTime.now();
      _status = UpdateStatus.error;
      _statusMessage = e.message;
      await _savePreferences();
      notifyListeners();
    } catch (e) {
      _lastCheckedAt = DateTime.now();
      _status = UpdateStatus.error;
      _statusMessage = 'Unexpected error while checking for updates: $e';
      await _savePreferences();
      notifyListeners();
    }
  }

  /// Downloads, validates, and launches the installer for [_latestRelease].
  Future<void> downloadAndInstallUpdate() async {
    final release = _latestRelease;
    final asset = _selectedAsset;
    if (release == null || isBusy) return;

    if (asset == null) {
      _status = UpdateStatus.manualInstallRequired;
      _statusMessage =
          'No Windows installer or package asset is attached to this release. '
          'Automatic installation is not available.';
      notifyListeners();
      return;
    }

    _status = UpdateStatus.downloading;
    _downloadProgress = 0;
    _downloadedBytes = 0;
    _totalBytes = asset.size;
    _statusMessage = 'Downloading ${asset.name}...';
    notifyListeners();

    try {
      final downloaded = await _downloader.downloadAsset(
        asset: asset,
        versionTag: release.tagName,
        onProgress: (received, total) {
          _downloadedBytes = received;
          _totalBytes = total;
          _downloadProgress = total > 0 ? (received / total).clamp(0.0, 1.0) : null;
          notifyListeners();
        },
      );

      _status = UpdateStatus.installing;
      _downloadProgress = 1.0;
      _statusMessage = 'Validating and preparing installation...';
      notifyListeners();

      final installResult = await _installer.install(downloaded.file);
      if (installResult.outcome == UpdateInstallOutcome.manualInstallRequired) {
        _status = UpdateStatus.manualInstallRequired;
        _statusMessage = installResult.message;
        notifyListeners();
        return;
      }

      _statusMessage = installResult.message;
      notifyListeners();

      // Exit the running app so the external installer can replace files cleanly.
      Future<void>.delayed(const Duration(milliseconds: 600), () {
        exit(0);
      });
    } catch (e) {
      _status = UpdateStatus.error;
      _downloadProgress = null;
      _statusMessage = 'Update failed: $e';
      notifyListeners();
    }
  }

  void _syncAutoCheckTimer() {
    _autoCheckTimer?.cancel();
    _autoCheckTimer = null;
    if (_autoCheckEnabled) {
      _autoCheckTimer = Timer.periodic(
        const Duration(hours: 6),
        (_) => unawaited(checkForUpdates()),
      );
    }
  }

  File _preferencesFile() {
    final appData = Platform.environment['APPDATA'];
    final baseDir = (appData != null && appData.isNotEmpty)
        ? '$appData${Platform.pathSeparator}DEADclock'
        : '${Directory.systemTemp.path}${Platform.pathSeparator}DEADclock';
    return File('$baseDir${Platform.pathSeparator}update_preferences.json');
  }

  Future<void> _loadPreferences() async {
    try {
      final file = _preferencesFile();
      if (!await file.exists()) return;
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map<String, dynamic>) return;

      _autoCheckEnabled = (decoded['autoCheckEnabled'] as bool?) ?? false;
      _checkOnStartup = (decoded['checkOnStartup'] as bool?) ?? false;
      final rawCheckedAt = decoded['lastCheckedAt'] as String?;
      if (rawCheckedAt != null) {
        _lastCheckedAt = DateTime.tryParse(rawCheckedAt);
      }
    } catch (_) {
      // Ignore malformed local preference file and keep defaults.
    }
  }

  Future<void> _savePreferences() async {
    try {
      final file = _preferencesFile();
      if (!await file.parent.exists()) {
        await file.parent.create(recursive: true);
      }
      await file.writeAsString(
        jsonEncode({
          'autoCheckEnabled': _autoCheckEnabled,
          'checkOnStartup': _checkOnStartup,
          'lastCheckedAt': _lastCheckedAt?.toIso8601String(),
        }),
      );
    } catch (_) {
      // Preference persistence failure should not disrupt UI.
    }
  }

  @override
  void dispose() {
    _autoCheckTimer?.cancel();
    super.dispose();
  }
}
