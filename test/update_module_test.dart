import 'package:deadclock/settings/modules/update/logic/github_release_service.dart';
import 'package:deadclock/settings/modules/update/logic/update_downloader.dart';
import 'package:deadclock/settings/modules/update/logic/version_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('VersionUtils', () {
    test('compares semantic versions numerically including 1.0.9 vs 1.0.10',
        () {
      expect(VersionUtils.compareVersions('1.0.10', '1.0.9'), greaterThan(0));
      expect(VersionUtils.compareVersions('1.0.9', '1.0.10'), lessThan(0));
      expect(VersionUtils.compareVersions('v1.1.0', '1.0.0+1'), greaterThan(0));
      expect(VersionUtils.compareVersions('v1.0.0', '1.0.0+5'), equals(0));
    });
  });

  group('UpdateDownloader.selectWindowsAsset', () {
    const downloader = UpdateDownloader();

    test('selects DEADclock-Setup EXE and never selects ZIP', () {
      const zipOnly = [
        GitHubReleaseAsset(
          name: 'DEADclock-windows-x64-v1.1.0.zip',
          downloadUrl: 'https://example.com/app.zip',
          size: 1000,
          contentType: 'application/zip',
        ),
      ];
      expect(downloader.selectWindowsAsset(zipOnly), isNull);

      const withSetupExe = [
        GitHubReleaseAsset(
          name: 'DEADclock-windows-x64-v1.1.0.zip',
          downloadUrl: 'https://example.com/app.zip',
          size: 1000,
          contentType: 'application/zip',
        ),
        GitHubReleaseAsset(
          name: 'DEADclock-Setup-1.1.0.exe',
          downloadUrl: 'https://example.com/DEADclock-Setup-1.1.0.exe',
          size: 10684051,
          contentType: 'application/x-msdownload',
        ),
      ];
      final selected = downloader.selectWindowsAsset(withSetupExe);
      expect(selected, isNotNull);
      expect(selected!.name, 'DEADclock-Setup-1.1.0.exe');
    });
  });
}
