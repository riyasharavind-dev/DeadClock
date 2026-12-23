import 'package:flutter/material.dart';

import '../widgets/appearance_settings.dart';
import '../widgets/lifespan_settings.dart';

/// Primary screen for the settings feature.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: const [
        LifespanSettings(),
        AppearanceSettings(),
      ],
    );
  }
}
