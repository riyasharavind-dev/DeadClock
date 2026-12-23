import 'package:flutter/material.dart';

import 'logic/update_controller.dart';
import 'widgets/update_status_card.dart';

/// Update settings module screen.
class UpdateScreen extends StatelessWidget {
  const UpdateScreen({
    super.key,
    this.controller = const UpdateController(),
  });

  final UpdateController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Update'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: UpdateStatusCard(
          title: controller.statusTitle,
          message: controller.statusMessage,
        ),
      ),
    );
  }
}
