import 'package:flutter/material.dart';

/// One past run, kept just long enough to show in the History tab.
/// This is intentionally simple (no disk storage) — closing the app clears
/// it, which is fine for a teaching tool where runs are quick to redo.
class RunRecord {
  final String algorithmName;
  final String datasetName;
  final String headline; // one-line summary, e.g. "Accuracy: 94.2%"
  final DateTime when;

  RunRecord({
    required this.algorithmName,
    required this.datasetName,
    required this.headline,
    required this.when,
  });
}

/// A growing list of runs, with ValueNotifier so the History tab rebuilds
/// automatically whenever a new run is added — same pattern as theme_controller.dart.
final ValueNotifier<List<RunRecord>> runHistory = ValueNotifier<List<RunRecord>>([]);

void addRunToHistory(RunRecord record) {
  runHistory.value = [record, ...runHistory.value]; // newest first
}
