import 'package:flutter/material.dart';
import '../run_history.dart';

/// The "History" tab: every run from this session, newest first.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  String _timeAgo(DateTime when) {
    final diff = DateTime.now().difference(when);
    if (diff.inSeconds < 60) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: ValueListenableBuilder<List<RunRecord>>(
        valueListenable: runHistory,
        builder: (context, records, _) {
          if (records.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.history, size: 40, color: Colors.grey.shade400),
                    const SizedBox(height: 12),
                    Text(
                      'No runs yet — go to Workbench, load a CSV,\nand run an algorithm.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            );
          }
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: records.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final r = records[i];
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                        child: Text(r.algorithmName.substring(0, 1)),
                      ),
                      title: Text(r.algorithmName,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text('${r.datasetName} · ${r.headline}'),
                      trailing: Text(_timeAgo(r.when),
                          style: Theme.of(context).textTheme.bodySmall),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
