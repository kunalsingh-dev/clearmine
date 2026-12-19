import 'package:flutter/material.dart';
import '../theme_controller.dart';

/// The "Settings" tab: pick a theme color, see what ClearMine is.
/// This replaces the old palette icon in the app bar — color picking gets a
/// proper home instead of being tucked into a corner button.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
          Text('Appearance', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Mode'),
                  const SizedBox(height: 12),
                  ValueListenableBuilder<ThemeMode>(
                    valueListenable: themeModeNotifier,
                    builder: (context, mode, _) {
                      return SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment(
                              value: ThemeMode.system,
                              icon: Icon(Icons.brightness_auto),
                              label: Text('System')),
                          ButtonSegment(
                              value: ThemeMode.light,
                              icon: Icon(Icons.light_mode),
                              label: Text('Light')),
                          ButtonSegment(
                              value: ThemeMode.dark,
                              icon: Icon(Icons.dark_mode),
                              label: Text('Dark')),
                        ],
                        selected: {mode},
                        onSelectionChanged: (s) => themeModeNotifier.value = s.first,
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  const Text('Theme color'),
                  const SizedBox(height: 12),
                  ValueListenableBuilder<Color>(
                    valueListenable: themeSeedColor,
                    builder: (context, current, _) {
                      return Wrap(
                        spacing: 14,
                        runSpacing: 14,
                        children: presetThemeColors.map((color) {
                          final selected = color.value == current.value;
                          return GestureDetector(
                            onTap: () => themeSeedColor.value = color,
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                                border: selected
                                    ? Border.all(
                                        color: Theme.of(context).colorScheme.onSurface, width: 3)
                                    : null,
                              ),
                              child: selected
                                  ? const Icon(Icons.check, color: Colors.white, size: 18)
                                  : null,
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text('About', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('ClearMine', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 6),
                  const Text(
                    'A modern, open data-mining workbench — Weka\'s ideas, '
                    'rebuilt with a cross-platform UI and a built-in Python '
                    'explainer for every algorithm.',
                  ),
                  const SizedBox(height: 10),
                  const Text('Version 0.6', style: TextStyle(color: Colors.grey)),
                ],
              ),
            ),
          ),
        ],
          ),
        ),
      ),
    );
  }
}
