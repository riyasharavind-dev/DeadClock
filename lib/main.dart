import 'package:flutter/material.dart';

import 'app/app.dart';
import 'core/utils/window_channel.dart';

void main(List<String> args) {
  if (args.contains('--settings')) {
    final themeArg = args.length > 1 ? args[1] : null;
    runApp(
      DeadClockSettingsApp(
        initialThemeMode: WindowChannel.parseThemeMode(themeArg),
      ),
    );
    return;
  }

  runApp(const DeadClockApp());
}
