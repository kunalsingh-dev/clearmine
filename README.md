# ClearMine — v0.6

> **Continuing this elsewhere?** See `CONTINUE_PROMPT.md` — a self-contained
> brief you can paste into Claude Code, ChatGPT, Cursor, or any other
> AI/IDE to pick the project back up with full context.

> **Want the algorithms without Flutter at all?** See `python/README.md` —
> every algorithm also exists as a plain, runnable `.py` file (not just the
> teaching strings shown in-app), plus a CLI and matplotlib charts.

A modern, cross-platform reimagining of Weka: load a CSV, run a data-mining
algorithm, and see the exact equivalent Python code line-by-line.

## Why Flutter
One Dart codebase builds to:
- **Windows/macOS/Linux** → a native desktop app (the ".exe"-style target)
- **Android** → a `.apk`
- **iOS** → a `.ipa` (needs a Mac + Apple Developer account to sign/run)

Algorithms run natively in Dart for speed and offline use. The Python code
shown in-app is a teaching companion, not what actually executes — so it
works identically on a phone with no Python installed.

## Building the Android APK (no Flutter install needed)
1. Push this folder to a GitHub repository (branch `main`).
2. Open the **Actions** tab, choose **Build Android APK**, press **Run workflow**.
3. After about 5 to 10 minutes, open the finished run and download **ClearMine-apk**. Unzip it to get `ClearMine.apk`, copy it to your phone and install it (allow "install from unknown sources").
4. To publish a release: `git tag v0.6.0 && git push --tags`. The APK is attached to a GitHub Release automatically.

This APK is signed with Flutter's debug key, which is fine for testing and sharing. Before Play Store use, create your own signing key and add it to GitHub secrets.

## What's new in v0.6 — brand, splash screen and k-NN
- **ClearMine logo** (`lib/widgets/clearmine_logo.dart`): the mark is a ring
  open on the right, made of three arcs (cyan, blue, violet) with a diamond
  in the gap, drawn with `CustomPainter` on a 100-unit grid. `ClearMineMark`
  takes a `progress` value (0 to 1) so it can animate, and `ClearMineWordmark`
  sets Light "Clear" + Bold "Mine". The arc angles are deliberately uneven;
  do not tidy them.
- **Splash screen** (`lib/screens/splash_screen.dart`): about 3 seconds on
  start. Arcs draw in, the diamond pops in, the name fades in, a progress bar
  fills with a status line, then it fades into the app (`_SplashGate` in
  `main.dart`). Always dark, whatever the system theme.
