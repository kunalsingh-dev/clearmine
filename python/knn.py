import math

def feature_ranges(rows, feature_cols):
    # Smallest and largest value of each column, used to squeeze every
    # column into the same 0..1 range (so "salary" doesn't drown out "age").
    ranges = {}
    for col in feature_cols:
        values = [row[col] for row in rows]
        ranges[col] = (min(values), max(values))
    return ranges

def normalise(row, feature_cols, ranges):
    # Turn one row into a list of numbers between 0 and 1.
    point = []
    for col in feature_cols:
        lo, hi = ranges[col]
        span = hi - lo
        point.append(0.0 if span == 0 else (row[col] - lo) / span)   # constant column -> 0
    return point

def distance(a, b):
    # Straight-line (Euclidean) distance between two points.
    return math.sqrt(sum((x - y) ** 2 for x, y in zip(a, b)))

def fit(rows, labels, feature_cols):
    # k-NN does no real "learning": it just remembers the training rows.
    ranges = feature_ranges(rows, feature_cols)
    points = [normalise(row, feature_cols, ranges) for row in rows]
    return {"points": points, "labels": labels, "cols": feature_cols, "ranges": ranges}

def predict(model, row, k=3, skip_index=None):
    # Find the k closest remembered rows, then let them vote.
    point = normalise(row, model["cols"], model["ranges"])
    near = []
    for i, p in enumerate(model["points"]):
        if i == skip_index:
            continue                                  # used for leave-one-out
        near.append((distance(point, p), model["labels"][i]))
    near.sort(key=lambda pair: pair[0])               # closest first
    votes = {}
    for _, label in near[:k]:
        votes[label] = votes.get(label, 0) + 1
    best = max(votes.values())
    for _, label in near[:k]:                         # tie? the closest neighbour wins
        if votes[label] == best:
            return label

def leave_one_out_accuracy(model, rows, k=3):
    # Test every row against all the OTHER rows (no peeking at itself).
    correct = 0
    for i, row in enumerate(rows):
        if predict(model, row, k, skip_index=i) == model["labels"][i]:
            correct += 1
    return correct / len(rows)
