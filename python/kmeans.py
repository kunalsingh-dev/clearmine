import random
import math

def distance(a, b):
    # straight-line (Euclidean) distance between two points
    return math.sqrt(sum((a[d] - b[d]) ** 2 for d in range(len(a))))

def kmeans(points, k, max_iterations=100):
    random.seed(42)                                  # reproducible results
    centroids = random.sample(points, k)              # Step 1: random starting centers
    assignments = [0] * len(points)

    for iteration in range(max_iterations):
        changed = False

        # Step 2: assign every point to its nearest centroid
        for i, p in enumerate(points):
            distances = [distance(p, c) for c in centroids]
            best_cluster = distances.index(min(distances))
            if assignments[i] != best_cluster:
                changed = True
            assignments[i] = best_cluster

        # Step 3: move each centroid to the average of its points
        dims = len(points[0])
        new_centroids = [[0.0] * dims for _ in range(k)]
        counts = [0] * k
        for i, p in enumerate(points):
            c = assignments[i]
            counts[c] += 1
            for d in range(dims):
                new_centroids[c][d] += p[d]
        for c in range(k):
            if counts[c] > 0:
                new_centroids[c] = [v / counts[c] for v in new_centroids[c]]
            else:
                new_centroids[c] = centroids[c]      # keep old center if cluster is empty
        centroids = new_centroids

        # Step 4: stop once nothing changes anymore
        if not changed:
            break

    return centroids, assignments
