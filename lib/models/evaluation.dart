import 'dart:math';
import 'dataset.dart';

/// Splits a dataset's ROWS into a training set and a testing set, so we can
/// check accuracy on data the model hasn't seen — the same idea as Weka's
/// "Percentage split" option.
class SplitDataset {
  final Dataset train;
  final Dataset test;
  SplitDataset(this.train, this.test);
}

SplitDataset trainTestSplit(Dataset data, {double trainFraction = 0.8, int seed = 42}) {
  final indices = List.generate(data.rowCount, (i) => i);
  indices.shuffle(Random(seed)); // fixed seed so results are reproducible

  final splitPoint = (data.rowCount * trainFraction).round();
  final trainIdx = indices.sublist(0, splitPoint);
  final testIdx = indices.sublist(splitPoint);

  return SplitDataset(
    Dataset(columns: data.columns, rows: trainIdx.map((i) => data.rows[i]).toList()),
    Dataset(columns: data.columns, rows: testIdx.map((i) => data.rows[i]).toList()),
  );
}

/// A confusion matrix: rows = actual class, columns = predicted class.
/// matrix[actual][predicted] = how many times that happened.
class ConfusionMatrix {
  final List<String> classNames;
  final Map<String, Map<String, int>> matrix;
  final double accuracy;

  ConfusionMatrix(this.classNames, this.matrix, this.accuracy);

  static ConfusionMatrix build(List<String> actual, List<String> predicted) {
    final classNames = {...actual, ...predicted}.toList()..sort();
    final matrix = {for (final a in classNames) a: {for (final p in classNames) p: 0}};

    int correct = 0;
    for (int i = 0; i < actual.length; i++) {
      matrix[actual[i]]![predicted[i]] = matrix[actual[i]]![predicted[i]]! + 1;
      if (actual[i] == predicted[i]) correct++;
    }

    return ConfusionMatrix(classNames, matrix, correct / actual.length);
  }

  static const String pythonCode = r'''
import random

def train_test_split(rows, train_fraction=0.8, seed=42):
    indices = list(range(len(rows)))
    random.Random(seed).shuffle(indices)              # fixed seed = reproducible
    split_point = round(len(rows) * train_fraction)
    train_idx, test_idx = indices[:split_point], indices[split_point:]
    train = [rows[i] for i in train_idx]
    test = [rows[i] for i in test_idx]
    return train, test

def confusion_matrix(actual, predicted):
    classes = sorted(set(actual) | set(predicted))
    matrix = {a: {p: 0 for p in classes} for a in classes}
    correct = 0
    for a, p in zip(actual, predicted):
        matrix[a][p] += 1
        if a == p:
            correct += 1
    accuracy = correct / len(actual)
    return matrix, accuracy
''';
}
