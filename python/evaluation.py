import random

def train_test_split(rows, train_fraction=0.8, seed=42):
    indices = list(range(len(rows)))
    random.Random(seed).shuffle(indices)              # fixed seed = reproducible
    split_point = round(len(rows) * train_fraction)
    train_idx, test_idx = indices[:split_point], indices[split_point:]
    train = [rows[i] for i in train_idx]
    test = [rows[i] for i in test_idx]
    return train, test

def confusion_matrix(actual, predicted):
    classes = sorted(set(actual) | set(predicted))
    matrix = {a: {p: 0 for p in classes} for a in classes}
    correct = 0
    for a, p in zip(actual, predicted):
        matrix[a][p] += 1
        if a == p:
            correct += 1
    accuracy = correct / len(actual)
    return matrix, accuracy
