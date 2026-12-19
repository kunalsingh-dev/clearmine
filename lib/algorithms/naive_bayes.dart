import 'dart:math';
import '../models/dataset.dart';

/// GAUSSIAN NAIVE BAYES CLASSIFIER
///
/// This is the same algorithm Weka calls "NaiveBayes": for every class label,
/// we learn the mean and standard deviation of each numeric feature, then
/// classify a new row by picking the class whose Gaussian curve gives the
/// highest probability to that row's feature values.
class NaiveBayesResult {
  final Map<String, Map<String, List<double>>> stats; // class -> feature -> [mean, std]
  final List<dynamic> predictions;
  final double trainAccuracy;

  NaiveBayesResult({
    required this.stats,
    required this.predictions,
    required this.trainAccuracy,
  });
}

class NaiveBayes {
  /// [labelColumn] is the column we're trying to predict (the class).
  /// All OTHER numeric columns are used as features.
  static NaiveBayesResult run(Dataset data, String labelColumn) {
    final featureCols = data.columns
        .where((c) => c != labelColumn && data.isNumericColumn(c))
        .toList();

    final labels = data.column(labelColumn).map((v) => v.toString()).toList();
    final classNames = labels.toSet().toList();

    // 1) Learn mean & std-dev of each feature, PER CLASS.
    final stats = <String, Map<String, List<double>>>{};
    for (final cls in classNames) {
      stats[cls] = {};
      for (final feat in featureCols) {
        final values = <double>[];
        for (int i = 0; i < data.rowCount; i++) {
          if (labels[i] == cls) {
            values.add(double.parse(data.rows[i][data.columns.indexOf(feat)].toString()));
          }
        }
        final mean = values.reduce((a, b) => a + b) / values.length;
        final variance =
            values.map((v) => pow(v - mean, 2)).reduce((a, b) => a + b) / values.length;
        stats[cls]![feat] = [mean, sqrt(variance)];
      }
    }

    // 3) Classify every TRAINING row with its own learned stats (used for
    //    the "training accuracy" view). For predicting on NEW/held-out data,
    //    call predictRow() below with these same `stats`.
    final predictions = <String>[];
    for (final row in data.rows) {
      final rowMap = {for (final c in data.columns) c: row[data.columns.indexOf(c)]};
      predictions.add(predictRow(stats, rowMap, featureCols));
    }

    int correct = 0;
    for (int i = 0; i < labels.length; i++) {
      if (predictions[i] == labels[i]) correct++;
    }

    return NaiveBayesResult(
      stats: stats,
      predictions: predictions,
      trainAccuracy: correct / labels.length,
    );
  }

  /// Gaussian probability density function — how likely is value x under a
  /// bell curve with this mean and standard deviation?
  static double _gaussianProb(double x, double mean, double std) {
    if (std == 0) std = 1e-6; // avoid divide-by-zero on constant columns
    final exponent = exp(-pow(x - mean, 2) / (2 * pow(std, 2)));
    return (1 / (sqrt(2 * pi) * std)) * exponent;
  }

  /// Predicts the class of ONE row using already-learned [stats] — this is
  /// what you call on held-out/test rows, so you're evaluating against a
  /// model trained only on the training set (not peeking at test data).
  static String predictRow(
    Map<String, Map<String, List<double>>> stats,
    Map<String, dynamic> row,
    List<String> featureCols,
  ) {
    String bestClass = stats.keys.first;
    double bestScore = -1;
    for (final cls in stats.keys) {
      double score = 1.0;
      for (final feat in featureCols) {
        final x = double.parse(row[feat].toString());
        final meanStd = stats[cls]![feat]!;
        score *= _gaussianProb(x, meanStd[0], meanStd[1]);
      }
      if (score > bestScore) {
        bestScore = score;
        bestClass = cls;
      }
    }
    return bestClass;
  }

  /// The Python equivalent shown to students in the "View Python Code" panel.
  static const String pythonCode = r'''
import math

def mean(values):
    # average of a list of numbers
    return sum(values) / len(values)

def stdev(values, m):
    # standard deviation: how spread out the numbers are around the mean
    variance = sum((x - m) ** 2 for x in values) / len(values)
    return math.sqrt(variance)

def summarize_by_class(rows, labels, feature_cols):
    # Step 1: group feature values by their class label,
    # then store (mean, stdev) for every feature, per class.
    stats = {}
    for cls in set(labels):
        stats[cls] = {}
        for col in feature_cols:
            values = [row[col] for row, lab in zip(rows, labels) if lab == cls]
            m = mean(values)
            stats[cls][col] = (m, stdev(values, m))
    return stats

def gaussian_prob(x, mean_val, std_val):
    # The bell-curve formula: how likely is x under this class's distribution?
    if std_val == 0:
        std_val = 1e-6                      # avoid dividing by zero
    exponent = math.exp(-((x - mean_val) ** 2) / (2 * std_val ** 2))
    return (1 / (math.sqrt(2 * math.pi) * std_val)) * exponent

def predict(stats, row, feature_cols):
    best_class, best_score = None, -1
    for cls, feat_stats in stats.items():
        score = 1.0
        for col in feature_cols:
            m, s = feat_stats[col]
            score *= gaussian_prob(row[col], m, s)   # multiply probabilities together
        if score > best_score:
            best_score, best_class = score, cls
    return best_class
''';
}
