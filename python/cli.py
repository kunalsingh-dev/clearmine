"""
cli.py — the standalone, no-Flutter-needed version of ClearMine's Workbench.

    python cli.py <path-to-csv>

Walks through the same steps the app does: describe the dataset (like
Weka's Preprocess tab), pick an algorithm, pick the relevant column(s), run
it, print the output, and optionally show a matplotlib chart. Everything
here is plain Python 3 — only `visualize.py`'s charts need matplotlib
(`pip install matplotlib`); the algorithms themselves are stdlib-only.
"""
import sys

import dataset
import naive_bayes
import knn
import decision_tree
import kmeans
import linear_regression
import apriori
import evaluation


def ask_choice(prompt, options):
    print(prompt)
    for i, opt in enumerate(options, start=1):
        print(f"  {i}. {opt}")
    while True:
        raw = input("> ").strip()
        if raw.isdigit() and 1 <= int(raw) <= len(options):
            return options[int(raw) - 1]
        print("Please enter a number from the list.")


def run_naive_bayes(columns, rows, target_col):
    feature_cols = [c for c in columns if c != target_col and dataset.is_numeric_column(rows, c)]
    labels = [row[target_col] for row in rows]
    numeric_rows = [{c: float(row[c]) for c in feature_cols} for row in rows]

    split_train, split_test = evaluation.train_test_split(list(zip(numeric_rows, labels)))
    train_rows = [r for r, _ in split_train]
    train_labels = [l for _, l in split_train]
    test_rows = [r for r, _ in split_test]
    test_labels = [l for _, l in split_test]

    stats = naive_bayes.summarize_by_class(train_rows, train_labels, feature_cols)
    predictions = [naive_bayes.predict(stats, row, feature_cols) for row in test_rows]

    matrix, accuracy = evaluation.confusion_matrix(test_labels, predictions)
    print(f"\nTest accuracy: {accuracy * 100:.1f}%  "
          f"(trained on {len(train_rows)} rows, tested on {len(test_rows)})")
    class_names = sorted(set(test_labels) | set(predictions))
    print("Confusion matrix (rows=actual, cols=predicted):")
    print("          " + "  ".join(f"{c:>8}" for c in class_names))
    for a in class_names:
        print(f"{a:>8}  " + "  ".join(f"{matrix[a][p]:>8}" for p in class_names))

    if input("\nShow confusion matrix chart? [y/N] ").lower() == "y":
        import visualize
        visualize.plot_confusion_matrix(matrix, class_names)


def run_knn(columns, rows, target_col):
    feature_cols = [c for c in columns if c != target_col and dataset.is_numeric_column(rows, c)]
    labels = [row[target_col] for row in rows]
    numeric_rows = [{c: float(row[c]) for c in feature_cols} for row in rows]

    k = int(ask_choice("Number of neighbours (k):", ["1", "3", "5", "7", "9"]))

    split_train, split_test = evaluation.train_test_split(list(zip(numeric_rows, labels)))
    train_rows = [r for r, _ in split_train]
    train_labels = [l for _, l in split_train]
    test_rows = [r for r, _ in split_test]
    test_labels = [l for _, l in split_test]

    model = knn.fit(train_rows, train_labels, feature_cols)
    predictions = [knn.predict(model, row, k) for row in test_rows]

    matrix, accuracy = evaluation.confusion_matrix(test_labels, predictions)
    print(f"\nTest accuracy: {accuracy * 100:.1f}%  (k={k}, "
          f"trained on {len(train_rows)} rows, tested on {len(test_rows)})")
    class_names = sorted(set(test_labels) | set(predictions))
    print("Confusion matrix (rows=actual, cols=predicted):")
    print("          " + "  ".join(f"{c:>8}" for c in class_names))
    for a in class_names:
        print(f"{a:>8}  " + "  ".join(f"{matrix[a][p]:>8}" for p in class_names))

    full_model = knn.fit(numeric_rows, labels, feature_cols)
    loo = knn.leave_one_out_accuracy(full_model, numeric_rows, k)
    print(f"Leave-one-out accuracy on all rows: {loo * 100:.1f}%")


