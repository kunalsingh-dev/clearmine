import 'dart:math';
import '../models/dataset.dart';

/// K-MEANS CLUSTERING
///
/// Groups rows into [k] clusters based only on their numeric columns,
/// the same way Weka's "SimpleKMeans" does: start with k random centers,
/// assign every point to its nearest center, move each center to the
/// average of its assigned points, and repeat until nothing changes.
class KMeansResult {
  final List<List<double>> centroids;
  final List<int> assignments; // which cluster each row belongs to
  final int iterations;

  KMeansResult({
    required this.centroids,
    required this.assignments,
    required this.iterations,
  });
}

class KMeans {
  static KMeansResult run(Dataset data, int k, {int maxIterations = 100}) {
    final featureCols = data.columns.where((c) => data.isNumericColumn(c)).toList();

    final points = data.rows
        .map((row) => featureCols
            .map((c) => double.parse(row[data.columns.indexOf(c)].toString()))
            .toList())
        .toList();

    final dims = featureCols.length;
    final rand = Random(42); // fixed seed so results are reproducible for students

    // 1) Pick k random starting points as initial centroids.
    List<List<double>> centroids =
        List.generate(k, (_) => points[rand.nextInt(points.length)].toList());

    List<int> assignments = List.filled(points.length, 0);
    int iteration = 0;

    double distance(List<double> a, List<double> b) {
      double sum = 0;
      for (int d = 0; d < dims; d++) {
        final diff = a[d] - b[d];
        sum += diff * diff; // squared difference (kept as a double)
      }
      return sqrt(sum);
    }

    for (iteration = 0; iteration < maxIterations; iteration++) {
      bool changed = false;

      // 2) Assign every point to its NEAREST centroid.
      for (int i = 0; i < points.length; i++) {
        int bestCluster = 0;
        double bestDist = double.infinity;
        for (int c = 0; c < k; c++) {
          final d = distance(points[i], centroids[c]);
          if (d < bestDist) {
            bestDist = d;
            bestCluster = c;
          }
        }
        if (assignments[i] != bestCluster) changed = true;
        assignments[i] = bestCluster;
      }

      // 3) Move each centroid to the AVERAGE of its assigned points.
      final newCentroids = List.generate(k, (_) => List.filled(dims, 0.0));
      final counts = List.filled(k, 0);
      for (int i = 0; i < points.length; i++) {
        final c = assignments[i];
        counts[c]++;
        for (int d = 0; d < dims; d++) {
          newCentroids[c][d] += points[i][d];
        }
      }
      for (int c = 0; c < k; c++) {
        if (counts[c] > 0) {
          for (int d = 0; d < dims; d++) {
            newCentroids[c][d] /= counts[c];
          }
        } else {
          newCentroids[c] = centroids[c]; // empty cluster keeps its old center
        }
      }
      centroids = newCentroids;

      // 4) Stop early once assignments stop changing.
      if (!changed) break;
    }

    return KMeansResult(centroids: centroids, assignments: assignments, iterations: iteration + 1);
  }

  static const String pythonCode = r'''
import random
import math

def distance(a, b):
    # straight-line (Euclidean) distance between two points
    return math.sqrt(sum((a[d] - b[d]) ** 2 for d in range(len(a))))

def kmeans(points, k, max_iterations=100):
    random.seed(42)                                  # reproducible results
    centroids = random.sample(points, k)              # Step 1: random starting centers
    assignments = [0] * len(points)

    for iteration in range(max_iterations):
        changed = False

        # Step 2: assign every point to its nearest centroid
        for i, p in enumerate(points):
            distances = [distance(p, c) for c in centroids]
            best_cluster = distances.index(min(distances))
            if assignments[i] != best_cluster:
                changed = True
            assignments[i] = best_cluster

        # Step 3: move each centroid to the average of its points
        dims = len(points[0])
        new_centroids = [[0.0] * dims for _ in range(k)]
        counts = [0] * k
        for i, p in enumerate(points):
            c = assignments[i]
            counts[c] += 1
            for d in range(dims):
                new_centroids[c][d] += p[d]
        for c in range(k):
            if counts[c] > 0:
                new_centroids[c] = [v / counts[c] for v in new_centroids[c]]
            else:
                new_centroids[c] = centroids[c]      # keep old center if cluster is empty
        centroids = new_centroids

        # Step 4: stop once nothing changes anymore
        if not changed:
            break

    return centroids, assignments
''';
}
