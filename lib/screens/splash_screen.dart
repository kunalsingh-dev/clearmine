import 'package:flutter/material.dart';
import '../widgets/clearmine_logo.dart';

/// The loading screen shown for about 3 seconds when ClearMine starts.
/// The arcs draw in one by one, the diamond pops into the gap, the name
/// fades in, then a progress bar fills with a short status line.
/// Always dark (Obsidian night), whatever the system theme is.
class SplashScreen extends StatefulWidget {
  /// Called once the bar reaches 100%.
  final VoidCallback onDone;
  const SplashScreen({super.key, required this.onDone});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  static const _bg = Color(0xFF050712);
  static const _messages = [
    'Starting…',
    'Loading algorithms…',
    'Preparing charts…',
    'Ready',
  ];

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 3000))
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) widget.onDone();
      })
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = _controller.value; // 0..1 over the whole splash
            final markProgress = (t / 0.55).clamp(0.0, 1.0); // logo finishes first
            final nameOpacity = ((t - 0.35) / 0.2).clamp(0.0, 1.0);
            final barValue = ((t - 0.2) / 0.8).clamp(0.0, 1.0);
            final message = _messages[(barValue * (_messages.length - 1)).round()];

            return ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ClearMineMark(progress: markProgress, size: 120),
                    const SizedBox(height: 12),
                    Opacity(opacity: nameOpacity, child: const ClearMineWordmark()),
                    const SizedBox(height: 36),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: barValue,
                        minHeight: 4,
                        backgroundColor: const Color(0xFF1B2147),
                        valueColor: const AlwaysStoppedAnimation(Color(0xFF4F6BF5)),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(message,
                            style: const TextStyle(fontSize: 12, color: Color(0xFF8F98C7))),
                        Text('${(barValue * 100).floor()}%',
                            style: const TextStyle(fontSize: 12, color: Color(0xFF8F98C7))),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
