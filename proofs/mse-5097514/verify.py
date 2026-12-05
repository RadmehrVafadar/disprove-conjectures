"""Check a bipartite graph against the good-edge conjecture in MSE 5097514."""

import argparse
import json
from pathlib import Path


def count_good_edges(rows: list[list[int]]) -> int:
    """Validate all graph hypotheses and count edges from higher to lower degree."""
    if not isinstance(rows, list) or len(rows) != 25:
        raise ValueError("expected the 25 left adjacency lists")
    right_degrees = [0] * 26
    for neighbors in rows:
        if not isinstance(neighbors, list) or not neighbors:
            raise ValueError("each left vertex needs a nonempty list of neighbors")
        if any(type(v) is not int or not 0 <= v < 26 for v in neighbors):
            raise ValueError("right vertices must be integers from 0 to 25")
        if len(set(neighbors)) != len(neighbors):
            raise ValueError("parallel edges are outside the hypotheses")
        for v in neighbors:
            right_degrees[v] += 1

    if 0 in right_degrees:
        raise ValueError("every right vertex must have positive degree")
    if sum(right_degrees) != 105:
        raise ValueError("expected exactly 105 edges")
    return sum(
        len(neighbors) > right_degrees[v] for neighbors in rows for v in neighbors
    )


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "file", nargs="?", type=Path, default=Path(__file__).with_name("witness.json")
    )
    args = parser.parse_args()
    try:
        rows = json.loads(args.file.read_text(encoding="utf-8"))
        count = count_good_edges(rows)
    except (ValueError, OSError) as exc:
        parser.exit(2, f"Invalid input: {exc}\n")
    print(f"{count} good edges among 105, conjectured maximum 84")
    return 0 if count > 84 else 1


if __name__ == "__main__":
    raise SystemExit(main())
