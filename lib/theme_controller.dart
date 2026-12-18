import 'package:flutter/material.dart';

/// Holds the app's current accent color in one place. Any widget can listen
/// to this (via ValueListenableBuilder) and rebuild instantly when the user
/// picks a new color — no complicated state-management package needed.
final ValueNotifier<Color> themeSeedColor = ValueNotifier<Color>(const Color(0xFF3B55E6));

/// Light, dark, or follow the phone/PC setting. Changing this rebuilds the
/// whole app's look instantly, the same way themeSeedColor does.
final ValueNotifier<ThemeMode> themeModeNotifier = ValueNotifier<ThemeMode>(ThemeMode.system);

/// A small, curated palette of modern colors for the picker — enough choice
/// without overwhelming a student with a full RGB/HSV picker.
const List<Color> presetThemeColors = [
  Color(0xFF3B55E6), // ClearMine blue (default)
  Color(0xFF6750A4), // indigo
  Color(0xFF2563EB), // blue
  Color(0xFF0D9488), // teal
  Color(0xFF16A34A), // green
  Color(0xFFCA8A04), // amber
  Color(0xFFEA580C), // orange
  Color(0xFFDC2626), // red
  Color(0xFFDB2777), // pink
  Color(0xFF9333EA), // purple
  Color(0xFF475569), // slate
];
