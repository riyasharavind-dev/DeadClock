import 'dart:io';

/// Outcome of attempting to install a downloaded update asset.
enum UpdateInstallOutcome {
  installerLaunched,
  manualInstallRequired,
}

/// Result returned by [UpdateInstaller.install].
class UpdateInstallResult {
  const UpdateInstallResult({
    required this.outcome,
    required this.message,
  });

  final UpdateInstallOutcome outcome;
  final String message;
}

/// Handles safe installation of validated Windows update packages.
///
/// Never overwrites running application binaries directly.
class UpdateInstaller {
  const UpdateInstaller();

  /// Returns `true` if [fileName] is a supported Windows installer format.
  bool isSupportedInstaller(String fileName) {
    final lower = fileName.toLowerCase();
    return lower.endsWith('.exe') ||
        lower.endsWith('.msi') ||
        lower.endsWith('.msix');
  }

  /// Launches a supported Windows installer detached, or explains why automatic
  /// installation is unavailable for non-installer packages (such as `.zip`).
  Future<UpdateInstallResult> install(File downloadedFile) async {
    final path = downloadedFile.path;
    final lower = path.toLowerCase();

    if (!await downloadedFile.exists()) {
      throw FileSystemException('Update file not found.', path);
    }

    if (!isSupportedInstaller(lower)) {
      return UpdateInstallResult(
        outcome: UpdateInstallOutcome.manualInstallRequired,
        message:
            'Automatic installation is not supported for this package format. '
            'The validated update archive was downloaded to:\n$path',
      );
    }

    if (lower.endsWith('.msi')) {
      await Process.start(
        'msiexec.exe',
        ['/i', path],
        mode: ProcessStartMode.detached,
      );
    } else if (lower.endsWith('.msix')) {
      await Process.start(
        'cmd.exe',
        ['/c', 'start', '', path],
        mode: ProcessStartMode.detached,
      );
    } else {
      await Process.start(
        path,
        const [],
        mode: ProcessStartMode.detached,
      );
    }

    return const UpdateInstallResult(
      outcome: UpdateInstallOutcome.installerLaunched,
      message: 'Installer launched. DEADclock will now close to complete the update.',
    );
  }
}
