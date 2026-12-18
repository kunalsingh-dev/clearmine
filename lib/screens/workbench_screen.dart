import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../models/dataset.dart';
import '../models/algorithm.dart';
import '../widgets/picker_row.dart';
import 'result_screen.dart';

/// The "Workbench" tab: load a CSV, choose an algorithm, configure it, run it.
/// Built to need as few precise taps as possible — big rows that open
/// full-size picker sheets, a +/- stepper instead of a slider, and only the
/// options that are actually relevant to the chosen algorithm are shown.
class WorkbenchScreen extends StatefulWidget {
  const WorkbenchScreen({super.key});

  @override
  State<WorkbenchScreen> createState() => _WorkbenchScreenState();
}

class _WorkbenchScreenState extends State<WorkbenchScreen> {
  Dataset? _dataset;
  String? _fileName;
  String? _targetColumn;
  String? _featureColumn;
  final Set<String> _itemColumns = {};
  Algorithm _algorithm = Algorithm.naiveBayes;
  int _k = 3;
  int _neighbors = 3; // k for k-NN (how many neighbours vote)
  bool _useTrainTestSplit = true;

  bool get _isClassifier =>
      _algorithm == Algorithm.naiveBayes ||
      _algorithm == Algorithm.decisionTree ||
      _algorithm == Algorithm.knn;

  AlgorithmInfo get _currentAlgorithmInfo =>
      algorithmCatalog.firstWhere((a) => a.value == _algorithm);

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv'],
    );
    if (result == null || result.files.single.path == null) return;

    final path = result.files.single.path!;
    final ds = await Dataset.fromCsvFile(path);
    setState(() {
      _dataset = ds;
      _fileName = result.files.single.name;
      _targetColumn = ds.columns.last;
      _featureColumn = ds.columns.length > 1 ? ds.columns[ds.columns.length - 2] : null;
      _itemColumns
        ..clear()
        ..addAll(ds.columns);
    });
  }

  bool get _canRun {
    if (_dataset == null) return false;
    switch (_algorithm) {
      case Algorithm.linearRegression:
        return _featureColumn != null && _targetColumn != null;
      case Algorithm.apriori:
        return _itemColumns.length >= 2;
      default:
        return _targetColumn != null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ds = _dataset;

    return SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
          // --- Dataset ---
          if (ds == null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Icon(Icons.table_chart_outlined,
                        size: 36, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(height: 12),
                    const Text('Load a dataset to get started',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton.icon(
                        onPressed: _pickFile,
                        icon: const Icon(Icons.upload_file),
                        label: const Text('Choose CSV file'),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            const _StepHeader('1. Data'),
            PickerRow(
              icon: Icons.table_chart_outlined,
              label: 'Dataset',
              value: '$_fileName  ·  ${ds.rowCount} rows',
              onTap: _pickFile,
            ),
            const SizedBox(height: 14),

            // --- Algorithm: one big tappable row, opens a card picker ---
            const _StepHeader('2. Model & settings'),
            PickerRow(
              icon: Icons.science_outlined,
              label: 'Algorithm',
              value: _currentAlgorithmInfo.title,
              onTap: () async {
                final picked = await pickAlgorithm(context, _algorithm);
                if (picked != null) setState(() => _algorithm = picked);
              },
            ),
            const SizedBox(height: 14),

            // --- Only the settings relevant to this algorithm ---
            if (_isClassifier || _algorithm == Algorithm.linearRegression) ...[
              PickerRow(
                icon: Icons.flag_outlined,
                label: _algorithm == Algorithm.linearRegression
                    ? 'Target (numeric, what to predict)'
                    : 'Target (what to predict)',
                value: _targetColumn ?? 'Choose a column',
                onTap: () async {
                  final picked = await pickFromList(context,
                      title: 'Target column', options: ds.columns, current: _targetColumn);
                  if (picked != null) setState(() => _targetColumn = picked);
                },
              ),
              const SizedBox(height: 14),
            ],

            if (_algorithm == Algorithm.linearRegression) ...[
              PickerRow(
                icon: Icons.input,
                label: 'Feature (the predictor)',
                value: _featureColumn ?? 'Choose a column',
                onTap: () async {
                  final options = ds.columns.where((c) => c != _targetColumn).toList();
                  final picked = await pickFromList(context,
                      title: 'Feature column', options: options, current: _featureColumn);
                  if (picked != null) setState(() => _featureColumn = picked);
                },
              ),
              const SizedBox(height: 14),
            ],

            if (_algorithm == Algorithm.knn) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text('Neighbours that vote (k)',
                          style: TextStyle(fontSize: 12, color: Theme.of(context).hintColor)),
                    ),
                    IconButton.filledTonal(
                      onPressed: _neighbors > 1 ? () => setState(() => _neighbors -= 2) : null,
                      icon: const Icon(Icons.remove),
                    ),
                    SizedBox(
                      width: 32,
                      child: Text('$_neighbors',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    ),
                    IconButton.filledTonal(
                      onPressed: _neighbors < 15 ? () => setState(() => _neighbors += 2) : null,
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],

            if (_algorithm == Algorithm.kMeans) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text('Number of clusters',
                          style: TextStyle(fontSize: 12, color: Theme.of(context).hintColor)),
                    ),
                    IconButton.filledTonal(
                      onPressed: _k > 2 ? () => setState(() => _k--) : null,
                      icon: const Icon(Icons.remove),
                    ),
                    SizedBox(
                      width: 32,
                      child: Text('$_k',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    ),
                    IconButton.filledTonal(
                      onPressed: _k < 8 ? () => setState(() => _k++) : null,
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],

            if (_algorithm == Algorithm.apriori) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Which columns count as "items"? (pick 2+)',
                        style: TextStyle(fontSize: 12, color: Theme.of(context).hintColor)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: ds.columns.map((c) {
                        return FilterChip(
                          label: Text(c),
                          selected: _itemColumns.contains(c),
                          onSelected: (sel) => setState(() {
                            if (sel) {
                              _itemColumns.add(c);
                            } else {
                              _itemColumns.remove(c);
                            }
                          }),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],

            if (_isClassifier) ...[
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SwitchListTile(
                  title: const Text('Train/test split'),
                  subtitle: const Text('Shows a confusion matrix on held-out rows'),
                  value: _useTrainTestSplit,
                  onChanged: (v) => setState(() => _useTrainTestSplit = v),
                ),
              ),
              const SizedBox(height: 20),
            ] else
              const SizedBox(height: 6),

            SizedBox(
              width: double.infinity,
              height: 54,
              child: FilledButton.icon(
                onPressed: !_canRun
                    ? null
                    : () {
                        Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => ResultScreen(
                            dataset: ds,
                            targetColumn: _targetColumn,
                            featureColumn: _featureColumn,
                            itemColumns: _itemColumns.toList(),
                            algorithm: _algorithm,
                            k: _k,
                            neighbors: _neighbors,
                            useTrainTestSplit: _useTrainTestSplit,
                          ),
                        ));
                      },
                icon: const Icon(Icons.play_arrow),
                label: const Text('Run', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A small numbered heading, so the Workbench reads as a pipeline:
/// 1. Data, 2. Model & settings, then Run.
class _StepHeader extends StatelessWidget {
  final String text;
  const _StepHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Text(text,
          style: Theme.of(context)
              .textTheme
              .titleSmall
              ?.copyWith(fontWeight: FontWeight.w700, color: Theme.of(context).hintColor)),
    );
  }
}
