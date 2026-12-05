"""Verify a two-step decimal-scaling certificate for Morga's recurrence."""

import argparse
import json
from pathlib import Path


def contains_digits(target, wanted):
    """Match the digits of positive wanted from right to left."""
    while target and wanted:
        target, digit = divmod(target, 10)
        if digit == wanted % 10:
            wanted //= 10
    return wanted == 0


def is_next(first, second, proposed):
    quotient, remainder = divmod(proposed, second)
    if remainder or quotient < 2 or not contains_digits(proposed, first):
        return False
    return not any(contains_digits(q * second, first) for q in range(2, quotient))


def verify(data):
    if not isinstance(data, dict):
        raise TypeError("expected a JSON object")
    start = data.get("starting_values")
    if not isinstance(start, list) or len(start) != 2:
        raise ValueError("expected two starting values")
    if any(type(x) is not int or x <= 0 for x in start):
        raise ValueError("starting values must be positive integers")
    scale = data.get("scale")
    if type(scale) is not int or scale <= 1:
        raise ValueError("scale must be a positive power of ten greater than one")
    remaining = scale
    while remaining % 10 == 0:
        remaining //= 10
    if remaining != 1:
        raise ValueError("scale must be a power of ten")

    first, second = start
    third, fourth = first * scale, second * scale
    if not (is_next(first, second, third) and is_next(second, third, fourth)):
        raise ValueError("the recurrence does not reproduce the scaled pair")

    ratios = [fourth // third, third // second]
    return {
        "cycle_terms": [first, second, third, fourth],
        "repeating_ratios": ratios,
        "counterexample": set(ratios) not in ({10}, {2, 5}),
    }


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("witness", type=Path)
    args = parser.parse_args()
    try:
        print(json.dumps(verify(json.loads(args.witness.read_text(encoding="utf-8")))))
    except (OSError, TypeError, ValueError) as error:
        parser.exit(2, f"{error}\n")
