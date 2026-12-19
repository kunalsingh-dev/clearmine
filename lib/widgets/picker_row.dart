import 'package:flutter/material.dart';
import '../models/algorithm.dart';

const Map<String, IconData> _iconLookup = {
  'auto_graph': Icons.auto_graph,
  'account_tree': Icons.account_tree,
  'scatter_plot': Icons.scatter_plot,
  'bubble_chart': Icons.bubble_chart,
  'show_chart': Icons.show_chart,
  'rule': Icons.rule,
};

/// A big, thumb-friendly row that shows a label and the current value, and
/// opens a full-size picker sheet when tapped. Replaces desktop-style
/// DropdownButtons, which rely on precisely hitting a tiny arrow.
class PickerRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  const PickerRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, size: 22, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: TextStyle(fontSize: 12, color: Theme.of(context).hintColor)),
                  const SizedBox(height: 2),
                  Text(value,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}

/// Opens a full-size bottom sheet with big, easy-to-tap rows — one per
/// option — and returns whichever one the user taps. No scrolling through
/// a cramped dropdown menu.
Future<String?> pickFromList(
  BuildContext context, {
  required String title,
  required List<String> options,
  String? current,
}) {
  return showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) {
      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(title, style: Theme.of(context).textTheme.titleMedium),
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: options.map((o) {
                    final selected = o == current;
                    return ListTile(
                      title: Text(o, style: const TextStyle(fontSize: 16)),
                      trailing: selected
                          ? Icon(Icons.check_circle, color: Theme.of(context).colorScheme.primary)
                          : null,
                      onTap: () => Navigator.pop(context, o),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      );
    },
  );
}

/// A full-size sheet of big, icon-led cards for picking the algorithm —
/// every option visible and easy to tap, instead of a row of small chips
/// squeezed together.
Future<Algorithm?> pickAlgorithm(BuildContext context, Algorithm current) {
  return showModalBottomSheet<Algorithm>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                child: Text('Choose an algorithm', style: Theme.of(context).textTheme.titleMedium),
              ),
              ...algorithmCatalog.map((a) {
                final selected = a.value == current;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => Navigator.pop(context, a.value),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: selected
                            ? Theme.of(context).colorScheme.primaryContainer
                            : Theme.of(context).colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Icon(_iconLookup[a.icon], size: 26,
                              color: Theme.of(context).colorScheme.primary),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(a.title,
                                    style: const TextStyle(
                                        fontSize: 16, fontWeight: FontWeight.w600)),
                                const SizedBox(height: 2),
                                Text(a.subtitle,
                                    style: TextStyle(
                                        fontSize: 13, color: Theme.of(context).hintColor)),
                              ],
                            ),
                          ),
                          if (selected)
                            Icon(Icons.check_circle,
                                color: Theme.of(context).colorScheme.primary),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      );
    },
  );
}
