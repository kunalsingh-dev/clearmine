# ClearMine — standalone Python package

This is the **exact same algorithm logic** that powers the Flutter app's
"View Python Code" panels — pulled out into real, runnable `.py` files
instead of teaching strings embedded in Dart. Use this if you want to run
the algorithms directly, in a notebook, in a different app, or just study
them without installing Flutter at all.

## Files
- `dataset.py` — CSV loader + Weka-Preprocess-style column summaries
  (numeric min/max/mean, nominal distinct-value counts)
- `naive_bayes.py` — Gaussian Naive Bayes classifier
- `decision_tree.py` — ID3 decision tree classifier
- `knn.py` — k-Nearest Neighbours classifier (scaled features, voting, leave-one-out)
- `kmeans.py` — K-Means clustering
- `linear_regression.py` — single-feature least-squares regression
- `apriori.py` — Apriori association rule mining
- `evaluation.py` — train/test split + confusion matrix
- `visualize.py` — matplotlib charts (histograms, cluster scatter,
  regression line, confusion matrix heatmap) — the only file that needs a
  third-party package
- `cli.py` — ties everything together into one command-line "Explorer"

## Run it
```
pip install -r requirements.txt     # only needed for the chart prompts
python cli.py your_dataset.csv
```
It will print a Preprocess-style summary of your CSV, let you pick an
algorithm, ask for the relevant columns, print the result, and offer to
show a matplotlib chart.

## Using the algorithms directly (e.g. in a notebook)
```python
import dataset, naive_bayes, evaluation

columns, rows = dataset.load_csv("iris.csv")
feature_cols = ["sepal_len", "sepal_wid", "petal_len", "petal_wid"]
labels = [row["species"] for row in rows]
numeric_rows = [{c: float(row[c]) for c in feature_cols} for row in rows]

stats = naive_bayes.summarize_by_class(numeric_rows, labels, feature_cols)
prediction = naive_bayes.predict(stats, numeric_rows[0], feature_cols)
```

## Keeping this in sync with the Flutter app
Each `.py` file here is a verbatim copy of the `pythonCode` string inside
its matching Dart file in `../lib/algorithms/` (e.g. `naive_bayes.py` ↔
`../lib/algorithms/naive_bayes.dart`). If you change the logic in one
place, copy the change to the other so the app's in-UI explanation and
this standalone package don't drift apart.
