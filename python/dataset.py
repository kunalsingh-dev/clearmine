"""
dataset.py — loads a CSV into a simple list-of-dicts table and reports
summary stats per column, the same way Weka's "Preprocess" tab does
(attribute list, type, distinct/missing counts, min/max/mean for numeric
columns). No pandas required — kept to the standard library so every line
is easy to read.
"""
import csv


def load_csv(path):
    """Returns (columns, rows) where rows is a list of dicts keyed by column name."""
    with open(path, newline="") as f:
        reader = csv.DictReader(f)
        columns = reader.fieldnames
        rows = [row for row in reader]
    return columns, rows


def is_numeric_column(rows, col):
    """A column counts as numeric if every value in it parses as a float."""
    for row in rows:
        try:
            float(row[col])
        except (ValueError, TypeError):
            return False
    return True


def column_values(rows, col):
    return [row[col] for row in rows]


def numeric_summary(rows, col):
    """min / max / mean / count — the numbers Weka's Preprocess tab shows
    for a selected numeric attribute."""
    values = [float(v) for v in column_values(rows, col)]
    return {
        "count": len(values),
        "min": min(values),
        "max": max(values),
        "mean": sum(values) / len(values),
    }


def nominal_summary(rows, col):
    """distinct values and how many rows fall into each — the "Label /
    Count" table Weka shows for a categorical attribute."""
    values = column_values(rows, col)
    counts = {}
    for v in values:
        counts[v] = counts.get(v, 0) + 1
    return {"distinct": len(counts), "counts": counts}


def describe(columns, rows):
    """Prints a Preprocess-tab-style summary of every column."""
    print(f"Relation: {len(rows)} instances, {len(columns)} attributes\n")
    for col in columns:
        if is_numeric_column(rows, col):
            s = numeric_summary(rows, col)
            print(f"  {col:<20} numeric   min={s['min']:.2f}  max={s['max']:.2f}  "
                  f"mean={s['mean']:.2f}")
        else:
            s = nominal_summary(rows, col)
            top = sorted(s["counts"].items(), key=lambda kv: -kv[1])[:3]
            top_str = ", ".join(f"{k}={v}" for k, v in top)
            print(f"  {col:<20} nominal   {s['distinct']} distinct   e.g. {top_str}")


if __name__ == "__main__":
    import sys
    if len(sys.argv) < 2:
        print("Usage: python dataset.py <path-to-csv>")
    else:
        columns, rows = load_csv(sys.argv[1])
        describe(columns, rows)
