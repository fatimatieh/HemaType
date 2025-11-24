// lib/core/widgets/hema_scaffold.dart
import 'package:flutter/material.dart';

import 'hema_app_bar.dart';

/// Re-usable scaffold that always uses our shared Hema app bar
/// (with the global settings icon).
class HemaScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final Color? backgroundColor;

  const HemaScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.floatingActionButton,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildHemaAppBar(
        context,
        title: title,
        actions: actions,
      ),
      backgroundColor: backgroundColor,
      body: body,
      floatingActionButton: floatingActionButton,
    );
  }
}
