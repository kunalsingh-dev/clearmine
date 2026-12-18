import 'package:flutter/material.dart';
import '../theme_controller.dart';
import '../widgets/clearmine_logo.dart';
import 'workbench_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';

/// The app's navigation shell. On a phone-width window this is a bottom
/// NavigationBar (thumb reach matters). On a desktop-width window — the
/// Windows/macOS/Linux build — it switches to a left NavigationRail
/// instead, which is how real desktop apps are laid out (a mouse doesn't
/// need big bottom-of-screen targets, and a side rail uses the extra
/// horizontal space a phone doesn't have).
///
/// Both use the same IndexedStack, so switching tabs never loses what you
/// were doing on another tab.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

/// Below this window width we're clearly on a phone/small window: use the
/// bottom NavigationBar. At or above it, use the desktop NavigationRail.
const double _desktopBreakpoint = 700;

class _MainShellState extends State<MainShell> {
  int _tabIndex = 0;

  static const _titles = ['ClearMine', 'History', 'Settings'];

  static const _tabs = [
    WorkbenchScreen(),
    HistoryScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= _desktopBreakpoint;

        return Scaffold(
          appBar: AppBar(
            title: _tabIndex == 0
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const ClearMineMark(size: 28),
                      const SizedBox(width: 10),
                      ClearMineWordmark(
                          fontSize: 20, color: Theme.of(context).colorScheme.onSurface),
                    ],
                  )
                : Text(_titles[_tabIndex], style: const TextStyle(fontWeight: FontWeight.w700)),
            centerTitle: false,
            actions: [
              // One tap flips between light and dark (Settings also offers "System").
              IconButton(
                tooltip: 'Switch light/dark',
                icon: Icon(Theme.of(context).brightness == Brightness.dark
                    ? Icons.light_mode
                    : Icons.dark_mode),
                onPressed: () => themeModeNotifier.value =
                    Theme.of(context).brightness == Brightness.dark
                        ? ThemeMode.light
                        : ThemeMode.dark,
              ),
            ],
          ),
          body: isDesktop
              ? Row(
                  children: [
                    NavigationRail(
                      selectedIndex: _tabIndex,
                      onDestinationSelected: (i) => setState(() => _tabIndex = i),
                      labelType: NavigationRailLabelType.all,
                      // Wide windows get room for the extended rail (icon + full
                      // label side by side) instead of the label stacked below.
                      extended: constraints.maxWidth >= 900,
                      minExtendedWidth: 190,
                      destinations: const [
                        NavigationRailDestination(
                          icon: Icon(Icons.science_outlined),
                          label: Text('Workbench'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.history),
                          label: Text('History'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.settings_outlined),
                          label: Text('Settings'),
                        ),
                      ],
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(
                      child: IndexedStack(index: _tabIndex, children: _tabs),
                    ),
                  ],
                )
              : IndexedStack(index: _tabIndex, children: _tabs),
          bottomNavigationBar: isDesktop
              ? null
              : NavigationBar(
                  selectedIndex: _tabIndex,
                  onDestinationSelected: (i) => setState(() => _tabIndex = i),
                  destinations: const [
                    NavigationDestination(
                        icon: Icon(Icons.science_outlined), label: 'Workbench'),
                    NavigationDestination(icon: Icon(Icons.history), label: 'History'),
                    NavigationDestination(
                        icon: Icon(Icons.settings_outlined), label: 'Settings'),
                  ],
                ),
        );
      },
    );
  }
}
