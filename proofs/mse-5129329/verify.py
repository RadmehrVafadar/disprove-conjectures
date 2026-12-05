"""Certify a one-point local minimum of total Euclidean lattice distance."""

import json
from collections import Counter
from itertools import combinations, product
from math import isqrt
from pathlib import Path

SCALE = 1000


def point_set(rows):
    if not isinstance(rows, list) or not rows:
        raise ValueError("expected a nonempty list of points")
    for row in rows:
        if (
            not isinstance(row, list)
            or len(row) != 2
            or any(type(c) is not int for c in row)
        ):
            raise ValueError("each point must have two integer coordinates")
    points = {tuple(row) for row in rows}
    if len(points) != len(rows):
        raise ValueError("the points must be distinct")
    return points


def distances(pairs):
    return Counter((x - u) ** 2 + (y - v) ** 2 for (x, y), (u, v) in pairs)


def difference_bounds(positive, negative):
    """Enclose SCALE times the signed sum of square roots of the keys."""
    terms = positive.copy()
    terms.subtract(negative)
    lo = hi = 0
    for squared, count in terms.items():
        radicand = SCALE**2 * squared
        lower = isqrt(radicand)
        upper = lower + (lower**2 != radicand)
        lo += min(count * lower, count * upper)
        hi += max(count * lower, count * upper)
    return lo, hi


def replacement_bounds(points, old, new):
    remaining = points - {old}
    return difference_bounds(
        distances((new, p) for p in remaining),
        distances((old, p) for p in remaining),
    )


def destinations(points):
    """A point outside the expanded rectangle can be projected to its edge."""
    xs, ys = zip(*points)
    box = product(range(min(xs) - 1, max(xs) + 2), range(min(ys) - 1, max(ys) + 2))
    return set(box) - points


def check(data):
    points = point_set(data["points"])
    competitor = point_set(data["competitor"])
    if len(points) != len(competitor):
        raise ValueError("the two point sets must have equal cardinality")
    gap, _ = difference_bounds(
        distances(combinations(points, 2)), distances(combinations(competitor, 2))
    )
    if gap <= 0:
        raise ValueError("the competitor must certify a strictly lower total")
    bounds = [
        replacement_bounds(points, old, new)
        for new in destinations(points)
        for old in points
    ]
    improving = any(upper < 0 for _, upper in bounds)
    margin = min(lower for lower, _ in bounds)
    if not improving and margin < 0:
        raise ValueError("root bounds do not decide the move signs for this input")
    return {
        "counterexample": not improving,
        "points": len(points),
        "moves_checked": len(bounds),
        "total_gap_lower_scaled": gap,
        "minimum_move_lower_scaled": margin,
        "scale": SCALE,
    }


if __name__ == "__main__":
    witness = Path(__file__).with_name("witness.json")
    print(json.dumps(check(json.loads(witness.read_text(encoding="utf-8")))))
