import 'dart:math';
import '../models/dataset.dart';

/// K-NEAREST NEIGHBOURS CLASSIFIER (Weka calls it "IBk")
///
/// There is no real learning step: we just remember every training row.
/// To classify a new row we find the [k] remembered rows closest to it and
/// let them vote. Every numeric column is squeezed into 0..1 first, so a
/// column with big numbers (salary) doesn't drown out a small one (age).
class KnnModel {
  final List<String> featureCols;
  final Map<String, List<double>> ranges; // column -> [min, max]
  final List<List<double>> points; // normalised training rows
  final List<String> labels;

  KnnModel(this.featureCols, this.ranges, this.points, this.labels);
}

class Knn {
  static KnnModel train(Dataset data, String labelColumn) {
    final featureCols = data.columns
        .where((c) => c != labelColumn && data.isNumericColumn(c))
        .toList();

    // Smallest and largest value of each column.
    final ranges = <String, List<double>>{};
    for (final col in featureCols) {
      final values = data.column(col).map((v) => double.parse(v.toString())).toList();
      ranges[col] = [values.reduce(min), values.reduce(max)];
    }

    final points = <List<double>>[];
    for (final row in data.rows) {
      final rowMap = {for (final c in data.columns) c: row[data.columns.indexOf(c)]};
      points.add(_normalise(rowMap, featureCols, ranges));
    }
    final labels = data.column(labelColumn).map((v) => v.toString()).toList();
    return KnnModel(featureCols, ranges, points, labels);
  }

  static List<double> _normalise(
    Map<String, dynamic> row,
    List<String> featureCols,
    Map<String, List<double>> ranges,
  ) {
    final point = <double>[];
    for (final col in featureCols) {
      final lo = ranges[col]![0];
      final span = ranges[col]![1] - lo;
      final x = double.parse(row[col].toString());
      point.add(span == 0 ? 0.0 : (x - lo) / span); // constant column -> 0
    }
    return point;
  }

  /// Straight-line (Euclidean) distance between two points.
  static double _distance(List<double> a, List<double> b) {
    double sum = 0;
    for (int i = 0; i < a.length; i++) {
      final diff = a[i] - b[i];
      sum += diff * diff; // squared difference (kept as a double)
    }
    return sqrt(sum);
  }

  /// Predicts ONE row. [skipIndex] lets us ignore one remembered row, which
  /// is how leave-one-out accuracy avoids a row "voting for itself".
  static String predictRow(KnnModel model, Map<String, dynamic> row, int k,
      {int? skipIndex}) {
    final point = _normalise(row, model.featureCols, model.ranges);

    final near = <MapEntry<double, String>>[];
    for (int i = 0; i < model.points.length; i++) {
      if (i == skipIndex) continue;
      near.add(MapEntry(_distance(point, model.points[i]), model.labels[i]));
    }
    near.sort((a, b) => a.key.compareTo(b.key)); // closest first

    final take = near.take(k).toList();
    final votes = <String, int>{};
    for (final n in take) {
      votes[n.value] = (votes[n.value] ?? 0) + 1;
    }
    final best = votes.values.reduce(max);
    // Tie? The closest neighbour among the tied classes wins.
    return take.firstWhere((n) => votes[n.value] == best).value;
  }

  /// Tests every row against all the OTHER rows (no peeking at itself).
  static double leaveOneOutAccuracy(KnnModel model, Dataset data, int k) {
    int correct = 0;
    for (int i = 0; i < data.rowCount; i++) {
      final rowMap = {
        for (final c in data.columns) c: data.rows[i][data.columns.indexOf(c)]
      };
      if (predictRow(model, rowMap, k, skipIndex: i) == model.labels[i]) correct++;
    }
    return correct / data.rowCount;
  }

  /// The Python equivalent shown to students in the code panel.
  static const String pythonCode = r'''
import math

def feature_ranges(rows, feature_cols):
    # Smallest and largest value of each column, used to squeeze every
    # column into the same 0..1 range (so "salary" doesn't drown out "age").
    ranges = {}
    for col in feature_cols:
        values = [row[col] for row in rows]
        ranges[col] = (min(values), max(values))
    return ranges

def normalise(row, feature_cols, ranges):
    # Turn one row into a list of numbers between 0 and 1.
    point = []
    for col in feature_cols:
        lo, hi = ranges[col]
        span = hi - lo
        point.append(0.0 if span == 0 else (row[col] - lo) / span)   # constant column -> 0
    return point

def distance(a, b):
    # Straight-line (Euclidean) distance between two points.
    return math.sqrt(sum((x - y) ** 2 for x, y in zip(a, b)))

def fit(rows, labels, feature_cols):
    # k-NN does no real "learning": it just remembers the training rows.
    ranges = feature_ranges(rows, feature_cols)
    points = [normalise(row, feature_cols, ranges) for row in rows]
    return {"points": points, "labels": labels, "cols": feature_cols, "ranges": ranges}

def predict(model, row, k=3, skip_index=None):
    # Find the k closest remembered rows, then let them vote.
    point = normalise(row, model["cols"], model["ranges"])
    near = []
    for i, p in enumerate(model["points"]):
        if i == skip_index:
            continue                                  # used for leave-one-out
        near.append((distance(point, p), model["labels"][i]))
    near.sort(key=lambda pair: pair[0])               # closest first
    votes = {}
    for _, label in near[:k]:
        votes[label] = votes.get(label, 0) + 1
    best = max(votes.values())
    for _, label in near[:k]:                         # tie? the closest neighbour wins
        if votes[label] == best:
            return label

def leave_one_out_accuracy(model, rows, k=3):
    # Test every row against all the OTHER rows (no peeking at itself).
    correct = 0
    for i, row in enumerate(rows):
        if predict(model, row, k, skip_index=i) == model["labels"][i]:
            correct += 1
    return correct / len(rows)
''';
}
