import math

def entropy(labels):
    # 0 = perfectly pure group (all the same class), higher = more mixed up
    if not labels:
        return 0
    counts = {}
    for label in labels:
        counts[label] = counts.get(label, 0) + 1
    e = 0
    for count in counts.values():
        p = count / len(labels)
        e -= p * math.log2(p)
    return e

def build_tree(rows, label_col, remaining_cols):
    labels = [row[label_col] for row in rows]

    if len(set(labels)) == 1:
        return {"leaf": labels[0]}                       # all one class

    if not remaining_cols:
        most_common = max(set(labels), key=labels.count)  # majority vote
        return {"leaf": most_common}

    base_entropy = entropy(labels)
    best_col, best_gain = remaining_cols[0], -1

    for col in remaining_cols:
        groups = {}
        for row in rows:
            groups.setdefault(row[col], []).append(row[label_col])
        weighted_entropy = sum(
            (len(g) / len(labels)) * entropy(g) for g in groups.values()
        )
        gain = base_entropy - weighted_entropy            # information gain
        if gain > best_gain:
            best_gain, best_col = gain, col

    node = {"split": best_col, "children": {}}
    next_cols = [c for c in remaining_cols if c != best_col]
    groups = {}
    for row in rows:
        groups.setdefault(row[best_col], []).append(row)
    for value, group_rows in groups.items():
        node["children"][value] = build_tree(group_rows, label_col, next_cols)
    return node

def predict(node, row):
    if "leaf" in node:
        return node["leaf"]
    value = row[node["split"]]
    child = node["children"].get(value, None)
    if child is None:
        return "unknown"
    return predict(child, row)
