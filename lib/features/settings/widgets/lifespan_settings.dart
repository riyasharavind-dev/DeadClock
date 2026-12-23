import 'package:flutter/material.dart';

/// Placeholder settings section for birth date and lifespan configuration.
class LifespanSettings extends StatelessWidget {
  const LifespanSettings({super.key});

  @override
  Widget build(BuildContext context) {
    return const ListTile(
      leading: Icon(Icons.hourglass_empty),
      title: Text('Lifespan'),
      subtitle: Text('Birth date and target lifespan placeholder'),
    );
  }
}
