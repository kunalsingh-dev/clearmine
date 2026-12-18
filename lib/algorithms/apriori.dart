import '../models/dataset.dart';

/// APRIORI — ASSOCIATION RULE MINING
///
/// Finds "if a customer buys X, they also tend to buy Y" style rules from
/// a dataset where each ROW is a transaction and each cell is an item
/// present in that transaction (non-empty / non-zero = item is present).
/// Same idea as Weka's "Apriori" on market-basket data.
class Rule {
  final Set<String> antecedent; // the "if" side
  final Set<String> consequent; // the "then" side
  final double support;         // how often antecedent+consequent appear together
  final double confidence;      // P(consequent | antecedent)

  Rule(this.antecedent, this.consequent, this.support, this.confidence);
}

class Apriori {
  /// [itemColumns] are the columns treated as "items" — a row "has" an item
  /// if that cell is non-empty and not "0"/"false".
  static List<Rule> run(
    Dataset data,
    List<String> itemColumns, {
    double minSupport = 0.3,
    double minConfidence = 0.6,
  }) {
    // 1) Turn every row into a simple set of item names it contains.
    final transactions = <Set<String>>[];
    for (final row in data.rows) {
      final items = <String>{};
      for (final col in itemColumns) {
        final value = row[data.columns.indexOf(col)].toString().trim().toLowerCase();
        if (value.isNotEmpty && value != '0' && value != 'false' && value != 'no') {
          items.add(col);
        }
      }
      transactions.add(items);
    }
    final n = transactions.length;

    double supportOf(Set<String> itemset) {
      final count = transactions.where((t) => itemset.every(t.contains)).length;
      return count / n;
    }

    // 2) Find all frequent 1-itemsets (single items that appear often enough).
    List<Set<String>> frequent = itemColumns
        .map((c) => {c})
        .where((itemset) => supportOf(itemset) >= minSupport)
        .toList();

    final allFrequentItemsets = <Set<String>>[...frequent];

    // 3) Keep growing itemsets by combining frequent ones, one item bigger
    //    each round, dropping anything below minSupport (the "apriori" trick:
    //    a bigger set can't be frequent if a smaller piece of it isn't).
    int size = 2;
    while (frequent.isNotEmpty && size <= itemColumns.length) {
      final candidates = <Set<String>>{};
      for (int i = 0; i < frequent.length; i++) {
        for (int j = i + 1; j < frequent.length; j++) {
          final combined = {...frequent[i], ...frequent[j]};
          if (combined.length == size) candidates.add(combined);
        }
      }
      frequent = candidates.where((c) => supportOf(c) >= minSupport).toList();
      allFrequentItemsets.addAll(frequent);
      size++;
    }

    // 4) From every frequent itemset with 2+ items, generate rules:
    //    split it into an antecedent and consequent, and keep the rule if
    //    its confidence is high enough.
    final rules = <Rule>[];
    for (final itemset in allFrequentItemsets.where((s) => s.length >= 2)) {
      final items = itemset.toList();
      for (final item in items) {
        final antecedent = itemset.difference({item});
        final consequent = {item};
        final ruleSupport = supportOf(itemset);
        final confidence = ruleSupport / supportOf(antecedent);
        if (confidence >= minConfidence) {
          rules.add(Rule(antecedent, consequent, ruleSupport, confidence));
        }
      }
    }

    rules.sort((a, b) => b.confidence.compareTo(a.confidence));
    return rules;
  }

  static const String pythonCode = r'''
from itertools import combinations

def support_of(itemset, transactions):
    # fraction of transactions that contain every item in itemset
    count = sum(1 for t in transactions if itemset.issubset(t))
    return count / len(transactions)

def apriori(transactions, items, min_support=0.3, min_confidence=0.6):
    # Step 1: frequent 1-itemsets
    frequent = [frozenset([item]) for item in items
                if support_of(frozenset([item]), transactions) >= min_support]
    all_frequent = list(frequent)

    # Step 2: grow itemsets one item at a time, pruning anything infrequent
    size = 2
    while frequent and size <= len(items):
        candidates = set()
        for a, b in combinations(frequent, 2):
            combined = a | b
            if len(combined) == size:
                candidates.add(combined)
        frequent = [c for c in candidates if support_of(c, transactions) >= min_support]
        all_frequent.extend(frequent)
        size += 1

    # Step 3: turn frequent itemsets into "if A then B" rules
    rules = []
    for itemset in all_frequent:
        if len(itemset) < 2:
            continue
        for item in itemset:
            antecedent = itemset - {item}
            consequent = frozenset([item])
            confidence = support_of(itemset, transactions) / support_of(antecedent, transactions)
            if confidence >= min_confidence:
                rules.append((antecedent, consequent, support_of(itemset, transactions), confidence))

    return sorted(rules, key=lambda r: r[3], reverse=True)
''';
}
