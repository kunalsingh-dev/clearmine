import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/main_shell.dart';
import 'screens/splash_screen.dart';
import 'theme_controller.dart';

void main() {
  runApp(const ClearMineApp());
}

class ClearMineApp extends StatelessWidget {
  const ClearMineApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Rebuilds the whole app's theme the instant the user picks a new
    // color from the picker.
    return ValueListenableBuilder<Color>(
      valueListenable: themeSeedColor,
      builder: (context, seed, _) {
        return ValueListenableBuilder<ThemeMode>(
          valueListenable: themeModeNotifier,
          builder: (context, mode, _) => MaterialApp(
          title: 'ClearMine',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.light),
            scaffoldBackgroundColor: const Color(0xFFF4F6FB),
            textTheme: GoogleFonts.interTextTheme(),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark),
            scaffoldBackgroundColor: const Color(0xFF050712),
            textTheme:
                GoogleFonts.interTextTheme(ThemeData(brightness: Brightness.dark).textTheme),
          ),
          themeMode: mode,
          home: const _SplashGate(),
          ),
        );
      },
    );
  }
}

/// Shows the splash screen first, then fades into the real app.
class _SplashGate extends StatefulWidget {
  const _SplashGate();

  @override
  State<_SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<_SplashGate> {
  bool _ready = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      child: _ready
          ? const MainShell(key: ValueKey('shell'))
          : SplashScreen(key: const ValueKey('splash'), onDone: () => setState(() => _ready = true)),
    );
  }
}
