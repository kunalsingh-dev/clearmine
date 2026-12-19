def linear_regression(xs, ys):
    n = len(xs)
    mean_x = sum(xs) / n
    mean_y = sum(ys) / n

    # slope = how much y changes per unit of x
    numerator = sum((xs[i] - mean_x) * (ys[i] - mean_y) for i in range(n))
    denominator = sum((xs[i] - mean_x) ** 2 for i in range(n))
    slope = numerator / denominator if denominator != 0 else 0

    # intercept = where the line crosses the y-axis
    intercept = mean_y - slope * mean_x

    predictions = [slope * x + intercept for x in xs]

    # R^2: how much of y's variation is explained by the line (1.0 = perfect)
    ss_res = sum((ys[i] - predictions[i]) ** 2 for i in range(n))
    ss_tot = sum((y - mean_y) ** 2 for y in ys)
    r_squared = 1 - (ss_res / ss_tot) if ss_tot != 0 else 1.0

    return slope, intercept, r_squared
