"""Check exact ray inequalities in every orthant of a correlation ellipsoid."""

import argparse
import json
from fractions import Fraction
from itertools import permutations, product
from pathlib import Path


def positive_definite(matrix):
    """Successively take one-dimensional Schur complements."""
    reduced = [[Fraction(x) for x in r] for r in matrix]
    while reduced:
        pivot = reduced[0][0]
        if pivot <= 0:
            return False
        reduced = [
            [value - r[0] * s / pivot for value, s in zip(r[1:], reduced[0][1:])]
            for r in reduced[1:]
        ]
    return True


def verify(data):
    if not isinstance(data, dict):
        raise TypeError("expected a JSON object")
    matrix = data.get("matrix_numerator")
    denom = data.get("denominator")
    if type(denom) is not int or denom <= 0:
        raise ValueError("expected a positive integer denominator")
    if not isinstance(matrix, list) or not matrix:
        raise ValueError("expected a nonempty matrix")
    n = len(matrix)
    if any(not isinstance(r, list) or len(r) != n for r in matrix):
        raise ValueError("matrix must be square")
    if any(type(x) is not int for r in matrix for x in r):
        raise ValueError("matrix numerator entries must be integers")
    if any(matrix[i][i] != denom for i in range(n)):
        raise ValueError("matrix must have a unit diagonal")
    if any(matrix[i][j] != matrix[j][i] for i in range(n) for j in range(i)):
        raise ValueError("matrix must be symmetric")
    if not positive_definite(matrix):
        raise ValueError("matrix must be positive definite")
    magnitudes = data.get("magnitudes")
    if not isinstance(magnitudes, list) or len(magnitudes) != n:
        raise ValueError("expected one ray magnitude per coordinate")
    if any(type(x) is not int or x <= 0 for x in magnitudes):
        raise ValueError("ray magnitudes must be positive integers")

    orderings = sorted(set(permutations(magnitudes)))
    norm_sq = sum(x * x for x in magnitudes)
    coordinate_bound = n * n * min(magnitudes) ** 2 * denom
    covered = 0
    for signs in product((-1, 1), repeat=n):
        for order in orderings:
            ray = [s * value for s, value in zip(signs, order)]
            q_num = sum(x * a * y for x, r in zip(ray, matrix) for a, y in zip(r, ray))
            # Scaling a ray v to x = n v / sqrt(v^T A v) reaches the ellipsoid.
            if q_num < denom * norm_sq and q_num <= coordinate_bound:
                covered += 1
                break
    return {
        "dimension": n,
        "orthants_with_a_violating_ray": covered,
        "orthants": 2**n,
        "counterexample": covered == 2**n,
    }


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("witness", type=Path)
    args = parser.parse_args()
    try:
        print(json.dumps(verify(json.loads(args.witness.read_text(encoding="utf-8")))))
    except (OSError, TypeError, ValueError) as error:
        parser.exit(2, f"{error}\n")
