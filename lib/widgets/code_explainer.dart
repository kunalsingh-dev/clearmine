import 'package:flutter/material.dart';

/// Shows a block of Python code with a toggle: OFF shows plain code (how a
/// real .py file looks), ON shows the same code with a small explanation
/// bubble under any line that has a trailing "# comment" — so a student can
/// see exactly what each important line does without hunting through prose.
///
/// This reuses the comments already written into every algorithm's
/// `pythonCode` string (see lib/algorithms/*.dart) instead of needing a
/// second, separately-maintained list of explanations.
class PythonCodeExplainer extends StatefulWidget {
  final String code;
  const PythonCodeExplainer({super.key, required this.code});

  @override
  State<PythonCodeExplainer> createState() => _PythonCodeExplainerState();
}

class _PythonCodeExplainerState extends State<PythonCodeExplainer> {
  bool _inlineExplain = true;

  /// Splits "some_code()  # why this line matters" into its two halves.
  /// Returns null for the comment half if the line has no "#".
  (String, String?) _splitLine(String line) {
    final hashIndex = line.indexOf('#');
    if (hashIndex == -1) return (line, null);
    final code = line.substring(0, hashIndex).trimRight();
    final comment = line.substring(hashIndex + 1).trim();
    if (code.isEmpty) return (line, null); // a whole-line comment, not inline
    return (code, comment);
  }

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final lines = widget.code.trimRight().split('\n');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text('Python code', style: TextStyle(fontWeight: FontWeight.w600)),
            ),
            const Text('Inline explain', style: TextStyle(fontSize: 12)),
            Switch(
              value: _inlineExplain,
              onChanged: (v) => setState(() => _inlineExplain = v),
            ),
          ],
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: _inlineExplain
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: lines.map((line) {
                    if (line.trim().isEmpty) return const SizedBox(height: 6);
                    final (code, comment) = _splitLine(line);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SelectableText(code,
                              style: const TextStyle(
                                  fontFamily: 'monospace', fontSize: 13, height: 1.4)),
                          if (comment != null)
                            Container(
                              margin: const EdgeInsets.only(left: 12, top: 2, bottom: 6),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                              decoration: BoxDecoration(
                                color: accent.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(6),
                                border: Border(left: BorderSide(color: accent, width: 2)),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(Icons.lightbulb_outline, size: 13, color: accent),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(comment,
                                        style: TextStyle(fontSize: 12, color: accent)),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    );
                  }).toList(),
                )
              : SelectableText(
                  widget.code,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 13, height: 1.4),
                ),
        ),
      ],
    );
  }
}
