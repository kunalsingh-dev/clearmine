import 'package:flutter/material.dart';
import '../models/dataset.dart';
import '../models/evaluation.dart';
import '../algorithms/naive_bayes.dart';
import '../algorithms/kmeans.dart';
import '../algorithms/knn.dart';
import '../algorithms/decision_tree.dart';
import '../algorithms/linear_regression.dart';
import '../algorithms/apriori.dart';
import '../widgets/scatter_chart.dart';
import '../widgets/confusion_matrix_table.dart';
import '../widgets/code_explainer.dart';
import '../run_history.dart';
import '../models/algorithm.dart';

class ResultScreen extends StatefulWidget {
  final Dataset dataset;
  final String? targetColumn;
  final String? featureColumn;
  final List<String> itemColumns;
  final Algorithm algorithm;
  final int k;
  final int neighbors; // k for k-NN
  final bool useTrainTestSplit;

  const ResultScreen({
    super.key,
    required this.dataset,
    required this.targetColumn,
    required this.featureColumn,
    required this.itemColumns,
    required this.algorithm,
    required this.k,
    this.neighbors = 3,
    required this.useTrainTestSplit,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _recorded = false; // guards against logging this run more than once

  @override
  Widget build(BuildContext context) {
    late Widget resultWidget;
    late String pythonCode;
    late String title;
    late String headline; // one-line summary for the History tab
    final accentPalette = [
      Theme.of(context).colorScheme.primary,
      Theme.of(context).colorScheme.secondary,
      Theme.of(context).colorScheme.tertiary,
      Colors.orange,
      Colors.teal,
      Colors.pink,
      Colors.brown,
      Colors.indigo,
    ];

    switch (widget.algorithm) {
      // ---------------- NAIVE BAYES ----------------
      case Algorithm.naiveBayes:
        title = 'Naive Bayes';
        pythonCode = '${NaiveBayes.pythonCode}\n\n# --- evaluation helpers ---\n${ConfusionMatrix.pythonCode}';
        if (widget.useTrainTestSplit) {
          final split = trainTestSplit(widget.dataset);
          // Learn stats ONLY from the training rows...
          final trained = NaiveBayes.run(split.train, widget.targetColumn!);
          final featureCols = split.test.columns
              .where((c) => c != widget.targetColumn && split.test.isNumericColumn(c))
              .toList();
          // ...then predict each held-out test row using those training stats.
          final actual = <String>[];
          final predicted = <String>[];
          for (final row in split.test.rows) {
            final rowMap = {
              for (final c in split.test.columns) c: row[split.test.columns.indexOf(c)]
            };
            actual.add(rowMap[widget.targetColumn].toString());
            predicted.add(NaiveBayes.predictRow(trained.stats, rowMap, featureCols));
          }
          final cm = ConfusionMatrix.build(actual, predicted);
          headline = 'Test accuracy: ${(cm.accuracy * 100).toStringAsFixed(1)}%';
          resultWidget = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Trained on ${split.train.rowCount} rows, tested on ${split.test.rowCount} rows',
                  style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 12),
              ConfusionMatrixTable(matrix: cm),
            ],
          );
        } else {
          final result = NaiveBayes.run(widget.dataset, widget.targetColumn!);
          headline = 'Training accuracy: ${(result.trainAccuracy * 100).toStringAsFixed(1)}%';
          resultWidget = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Training accuracy: ${(result.trainAccuracy * 100).toStringAsFixed(1)}%',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              const Text('Learned mean/std per class:'),
              const SizedBox(height: 8),
              ...result.stats.entries.map((e) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text('${e.key}: '
                        '${e.value.entries.map((f) => "${f.key}=(μ${f.value[0].toStringAsFixed(2)}, σ${f.value[1].toStringAsFixed(2)})").join(", ")}'),
                  )),
            ],
          );
        }
        break;

      // ---------------- DECISION TREE ----------------
      case Algorithm.decisionTree:
        title = 'Decision Tree (ID3)';
        pythonCode = '${DecisionTree.pythonCode}\n\n# --- evaluation helpers ---\n${ConfusionMatrix.pythonCode}';
        if (widget.useTrainTestSplit) {
          final split = trainTestSplit(widget.dataset);
          final tree = DecisionTree.train(split.train, widget.targetColumn!);
          final actual = <String>[];
          final predicted = <String>[];
          for (final row in split.test.rows) {
            final rowMap = {
              for (final c in split.test.columns) c: row[split.test.columns.indexOf(c)]
            };
            actual.add(rowMap[widget.targetColumn].toString());
            predicted.add(DecisionTree.predict(tree, rowMap));
          }
          final cm = ConfusionMatrix.build(actual, predicted);
          headline = 'Test accuracy: ${(cm.accuracy * 100).toStringAsFixed(1)}%';
          resultWidget = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Trained on ${split.train.rowCount} rows, tested on ${split.test.rowCount} rows',
                  style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 12),
              ConfusionMatrixTable(matrix: cm),
            ],
          );
        } else {
          final tree = DecisionTree.train(widget.dataset, widget.targetColumn!);
          headline = 'Tree built (split on ${tree.splitColumn ?? "single leaf"})';
          resultWidget = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                  'Tree built. First split on: ${tree.splitColumn ?? "(leaf: ${tree.prediction})"}',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              Text('Branches at root: ${tree.children.keys.join(", ")}'),
            ],
          );
        }
        break;

      // ---------------- K-NEAREST NEIGHBOURS ----------------
      case Algorithm.knn:
        title = 'k-Nearest Neighbours';
        pythonCode = '${Knn.pythonCode}\n\n# --- evaluation helpers ---\n${ConfusionMatrix.pythonCode}';
        if (widget.useTrainTestSplit) {
          final split = trainTestSplit(widget.dataset);
          // "Training" = remembering the training rows only.
          final model = Knn.train(split.train, widget.targetColumn!);
          final actual = <String>[];
          final predicted = <String>[];
          for (final row in split.test.rows) {
            final rowMap = {
              for (final c in split.test.columns) c: row[split.test.columns.indexOf(c)]
            };
            actual.add(rowMap[widget.targetColumn].toString());
            predicted.add(Knn.predictRow(model, rowMap, widget.neighbors));
          }
          final cm = ConfusionMatrix.build(actual, predicted);
          headline = 'k=${widget.neighbors}, test accuracy: ${(cm.accuracy * 100).toStringAsFixed(1)}%';
          resultWidget = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                  'k = ${widget.neighbors}. Remembered ${split.train.rowCount} rows, tested on ${split.test.rowCount} rows',
                  style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 12),
              ConfusionMatrixTable(matrix: cm),
            ],
          );
        } else {
          final model = Knn.train(widget.dataset, widget.targetColumn!);
          final acc = Knn.leaveOneOutAccuracy(model, widget.dataset, widget.neighbors);
          headline = 'k=${widget.neighbors}, leave-one-out accuracy: ${(acc * 100).toStringAsFixed(1)}%';
          resultWidget = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Leave-one-out accuracy: ${(acc * 100).toStringAsFixed(1)}%',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text('Each row was classified by its ${widget.neighbors} closest OTHER rows.',
                  style: Theme.of(context).textTheme.bodySmall),
            ],
          );
        }
        break;

      // ---------------- K-MEANS ----------------
      case Algorithm.kMeans:
        title = 'K-Means Clustering';
        pythonCode = KMeans.pythonCode;
        final result = KMeans.run(widget.dataset, widget.k);
        headline = '${widget.k} clusters, ${result.iterations} iterations';
        final numericCols =
            widget.dataset.columns.where((c) => widget.dataset.isNumericColumn(c)).toList();
        final counts = <int, int>{};
        for (final a in result.assignments) {
          counts[a] = (counts[a] ?? 0) + 1;
        }
        resultWidget = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Converged in ${result.iterations} iterations',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            ...counts.entries.map((e) => Text('Cluster ${e.key}: ${e.value} points')),
            if (numericCols.length >= 2) ...[
              const SizedBox(height: 16),
              Text('${numericCols[0]} vs ${numericCols[1]}',
                  style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 8),
              ScatterChart(
                xs: widget.dataset
                    .column(numericCols[0])
                    .map((v) => double.parse(v.toString()))
                    .toList(),
                ys: widget.dataset
                    .column(numericCols[1])
                    .map((v) => double.parse(v.toString()))
                    .toList(),
                clusterIds: result.assignments,
                clusterColors: accentPalette,
              ),
            ],
          ],
        );
        break;

      // ---------------- LINEAR REGRESSION ----------------
      case Algorithm.linearRegression:
        title = 'Linear Regression';
        pythonCode = LinearRegression.pythonCode;
        final result =
            LinearRegression.run(widget.dataset, widget.featureColumn!, widget.targetColumn!);
        headline = 'R² = ${result.rSquared.toStringAsFixed(3)}';
        resultWidget = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
                'y = ${result.slope.toStringAsFixed(3)} · x + ${result.intercept.toStringAsFixed(3)}',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text('R² (fit quality, 0–1): ${result.rSquared.toStringAsFixed(3)}'),
            const SizedBox(height: 16),
            Text('${widget.featureColumn} (x) vs ${widget.targetColumn} (y)',
                style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            ScatterChart(
              xs: result.xs,
              ys: result.ys,
              clusterIds: List.filled(result.xs.length, 0), // single color: all one "cluster"
              clusterColors: [Theme.of(context).colorScheme.primary],
            ),
          ],
        );
        break;

      // ---------------- APRIORI ----------------
      case Algorithm.apriori:
        title = 'Apriori (Association Rules)';
        pythonCode = Apriori.pythonCode;
        final rules = Apriori.run(widget.dataset, widget.itemColumns);
        headline = '${rules.length} rule(s) found';
        resultWidget = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${rules.length} rule(s) found (support ≥ 0.3, confidence ≥ 0.6)',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            if (rules.isEmpty)
              const Text('No rules met the thresholds — try different item columns.'),
            ...rules.take(15).map((r) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                      'IF ${r.antecedent.join(" & ")}  →  THEN ${r.consequent.join(", ")}   '
                      '(support ${(r.support * 100).toStringAsFixed(0)}%, '
                      'confidence ${(r.confidence * 100).toStringAsFixed(0)}%)'),
                )),
          ],
        );
        break;
    }

    if (!_recorded) {
      _recorded = true;
      // Defer the write until after this build finishes, so we're not
      // mutating a ValueNotifier (which other widgets listen to) mid-build.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        addRunToHistory(RunRecord(
          algorithmName: title,
          datasetName: 'Loaded dataset (${widget.dataset.rowCount} rows)',
          headline: headline,
          when: DateTime.now(),
        ));
      });
    }

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Output', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Card(
                child: Padding(padding: const EdgeInsets.all(16), child: resultWidget),
              ),
              const SizedBox(height: 20),
              PythonCodeExplainer(code: pythonCode),
            ],
          ),
        ),
      ),
    );
  }
}
