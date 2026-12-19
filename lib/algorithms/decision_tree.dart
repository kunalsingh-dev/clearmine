import 'dart:math';
import '../models/dataset.dart';

/// ID3 DECISION TREE (works on categorical/text columns, like Weka's "Id3")
///
/// Builds a tree by repeatedly asking: "which remaining column, if we split
/// on it, gives us the purest groups?" ("purest" = lowest entropy). We keep
/// splitting until every group has one class, or we run out of columns.
class TreeNode {
  final String? splitColumn;   // null if this node is a leaf
  final String? prediction;    // set only on leaf nodes
  final Map<String, TreeNode> children; // value of splitColumn -> child node

  TreeNode.leaf(this.prediction)
      : splitColumn = null,
        children = {};

  TreeNode.branch(this.splitColumn)
      : prediction = null,
        children = {};

  bool get isLeaf => splitColumn == null;
}

class DecisionTree {
  /// Shannon entropy: 0 when a group is perfectly pure (all one class),
  /// higher when the classes are mixed up.
  static double _entropy(List<String> labels) {
    if (labels.isEmpty) return 0;
    final counts = <String, int>{};
    for (final l in labels) {
      counts[l] = (counts[l] ?? 0) + 1;
    }
    double e = 0;
    for (final count in counts.values) {
      final p = count / labels.length;
      e -= p * (log(p) / log(2)); // log base 2
    }
    return e;
  }

  static TreeNode _build(
    List<List<dynamic>> rows,
    List<String> columns,
    String labelColumn,
    List<String> remainingCols,
  ) {
    final labelIdx = columns.indexOf(labelColumn);
    final labels = rows.map((r) => r[labelIdx].toString()).toList();

    // Base case 1: every row already has the same class -> leaf.
    if (labels.toSet().length == 1) {
      return TreeNode.leaf(labels.first);
    }
    // Base case 2: no columns left to split on -> leaf with majority class.
    if (remainingCols.isEmpty) {
      final mostCommon = (labels.toSet().toList()
            ..sort((a, b) =>
                labels.where((l) => l == b).length - labels.where((l) => l == a).length))
          .first;
      return TreeNode.leaf(mostCommon);
    }

    // Pick the column that gives the biggest "information gain"
    // (i.e. reduces entropy the most once we split on it).
    final baseEntropy = _entropy(labels);
    String bestCol = remainingCols.first;
    double bestGain = -1;

    for (final col in remainingCols) {
      final colIdx = columns.indexOf(col);
      final groups = <String, List<String>>{};
      for (int i = 0; i < rows.length; i++) {
        final value = rows[i][colIdx].toString();
        groups.putIfAbsent(value, () => []).add(labels[i]);
      }
      double weightedEntropy = 0;
      for (final groupLabels in groups.values) {
        weightedEntropy += (groupLabels.length / labels.length) * _entropy(groupLabels);
      }
      final gain = baseEntropy - weightedEntropy;
      if (gain > bestGain) {
        bestGain = gain;
        bestCol = col;
      }
    }

    final node = TreeNode.branch(bestCol);
    final colIdx = columns.indexOf(bestCol);
    final nextCols = remainingCols.where((c) => c != bestCol).toList();

    // Split the rows by each value of the chosen column and recurse.
    final groupedRows = <String, List<List<dynamic>>>{};
    for (final row in rows) {
      groupedRows.putIfAbsent(row[colIdx].toString(), () => []).add(row);
    }
    for (final entry in groupedRows.entries) {
      node.children[entry.key] = _build(entry.value, columns, labelColumn, nextCols);
    }
    return node;
  }

  static TreeNode train(Dataset data, String labelColumn) {
    final featureCols = data.columns.where((c) => c != labelColumn).toList();
    return _build(data.rows, data.columns, labelColumn, featureCols);
  }

  /// Walk the tree for one row until we hit a leaf.
  static String predict(TreeNode node, Map<String, dynamic> row) {
    if (node.isLeaf) return node.prediction!;
    final value = row[node.splitColumn].toString();
    final child = node.children[value];
    if (child == null) return "unknown"; // value never seen during training
    return predict(child, row);
  }

  static const String pythonCode = r'''
import math

def entropy(labels):
    # 0 = perfectly pure group (all the same class), higher = more mixed up
    if not labels:
        return 0
    counts = {}
    for label in labels:
        counts[label] = counts.get(label, 0) + 1
    e = 0
    for count in counts.values():
        p = count / len(labels)
        e -= p * math.log2(p)
    return e

def build_tree(rows, label_col, remaining_cols):
    labels = [row[label_col] for row in rows]

    if len(set(labels)) == 1:
        return {"leaf": labels[0]}                       # all one class

    if not remaining_cols:
        most_common = max(set(labels), key=labels.count)  # majority vote
        return {"leaf": most_common}

    base_entropy = entropy(labels)
    best_col, best_gain = remaining_cols[0], -1

    for col in remaining_cols:
        groups = {}
        for row in rows:
            groups.setdefault(row[col], []).append(row[label_col])
        weighted_entropy = sum(
            (len(g) / len(labels)) * entropy(g) for g in groups.values()
        )
        gain = base_entropy - weighted_entropy            # information gain
        if gain > best_gain:
            best_gain, best_col = gain, col

    node = {"split": best_col, "children": {}}
    next_cols = [c for c in remaining_cols if c != best_col]
    groups = {}
    for row in rows:
        groups.setdefault(row[best_col], []).append(row)
    for value, group_rows in groups.items():
        node["children"][value] = build_tree(group_rows, label_col, next_cols)
    return node

def predict(node, row):
    if "leaf" in node:
        return node["leaf"]
    value = row[node["split"]]
    child = node["children"].get(value, None)
    if child is None:
        return "unknown"
    return predict(child, row)
''';
}
