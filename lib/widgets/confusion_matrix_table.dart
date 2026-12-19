import 'package:flutter/material.dart';
import '../models/evaluation.dart';

/// Renders a ConfusionMatrix as a color-coded grid: rows = actual class,
/// columns = predicted class, darker cells = higher count.
class ConfusionMatrixTable extends StatelessWidget {
  final ConfusionMatrix matrix;
  const ConfusionMatrixTable({super.key, required this.matrix});

  @override
  Widget build(BuildContext context) {
    final maxCount = matrix.matrix.values
        .expand((row) => row.values)
        .fold<int>(0, (max, v) => v > max ? v : max);
    final accent = Theme.of(context).colorScheme.primary;

    Widget headerCell(String text) => Padding(
          padding: const EdgeInsets.all(6),
          child: SizedBox(
            width: 64,
            child: Text(text,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Actual ↓ / Predicted →', style: TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Column(
            children: [
              Row(children: [
                const SizedBox(width: 64),
                ...matrix.classNames.map(headerCell),
              ]),
              ...matrix.classNames.map((actual) {
                return Row(children: [
                  headerCell(actual),
                  ...matrix.classNames.map((predicted) {
                    final count = matrix.matrix[actual]![predicted]!;
                    final intensity = maxCount == 0 ? 0.0 : count / maxCount;
                    return Container(
                      width: 64,
                      height: 44,
                      margin: const EdgeInsets.all(2),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: accent.withOpacity(0.1 + 0.6 * intensity),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text('$count',
                          style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: intensity > 0.6 ? Colors.white : null)),
                    );
                  }),
                ]);
              }),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text('Test accuracy: ${(matrix.accuracy * 100).toStringAsFixed(1)}%',
            style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }
}
