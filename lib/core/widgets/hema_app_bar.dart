// lib/core/widgets/hema_app_bar.dart
import 'package:flutter/material.dart';
import '../../app_router.dart';

AppBar buildHemaAppBar(
    BuildContext context, {
      required String title,
      List<Widget>? actions,
    }) {
  return AppBar(
    title: Text(title),
    centerTitle: false,
    actions: [
      // extra actions from the page (if any)
      ...(actions ?? []),

      // global settings icon – appears on ALL pages that use this app bar
      IconButton(
        icon: const Icon(Icons.settings_outlined),
        onPressed: () {
          Navigator.pushNamed(context, AppRoutes.settings);
        },
      ),
      const SizedBox(width: 8),
    ],
  );
}
