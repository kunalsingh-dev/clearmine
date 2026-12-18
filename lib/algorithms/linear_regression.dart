import '../models/dataset.dart';

/// SIMPLE LINEAR REGRESSION (one numeric feature -> one numeric target)
///
/// Finds the straight line y = slope*x + intercept that best fits the data,
/// using the classic least-squares formulas — the same math Weka's
/// "LinearRegression" uses under the hood for a single predictor.
class LinearRegressionResult {
  final double slope;
  final double intercept;
  final double rSquared; // how well the line fits: 1.0 = perfect, 0 = no fit
  final List<double> xs;
  final List<double> ys;
  final List<double> predictions;

  LinearRegressionResult({
    required this.slope,
    required this.intercept,
    required this.rSquared,
    required this.xs,
    required this.ys,
    required this.predictions,
  });
}

class LinearRegression {
  static LinearRegressionResult run(Dataset data, String featureColumn, String targetColumn) {
    final xs = data.column(featureColumn).map((v) => double.parse(v.toString())).toList();
    final ys = data.column(targetColumn).map((v) => double.parse(v.toString())).toList();
    final n = xs.length;

    final meanX = xs.reduce((a, b) => a + b) / n;
    final meanY = ys.reduce((a, b) => a + b) / n;

    // slope = sum((x - meanX)(y - meanY)) / sum((x - meanX)^2)
    double numerator = 0;
    double denominator = 0;
    for (int i = 0; i < n; i++) {
      numerator += (xs[i] - meanX) * (ys[i] - meanY);
      denominator += (xs[i] - meanX) * (xs[i] - meanX);
    }
    final slope = denominator == 0 ? 0.0 : numerator / denominator;
    final intercept = meanY - slope * meanX;

    final predictions = xs.map((x) => slope * x + intercept).toList();

    // R² = 1 - (sum of squared errors / total variance) — a standard
    // "how good is this fit" score between 0 and 1.
    double ssRes = 0, ssTot = 0;
    for (int i = 0; i < n; i++) {
      ssRes += (ys[i] - predictions[i]) * (ys[i] - predictions[i]);
      ssTot += (ys[i] - meanY) * (ys[i] - meanY);
    }
    final rSquared = ssTot == 0 ? 1.0 : 1 - (ssRes / ssTot);

    return LinearRegressionResult(
      slope: slope,
      intercept: intercept,
      rSquared: rSquared,
      xs: xs,
      ys: ys,
      predictions: predictions,
    );
  }

  static const String pythonCode = r'''
def linear_regression(xs, ys):
    n = len(xs)
    mean_x = sum(xs) / n
    mean_y = sum(ys) / n

    # slope = how much y changes per unit of x
    numerator = sum((xs[i] - mean_x) * (ys[i] - mean_y) for i in range(n))
    denominator = sum((xs[i] - mean_x) ** 2 for i in range(n))
    slope = numerator / denominator if denominator != 0 else 0

    # intercept = where the line crosses the y-axis
    intercept = mean_y - slope * mean_x

    predictions = [slope * x + intercept for x in xs]

    # R^2: how much of y's variation is explained by the line (1.0 = perfect)
    ss_res = sum((ys[i] - predictions[i]) ** 2 for i in range(n))
    ss_tot = sum((y - mean_y) ** 2 for y in ys)
    r_squared = 1 - (ss_res / ss_tot) if ss_tot != 0 else 1.0

    return slope, intercept, r_squared
''';
}
