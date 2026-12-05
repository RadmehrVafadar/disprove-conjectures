"""Check the counting obstruction for K_n square K_n with at most n+3 colors."""

import argparse
import json
from pathlib import Path


def check(witness):
    if not isinstance(witness, dict):
        raise TypeError("expected a JSON object")
    n = witness.get("complete_factor_order")
    coefficient = witness.get("pattern_coefficient")
    if type(n) is not int or n < 1:
        raise ValueError("each complete factor must have positive integer order")
    if type(coefficient) is not int or coefficient < 0:
        raise ValueError("the pattern coefficient must be a nonnegative integer")
    colors = n + 3
    for rows in range(n + 1):
        for cols in range(n + 1):
            if min(colors, rows * cols) > coefficient * (rows + cols):
                raise ValueError(
                    f"coefficient fails for {rows} rows and {cols} columns"
                )
    # Each of the 2n lines misses exactly three of the available colors.
    nonempty_subsets_per_line = 2**3 - 1
    cap = colors + coefficient * 2 * n * nonempty_subsets_per_line
    return {
        "factor_locating_chromatic_number": n,
        "conjectured_upper_bound": colors,
        "vertices": n * n,
        "maximum_cells_under_counting_bound": cap,
        "counterexample": n * n > cap,
    }


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "witness",
        type=Path,
        nargs="?",
        default=Path(__file__).with_name("witness.json"),
    )
    args = parser.parse_args()
    try:
        print(json.dumps(check(json.loads(args.witness.read_text(encoding="utf-8")))))
    except (OSError, ValueError) as exc:
        parser.exit(2, f"{exc}\n")
