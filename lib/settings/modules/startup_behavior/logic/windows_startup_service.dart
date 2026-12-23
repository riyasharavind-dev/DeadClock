import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Handles Windows startup registry registration via the native runner channel,
/// with a `reg.exe` fallback if the native channel method is unavailable.
class WindowsStartupService {
  const WindowsStartupService();

  static const MethodChannel _channel = MethodChannel('deadclock/window');
  static const String _runKey =
      r'HKCU\Software\Microsoft\Windows\CurrentVersion\Run';
  static const String _valueName = 'DEADclock';

  /// Enables or disables automatic launch at Windows login.
  ///
  /// Returns `null` on success, or an error message if Windows denied access.
  Future<String?> setLaunchAtStartup(bool enabled) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.windows) {
      return 'Windows startup registration is only supported on Windows.';
    }
    try {
      await _channel.invokeMethod<void>('setLaunchAtStartup', enabled);
      return null;
    } on PlatformException catch (e) {
      return e.message ?? 'Failed to update Windows startup registration.';
    } on MissingPluginException {
      return _setViaRegExe(enabled);
    }
  }

  Future<String?> _setViaRegExe(bool enabled) async {
    try {
      if (enabled) {
        final exePath = Platform.resolvedExecutable;
        final result = await Process.run('reg', [
          'add',
          _runKey,
          '/v',
          _valueName,
          '/t',
          'REG_SZ',
          '/d',
          '"$exePath"',
          '/f',
        ]);
        if (result.exitCode != 0) {
          final stderrText = result.stderr.toString().trim();
          return stderrText.isNotEmpty
              ? stderrText
              : 'Failed to register Windows startup entry.';
        }
        return null;
      } else {
        final result = await Process.run('reg', [
          'delete',
          _runKey,
          '/v',
          _valueName,
          '/f',
        ]);
        // Exit code 1 means the value was already absent.
        if (result.exitCode != 0 && result.exitCode != 1) {
          final stderrText = result.stderr.toString().trim();
          return stderrText.isNotEmpty
              ? stderrText
              : 'Failed to remove Windows startup entry.';
        }
        return null;
      }
    } catch (e) {
      return 'Failed to update Windows startup registration: $e';
    }
  }
}
