"""Verify interior stationary points of dawo's square-root objective."""

import argparse
import json
from fractions import Fraction
from math import isqrt
from pathlib import Path


def rational(value):
    if type(value) not in (int, str):
        raise ValueError("use integers or rational strings for exact inputs")
    return Fraction(value)


def exact_root(value):
    a, b = isqrt(value.numerator), isqrt(value.denominator)
    if a * a != value.numerator or b * b != value.denominator:
        raise ValueError("this certificate format requires rational square roots")
    return Fraction(a, b)


def gradient(constant, point):
    if not point or any(not 0 < p < 1 for p in point):
        raise ValueError("a candidate point must lie in the open unit cube")
    # The sum through index j equals sqrt(1-p_j) + p_j times the previous sum.
    previous_sum = Fraction(0)
    components = []
    for p in point:
        root = exact_root(1 - p)
        components.append(previous_sum - 1 / (2 * root))
        previous_sum = root + p * previous_sum

    # Each later multiplication contributes a factor to this partial derivative.
    suffix_product = Fraction(1)
    for j in reversed(range(len(point))):
        components[j] *= suffix_product
        suffix_product *= point[j]
    components[0] += constant
    return tuple(components)


def check(data):
    constant = rational(data["constant"])
    if constant <= 0:
        raise ValueError("the hypothesis requires C > 0")
    points = [tuple(map(rational, raw)) for raw in data["points"]]
    if not points or len({len(p) for p in points}) != 1:
        raise ValueError("supply one or more points of the same positive dimension")
    return {point for point in points if all(d == 0 for d in gradient(constant, point))}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "witness",
        nargs="?",
        type=Path,
        default=Path(__file__).with_name("witness.json"),
    )
    data = json.loads(parser.parse_args().witness.read_text(encoding="utf-8"))
    stationary = check(data)
    for point in sorted(stationary):
        print("zero gradient at (" + ", ".join(map(str, point)) + ")")
    if len(stationary) < 2:
        raise SystemExit("certificate does not refute uniqueness")
