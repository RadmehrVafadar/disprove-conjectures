"""Verify a locating coloring of a complete Cartesian product in Conjecture 2."""

import argparse
import json
from pathlib import Path


def check(board):
    if (
        not isinstance(board, list)
        or not board
        or not all(isinstance(row, list) for row in board)
    ):
        raise ValueError("expected a nonempty array of rows")
    m, n = len(board), len(board[0])
    if not n or any(len(row) != n for row in board):
        raise ValueError("expected a nonempty rectangle")
    if not (n + 4) // 2 < m <= n:
        raise ValueError("dimensions outside the hypotheses of Conjecture 2")
    if any(type(color) is not int or color < 0 for row in board for color in row):
        raise ValueError("expected nonnegative integer color labels")
    palette = {color for row in board for color in row}
    rows = [set(row) for row in board]
    columns = [set(col) for col in zip(*board)]
    if any(len(row) < n for row in rows) or any(len(col) < m for col in columns):
        raise ValueError("adjacent vertices share a color")

    codes = set()
    for i, row in enumerate(board):
        for j, color in enumerate(row):
            missing = palette - rows[i] - columns[j]
            code = color, frozenset(missing)
            if code in codes:
                raise ValueError("two vertices have the same color code")
            codes.add(code)
    return m, n, len(palette)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("witness", type=Path)
    args = parser.parse_args()
    try:
        m, n, colors = check(json.loads(args.witness.read_text(encoding="utf-8")))
    except (OSError, ValueError) as error:
        parser.exit(2, f"Invalid input: {error}\n")
    print(
        f"K_{m} x K_{n}: {m * n} distinct codes, {colors} colors, prediction {n + 3}."
    )
    if colors < n + 3:
        print("Verified counterexample.")
        return 0
    print("This coloring gives no upper bound below the prediction.")
    return 1


if __name__ == "__main__":
    raise SystemExit(main())