- **Light / dark / system mode** (`themeModeNotifier` in `lib/theme_controller.dart`):
  a one-tap sun/moon button in the app bar, and a System/Light/Dark switch in
  Settings. Default colour is now ClearMine blue (#3B55E6); dark background is
  Obsidian night (#050712), light is #F4F6FB.
- **Numbered Workbench steps**: "1. Data" and "2. Model & settings" headings.
- **k-Nearest Neighbours** (`lib/algorithms/knn.dart`, `python/knn.py`): new
  classifier (Weka's IBk). Columns are scaled to 0..1, the k closest training
  rows vote, ties go to the closest neighbour. Workbench has a +/- stepper for
  k (odd values 1 to 15). With the train/test switch on you get a confusion
  matrix; off, you get leave-one-out accuracy. Also added to `python/cli.py`.

## What's new in v0.5 — desktop layout + inline code explanations
- **Desktop layout** (`lib/screens/main_shell.dart`): below ~700px window
  width you get the phone bottom-tab bar as before; at or above it, the
  shell switches to a left **NavigationRail** sidebar instead (and widens
  into a labeled rail past ~900px) — the standard desktop-app pattern,
  since a mouse doesn't need bottom-of-screen targets the way a thumb does.
  Every tab's content is also capped at a readable ~640px width on wide
  windows instead of stretching edge-to-edge.
- **Inline code explain toggle** (`lib/widgets/code_explainer.dart`): the
  result screen's code panel is always visible now (no more
  show/hide button) and has its own **"Inline explain" switch**. Off, you
  see plain Python. On, every line that ends in a `# comment` gets a small
  highlighted explanation bubble underneath it — reusing the comments
  already written into each algorithm's `pythonCode`, so there's one
  source of truth instead of a second explanation list to maintain.
- The Output card and the Python code panel now sit on the same results
  screen under clear "Output" / "Python code" labels, instead of code
  being hidden behind a button.

## What's new in v0.4 — touch-first, not mouse-first
The Workbench screen no longer uses desktop-style `DropdownButton`s (small
hit targets built for a mouse pointer). Everything is now a big row you tap:
- **`lib/widgets/picker_row.dart`** — `PickerRow` (a full-width row showing
  the current choice) + `pickFromList()`, which opens a full-size bottom
  sheet of large list rows instead of a cramped dropdown menu
- **Algorithm picker** — tapping the "Algorithm" row opens `pickAlgorithm()`,
  a sheet of big icon + title + one-line-description cards (all 5 options
  visible and easy to hit), replacing the old row of small chips
- **Cluster count** — a plain **−/+** stepper (`lib/screens/workbench_screen.dart`)
  instead of a draggable `Slider`, since steppers are far easier to hit
  precisely with a thumb than a slider track
- The Algorithm enum moved to `lib/models/algorithm.dart` (with a small
  catalog of icon/title/description per algorithm) so both the Workbench
  and the picker sheet can share it

## What's new in v0.3 — a real tabbed app
Previously everything lived on one long scrolling page. Now there's a proper
bottom-tab shell (`lib/screens/main_shell.dart`):
- **Workbench** — the load/configure/run flow from before (`workbench_screen.dart`)
- **History** — every run this session, newest first, with a one-line result
  summary (`history_screen.dart`, backed by `run_history.dart`)
- **Settings** — the theme color picker now lives here instead of a corner
  icon, plus an About card (`settings_screen.dart`)

Switching tabs uses an `IndexedStack`, so your loaded dataset and chosen
algorithm stay put on the Workbench tab while you check History or Settings.

## What's in v0.2
**Algorithms**
- Naive Bayes (Gaussian) — `lib/algorithms/naive_bayes.dart`
- Decision Tree (ID3) — `lib/algorithms/decision_tree.dart`
- K-Means clustering — `lib/algorithms/kmeans.dart`
- Linear Regression — `lib/algorithms/linear_regression.dart`
- Apriori association rules — `lib/algorithms/apriori.dart`

Every algorithm file ends with a `pythonCode` string: the same logic,
written in plain annotated Python, shown in-app via "View Python Code".

**Evaluation**
- 80/20 train/test split + confusion matrix — `lib/models/evaluation.dart`
  (toggle it on/off per run for Naive Bayes / Decision Tree)

**UI**
- Modern Material 3 design, light/dark theme (`lib/main.dart`)
- Home screen: load CSV → pick algorithm → configure columns → Run (`lib/screens/home_screen.dart`)
- Result screen: metrics, a hand-drawn scatter chart for clusters/regression,
  a color-coded confusion matrix table, and the Python code panel
  (`lib/screens/result_screen.dart`)
- **Theme color picker** (palette icon, top right) — tap a swatch to re-skin
  the whole app instantly (`lib/widgets/color_picker.dart`, `lib/theme_controller.dart`)
- Scatter chart (`lib/widgets/scatter_chart.dart`) and confusion matrix table
  (`lib/widgets/confusion_matrix_table.dart`) are both hand-written with
  Flutter's `CustomPainter`/widgets — no charting library, so the drawing
  code stays short enough to read in one sitting.

## Setup
1. Install the Flutter SDK: https://docs.flutter.dev/get-started/install
2. From this folder:
   ```
   flutter pub get
   ```
3. Run it on whatever device/emulator you have attached:
   ```
   flutter run
   ```

## Building release artifacts

**Windows exe**
```
flutter config --enable-windows-desktop
flutter build windows
```
Output: `build/windows/x64/runner/Release/`

**Android APK**
```
flutter build apk --release
```
Output: `build/app/outputs/flutter-apk/app-release.apk`

**iOS** (requires macOS + Xcode)
```
flutter build ios --release
```
Then open `ios/Runner.xcworkspace` in Xcode to archive/sign.

## Roadmap ideas for v3 (not built yet — say the word and I'll add these)
- Logistic Regression / multi-feature regression
- A rendered tree diagram for the Decision Tree (not just text)
- Export results as CSV/PDF
- Full HSV color wheel in the theme picker (currently a curated swatch set)
- k-NN and Linear SVM classifiers
