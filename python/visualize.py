"""
visualize.py — the data-science/plotting side: a histogram per attribute
(like Weka's Preprocess tab), a 2D scatter plot colored by cluster (like
the app's K-Means screen), and a confusion matrix heatmap. Needs matplotlib
(`pip install matplotlib`) — everything else in this folder is stdlib-only.
"""
import matplotlib.pyplot as plt


def plot_histogram(values, title="Distribution", bins=10):
    plt.figure(figsize=(6, 4))
    plt.hist(values, bins=bins, color="#6750A4", edgecolor="white")
    plt.title(title)
    plt.xlabel(title)
    plt.ylabel("count")
    plt.tight_layout()
    plt.show()


def plot_clusters(xs, ys, assignments, x_label="x", y_label="y", title="K-Means clusters"):
    plt.figure(figsize=(6, 5))
    plt.scatter(xs, ys, c=assignments, cmap="tab10", s=30)
    plt.title(title)
    plt.xlabel(x_label)
    plt.ylabel(y_label)
    plt.tight_layout()
    plt.show()


def plot_regression_line(xs, ys, slope, intercept, x_label="x", y_label="y"):
    plt.figure(figsize=(6, 5))
    plt.scatter(xs, ys, color="#6750A4", s=20, label="data")
    line_x = [min(xs), max(xs)]
    line_y = [slope * x + intercept for x in line_x]
    plt.plot(line_x, line_y, color="#DC2626", linewidth=2, label="fitted line")
    plt.xlabel(x_label)
    plt.ylabel(y_label)
    plt.legend()
    plt.tight_layout()
    plt.show()


def plot_confusion_matrix(matrix, class_names):
    """matrix is matrix[actual][predicted] = count, as produced by
    evaluation.confusion_matrix()."""
    grid = [[matrix[a][p] for p in class_names] for a in class_names]
    plt.figure(figsize=(5, 5))
    plt.imshow(grid, cmap="Purples")
    plt.xticks(range(len(class_names)), class_names, rotation=45, ha="right")
    plt.yticks(range(len(class_names)), class_names)
    plt.xlabel("Predicted")
    plt.ylabel("Actual")
    for i in range(len(class_names)):
        for j in range(len(class_names)):
            plt.text(j, i, grid[i][j], ha="center", va="center")
    plt.colorbar()
    plt.tight_layout()
    plt.show()
