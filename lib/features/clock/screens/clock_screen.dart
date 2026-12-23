import 'package:flutter/material.dart';

import '../../../core/utils/window_channel.dart';
import '../logic/countdown_controller.dart';
import '../widgets/countdown_display.dart';

/// Compact floating desktop widget screen for DEADclock.
class ClockScreen extends StatelessWidget {
  const ClockScreen({
    super.key,
    required this.controller,
    required this.onOpenSettings,
  });

  final CountdownController controller;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final dividerColor = Theme.of(context).dividerColor;

    return MouseRegion(
      cursor: SystemMouseCursors.grab,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanStart: (_) => WindowChannel.startDragging(),
        child: Container(
          width: double.infinity,
          height: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: colorScheme.outlineVariant,
              width: 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                height: 24,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child: Text(
                        'THE TIME YOU HAVE',
                        style: TextStyle(
                          color: colorScheme.onSurface,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 1.3,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: IconButton(
                          onPressed: onOpenSettings,
                          tooltip: 'Settings',
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 24,
                            minHeight: 24,
                          ),
                          icon: Icon(
                            Icons.settings_outlined,
                            size: 16,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 7),
              Divider(
                height: 1,
                thickness: 1,
                color: dividerColor,
              ),
              const SizedBox(height: 10),
              ListenableBuilder(
                listenable: controller,
                builder: (context, _) {
                  return CountdownDisplay(
                    breakdown: controller.breakdown,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
