// lib/core/widgets/settings_action.dart
import 'package:flutter/material.dart';
import '../../app_router.dart';

/// Returns a list of AppBar actions that includes a Settings icon.
/// Use this in any AppBar: actions: buildSettingsActions(context),
List<Widget> buildSettingsActions(BuildContext context) {
  return [
    IconButton(
      icon: const Icon(Icons.settings_outlined),
      tooltip: 'Settings',
      onPressed: () {
        Navigator.pushNamed(context, AppRoutes.settings);
      },
    ),
  ];
}
