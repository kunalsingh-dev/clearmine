import 'package:flutter/material.dart';

/// A minimal scatter plot: each point is (x, y), colored by which cluster
/// it belongs to. Hand-drawn with CustomPainter instead of a chart package
/// so the drawing logic stays short enough to read in one sitting.
class ScatterChart extends StatelessWidget {
  final List<double> xs;
  final List<double> ys;
  final List<int> clusterIds;
  final List<Color> clusterColors;

  const ScatterChart({
    super.key,
    required this.xs,
    required this.ys,
    required this.clusterIds,
    required this.clusterColors,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.4,
      child: CustomPaint(
        painter: _ScatterPainter(xs, ys, clusterIds, clusterColors),
        child: Container(),
      ),
    );
  }
}

class _ScatterPainter extends CustomPainter {
  final List<double> xs;
  final List<double> ys;
  final List<int> clusterIds;
  final List<Color> clusterColors;

  _ScatterPainter(this.xs, this.ys, this.clusterIds, this.clusterColors);

  @override
  void paint(Canvas canvas, Size size) {
    const padding = 20.0;
    final minX = xs.reduce((a, b) => a < b ? a : b);
    final maxX = xs.reduce((a, b) => a > b ? a : b);
    final minY = ys.reduce((a, b) => a < b ? a : b);
    final maxY = ys.reduce((a, b) => a > b ? a : b);

    // Map a data value into pixel space, flipping Y so higher values go up.
    double mapX(double x) =>
        padding + (x - minX) / (maxX - minX + 1e-9) * (size.width - 2 * padding);
    double mapY(double y) =>
        size.height - padding - (y - minY) / (maxY - minY + 1e-9) * (size.height - 2 * padding);

    // axes
    final axisPaint = Paint()..color = Colors.grey.shade400..strokeWidth = 1;
    canvas.drawLine(Offset(padding, size.height - padding),
        Offset(size.width - padding, size.height - padding), axisPaint);
    canvas.drawLine(
        Offset(padding, padding), Offset(padding, size.height - padding), axisPaint);

    for (int i = 0; i < xs.length; i++) {
      final paint = Paint()..color = clusterColors[clusterIds[i] % clusterColors.length];
      canvas.drawCircle(Offset(mapX(xs[i]), mapY(ys[i])), 4, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ScatterPainter oldDelegate) => true;
}
