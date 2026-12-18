# Continuation prompt — paste this into Claude Code, ChatGPT, Cursor, or any other AI/IDE

I'm building **ClearMine** — a modern, cross-platform reimagining of Weka
(the data-mining tool). Continue the project described below.

## What it is
- One Flutter codebase → builds to Windows/macOS/Linux desktop, Android
  APK, and iOS — all from `lib/`.
- A matching **standalone Python package** in `python/` with the exact
  same algorithm logic as plain, runnable `.py` files (not just UI
  strings) — see `python/README.md`.
- Every algorithm screen in the app shows its Python equivalent with an
  "Inline explain" toggle that surfaces the code's own `# comments` as
  highlighted tooltips under each line — reusing one source of truth
  instead of maintaining a separate explanation list.

## Stack & conventions
- Flutter, Material 3, `ColorScheme.fromSeed` (user-pickable seed color in
  Settings tab, `lib/theme_controller.dart`).
- No heavy dependencies by design: no charting library (charts are
  hand-drawn `CustomPainter`), no state-management package (plain
  `ValueNotifier` for theme + run history), no dataframe library in Python
  (stdlib `csv` + plain dicts).
- Every algorithm file ends with a `pythonCode` string: real, runnable,
  heavily-commented Python that mirrors the Dart logic line-for-line. Keep
  these two in sync if you change the algorithm (see
  `python/README.md`'s "Keeping this in sync" section).
- UI is touch-first: no desktop-style dropdowns. Column/option pickers are
  big tappable rows (`lib/widgets/picker_row.dart`) that open full-size
  bottom sheets. Steppers (−/+) instead of sliders for small integer
  choices.
- Responsive shell (`lib/screens/main_shell.dart`): bottom tab bar under
  ~700px window width, a left `NavigationRail` sidebar at or above it
  (true desktop pattern, not a stretched phone UI).

## Current file structure
```
clearmine/
  pubspec.yaml
  README.md                    — full version history / changelog
  lib/
    main.dart                  — app entry, theme
    theme_controller.dart      — ValueNotifier<Color> + preset palette
    run_history.dart           — in-memory run log (ValueNotifier<List<RunRecord>>)
    models/
      algorithm.dart           — Algorithm enum + AlgorithmInfo catalog (icon/title/subtitle)
      dataset.dart             — CSV loader
      evaluation.dart          — train/test split + confusion matrix (+ pythonCode)
    algorithms/
      naive_bayes.dart, decision_tree.dart, knn.dart, kmeans.dart,
      linear_regression.dart, apriori.dart
      — each: Dart implementation + static pythonCode string
    screens/
      main_shell.dart          — responsive nav shell (rail vs bottom bar)
      workbench_screen.dart    — load CSV → pick algorithm → configure → run
      result_screen.dart       — Output card + PythonCodeExplainer
      history_screen.dart      — past runs list
      settings_screen.dart     — theme color grid + About
      splash_screen.dart       — animated start-up screen (logo + progress bar)
    widgets/
      picker_row.dart          — PickerRow + pickFromList() + pickAlgorithm() sheets
      code_explainer.dart      — PythonCodeExplainer (plain/inline-explain toggle)
      scatter_chart.dart       — CustomPainter scatter plot
      clearmine_logo.dart      — ClearMineMark (animatable logo) + ClearMineWordmark
      confusion_matrix_table.dart
  python/
    dataset.py, naive_bayes.py, decision_tree.py, knn.py, kmeans.py,
    linear_regression.py, apriori.py, evaluation.py
    visualize.py                — matplotlib charts
    cli.py                      — standalone command-line version of the Workbench
    README.md, requirements.txt
```

## What's already built (v0.6)
1. Naive Bayes, Decision Tree (ID3), k-NN, K-Means, Linear Regression, Apriori —
   both in Flutter/Dart and as standalone Python.
2. 80/20 train/test split + confusion matrix for the two classifiers.
3. Hand-drawn scatter chart (clusters, regression fit) and a color-coded
   confusion matrix table.
4. Theme color picker (Settings tab).
5. Tabbed shell: Workbench / History / Settings, responsive to desktop
   vs phone width.
6. Touch-first pickers (no dropdowns/sliders) on Workbench.
7. Inline Python-code explain toggle on the result screen.
8. Standalone Python CLI (`python/cli.py`) mirroring the whole flow,
   verified to run end-to-end against a sample CSV for all 5 algorithms.

## Known rough edges / open items
- Decision Tree (ID3) treats numeric columns as plain nominal values
  (no binary-split thresholding), so it can perform poorly on datasets
  with continuous features and few rows — a real improvement would be
  adding a numeric-threshold split option.
- K-Means can produce an empty cluster on small/unlucky datasets (the
  code already handles it by keeping the old centroid, but a smarter
  re-seeding strategy would be nicer).
- No persistence: run history and loaded datasets vanish when the app or
  CLI session closes.

## Natural next steps (pick whichever the user wants)
- Logistic Regression / multi-feature regression
- Render the Decision Tree as an actual tree diagram, not text
- Export results as CSV/PDF
- A full HSV color wheel instead of the curated swatch grid
- Linear SVM classifier
- Persist run history and recent datasets to disk (desktop) / local
  storage (mobile)
- Numeric-threshold splitting for the Decision Tree

When continuing: read the existing file before editing it, keep the
teaching-first style (short functions, heavy comments, no clever one-liners
that are hard for a student to trace), and if you touch an algorithm's
logic, update both the Dart file's `pythonCode` string AND the matching
`python/*.py` file so they don't drift apart.
