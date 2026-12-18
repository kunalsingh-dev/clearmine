import math

def mean(values):
    # average of a list of numbers
    return sum(values) / len(values)

def stdev(values, m):
    # standard deviation: how spread out the numbers are around the mean
    variance = sum((x - m) ** 2 for x in values) / len(values)
    return math.sqrt(variance)

def summarize_by_class(rows, labels, feature_cols):
    # Step 1: group feature values by their class label,
    # then store (mean, stdev) for every feature, per class.
    stats = {}
    for cls in set(labels):
        stats[cls] = {}
        for col in feature_cols:
            values = [row[col] for row, lab in zip(rows, labels) if lab == cls]
            m = mean(values)
            stats[cls][col] = (m, stdev(values, m))
    return stats

def gaussian_prob(x, mean_val, std_val):
    # The bell-curve formula: how likely is x under this class's distribution?
    if std_val == 0:
        std_val = 1e-6                      # avoid dividing by zero
    exponent = math.exp(-((x - mean_val) ** 2) / (2 * std_val ** 2))
    return (1 / (math.sqrt(2 * math.pi) * std_val)) * exponent

def predict(stats, row, feature_cols):
    best_class, best_score = None, -1
    for cls, feat_stats in stats.items():
        score = 1.0
        for col in feature_cols:
            m, s = feat_stats[col]
            score *= gaussian_prob(row[col], m, s)   # multiply probabilities together
        if score > best_score:
            best_score, best_class = score, cls
    return best_class
