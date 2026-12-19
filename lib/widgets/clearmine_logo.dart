import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// The ClearMine mark: a ring open on the right (the C in Clear), made of
/// three arcs, with one diamond sitting in the gap (the useful pattern
/// found in your data). Everything is drawn from the same 100x100 grid as
/// the brand sheet, so the app, the splash screen and the .exe icon match.
class ClearMineMark extends StatelessWidget {
  /// 0.0 = nothing drawn yet, 1.0 = finished logo. Drive this with an
  /// animation for the splash screen; leave at 1.0 for a still logo.
  final double progress;
  final double size;
  final bool mono; // true = one colour (use [monoColor]) for print / watermarks
  final Color monoColor;

  const ClearMineMark({
    super.key,
    this.progress = 1.0,
    this.size = 64,
    this.mono = false,
    this.monoColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _MarkPainter(progress, mono, monoColor)),
    );
  }
}

class _MarkPainter extends CustomPainter {
  final double progress;
  final bool mono;
  final Color monoColor;
  _MarkPainter(this.progress, this.mono, this.monoColor);

  // Start and end angle (degrees, clockwise from 3 o'clock) of each arc.
  // The lengths are deliberately uneven (91, 91, 100) so the mark is hard
  // to trace by eye: do not "tidy" these numbers.
  static const _arcs = [
    [35.0, 126.0],
    [130.0, 221.0],
    [225.0, 325.0],
  ];
  static const _colors = [Color(0xFF38BDF8), Color(0xFF4F6BF5), Color(0xFF8B5CF6)];

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.width / 100; // one grid unit in pixels
    final rect = Rect.fromCircle(center: Offset(50 * u, 50 * u), radius: 34 * u);

    for (int i = 0; i < _arcs.length; i++) {
      // Each arc starts drawing a little after the previous one.
      final t = ((progress - i * 0.2) / 0.35).clamp(0.0, 1.0);
      if (t == 0) continue;
      final start = _arcs[i][0] * pi / 180;
      final sweep = (_arcs[i][1] - _arcs[i][0]) * pi / 180 * Curves.easeOut.transform(t);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12 * u
        ..strokeCap = StrokeCap.butt
        ..color = mono ? monoColor : _colors[i];
      canvas.drawArc(rect, start, sweep, false, paint);
    }

    // The diamond pops into the gap last, with a small overshoot.
    final d = ((progress - 0.7) / 0.3).clamp(0.0, 1.0);
    if (d > 0) {
      final scale = Curves.easeOutBack.transform(d);
      final c = Offset(84 * u, 50 * u);
      final h = 9 * u * scale; // half the diamond's width
      final path = Path()
        ..moveTo(c.dx, c.dy - h)
        ..lineTo(c.dx + h, c.dy)
        ..lineTo(c.dx, c.dy + h)
        ..lineTo(c.dx - h, c.dy)
        ..close();
      canvas.drawPath(path, Paint()..color = mono ? monoColor : Colors.white);
    }
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.progress != progress || old.mono != mono || old.monoColor != monoColor;
}

/// "ClearMine" set as Light "Clear" + Bold "Mine". Colour never splits the
/// name; only weight does.
class ClearMineWordmark extends StatelessWidget {
  final double fontSize;
  final Color color;
  const ClearMineWordmark({super.key, this.fontSize = 34, this.color = Colors.white});

  @override
  Widget build(BuildContext context) {
    final base = GoogleFonts.inter(fontSize: fontSize, color: color, letterSpacing: -0.02 * fontSize);
    return Text.rich(TextSpan(children: [
      TextSpan(text: 'Clear', style: base.copyWith(fontWeight: FontWeight.w300)),
      TextSpan(text: 'Mine', style: base.copyWith(fontWeight: FontWeight.w700)),
    ]));
  }
}