def run_decision_tree(columns, rows, target_col):
    feature_cols = [c for c in columns if c != target_col]
    split_train, split_test = evaluation.train_test_split(rows)

    tree = decision_tree.build_tree(split_train, target_col, feature_cols)
    predictions = [decision_tree.predict(tree, row) for row in split_test]
    actual = [row[target_col] for row in split_test]

    matrix, accuracy = evaluation.confusion_matrix(actual, predictions)
    print(f"\nTest accuracy: {accuracy * 100:.1f}%  "
          f"(trained on {len(split_train)} rows, tested on {len(split_test)})")
    print(f"Root split: {tree.get('split', '(single leaf — ' + str(tree.get('leaf')) + ')')}")

    class_names = sorted(set(actual) | set(predictions))
    if input("\nShow confusion matrix chart? [y/N] ").lower() == "y":
        import visualize
        visualize.plot_confusion_matrix(matrix, class_names)


def run_kmeans(columns, rows):
    numeric_cols = [c for c in columns if dataset.is_numeric_column(rows, c)]
    if len(numeric_cols) < 2:
        print("Need at least 2 numeric columns for K-Means.")
        return
    k = int(input("Number of clusters (k): ") or "3")
    points = [[float(row[c]) for c in numeric_cols] for row in rows]

    centroids, assignments = kmeans.kmeans(points, k)
    print(f"\nConverged with {k} clusters.")
    for c in range(k):
        count = assignments.count(c)
        print(f"  Cluster {c}: {count} points, centroid = "
              f"{[round(v, 2) for v in centroids[c]]}")

    if input("\nShow cluster scatter chart (first two numeric columns)? [y/N] ").lower() == "y":
        import visualize
        xs = [p[0] for p in points]
        ys = [p[1] for p in points]
        visualize.plot_clusters(xs, ys, assignments, numeric_cols[0], numeric_cols[1])


def run_linear_regression(columns, rows):
    numeric_cols = [c for c in columns if dataset.is_numeric_column(rows, c)]
    feature_col = ask_choice("Feature column (the predictor):", numeric_cols)
    target_col = ask_choice("Target column (what to predict):",
                             [c for c in numeric_cols if c != feature_col])

    xs = [float(row[feature_col]) for row in rows]
    ys = [float(row[target_col]) for row in rows]
    slope, intercept, r_squared = linear_regression.linear_regression(xs, ys)
    print(f"\ny = {slope:.3f} * x + {intercept:.3f}")
    print(f"R-squared (fit quality, 0-1): {r_squared:.3f}")

    if input("\nShow regression line chart? [y/N] ").lower() == "y":
        import visualize
        visualize.plot_regression_line(xs, ys, slope, intercept, feature_col, target_col)


def run_apriori(columns, rows):
    print("Pick 2+ columns to treat as \"items\" (comma-separated numbers):")
    for i, c in enumerate(columns, start=1):
        print(f"  {i}. {c}")
    raw = input("> ")
    indices = [int(x.strip()) - 1 for x in raw.split(",") if x.strip().isdigit()]
    item_cols = [columns[i] for i in indices if 0 <= i < len(columns)]

    transactions = []
    for row in rows:
        items = set()
        for col in item_cols:
            v = str(row[col]).strip().lower()
            if v and v not in ("0", "false", "no"):
                items.add(col)
        transactions.append(items)

    rules = apriori.apriori(transactions, item_cols)
    print(f"\n{len(rules)} rule(s) found (support >= 0.3, confidence >= 0.6)")
    for antecedent, consequent, support, confidence in rules[:15]:
        print(f"  IF {', '.join(antecedent)}  ->  THEN {', '.join(consequent)}   "
              f"(support {support*100:.0f}%, confidence {confidence*100:.0f}%)")


def main():
    if len(sys.argv) < 2:
        print("Usage: python cli.py <path-to-csv>")
        return

    columns, rows = dataset.load_csv(sys.argv[1])
    print("=" * 60)
    dataset.describe(columns, rows)
    print("=" * 60)

    algo = ask_choice("\nChoose an algorithm:", [
        "Naive Bayes", "Decision Tree", "k-Nearest Neighbours", "K-Means", "Linear Regression", "Apriori (rules)"
    ])

    if algo in ("Naive Bayes", "Decision Tree", "k-Nearest Neighbours"):
        target_col = ask_choice("Target column (what to predict):", columns)

    if algo == "Naive Bayes":
        run_naive_bayes(columns, rows, target_col)
    elif algo == "Decision Tree":
        run_decision_tree(columns, rows, target_col)
    elif algo == "k-Nearest Neighbours":
        run_knn(columns, rows, target_col)
    elif algo == "K-Means":
        run_kmeans(columns, rows)
    elif algo == "Linear Regression":
        run_linear_regression(columns, rows)
    elif algo == "Apriori (rules)":
        run_apriori(columns, rows)


if __name__ == "__main__":
    main()
