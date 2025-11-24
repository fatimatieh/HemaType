import 'package:flutter/material.dart';

/// Global light theme
final ThemeData lightTheme = ThemeData(
  brightness: Brightness.light,
  useMaterial3: true,
  colorSchemeSeed: const Color(0xFFB90E0A), // your red
);

/// Global dark theme
final ThemeData darkTheme = ThemeData(
  brightness: Brightness.dark,
  useMaterial3: true,
  colorSchemeSeed: const Color(0xFFB90E0A),
);
