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
