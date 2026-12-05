"""Check Pan's two-block premise and a specified minor at horizon T."""

import argparse
import json
from itertools import combinations
from pathlib import Path

TRIPLES = {
    (0, 0, 0),
    (0, 1, 0),
    (0, 0, 1),
    (1, 0, 0),
    (1, 0, 1),
    (-1, 0, 0),
    (-1, 1, 0),
}


def make_matrix(e, p1, p2, horizon):
    p, c = len(e), len(e[0])
    height, width = 3 * p + 1, p + c
    matrix = [[0] * (horizon * width) for _ in range(horizon * height)]
    for t in range(horizon):
        base = t * width
        for i in range(p):
            r = t * height + i
            matrix[r][base + i] = -1
            matrix[r + p][base + i] = -1
            matrix[r + 2 * p][base + i] = 1
            if t + 1 < horizon:
                matrix[r][base + width + i] = 1
            for j in range(c):
                matrix[r][base + p + j] = -e[i][j]
                matrix[r + p][base + p + j] = p1[i][j]
                matrix[r + 2 * p][base + p + j] = p2[i][j]
        for j in range(c):
            matrix[t * height + 3 * p][base + p + j] = 1
    return matrix


def determinant(matrix):
    """Fraction-free elimination with row exchanges."""
    a = [row[:] for row in matrix]
    sign = divisor = 1
    for k in range(len(a) - 1):
        pivot = next((i for i in range(k, len(a)) if a[i][k]), None)
        if pivot is None:
            return 0
        if pivot != k:
            a[k], a[pivot] = a[pivot], a[k]
            sign = -sign
        for i in range(k + 1, len(a)):
            for j in range(k + 1, len(a)):
                a[i][j] = (a[k][k] * a[i][j] - a[i][k] * a[k][j]) // divisor
        divisor = a[k][k]
    return sign * a[-1][-1]


def unit_core(matrix):
    """Delete rows and columns with at most one unit entry by cofactor expansion."""
    while matrix:
        height, width = len(matrix), len(matrix[0])
        rows = [r for r in matrix if sum(bool(x) for x in r) > 1]
        if not rows:
            return []
        columns = [j for j in range(width) if sum(bool(r[j]) for r in rows) > 1]
        if not columns:
            return []
        if len(rows) == height and len(columns) == width:
            return matrix
        matrix = [[r[j] for j in columns] for r in rows]
    return []


def check_two_blocks(matrix):
    core = unit_core(matrix)
    if not core:
        return 0
    rows, columns = range(len(core)), range(len(core[0]))
    checked = 0
    for size in range(1, min(len(rows), len(columns)) + 1):
        for ii in combinations(rows, size):
            for jj in combinations(columns, size):
                if abs(determinant([[core[i][j] for j in jj] for i in ii])) > 1:
                    raise ValueError("the two-block matrix is not totally unimodular")
                checked += 1
    return checked


def indices(data, key, dimension):
    items = data.get(key)
    if not isinstance(items, list) or not items:
        raise ValueError(f"expected a nonempty list of {key}")
    if any(type(i) is not int or not 1 <= i <= dimension for i in items):
        raise ValueError(f"invalid one-based {key}")
    if len(items) != len(set(items)):
        raise ValueError(f"duplicate {key}")
    return [i - 1 for i in items]


def verify(data):
    if not isinstance(data, dict):
        raise TypeError("expected a JSON object")
    matrices = [data.get(key) for key in ("E", "P1", "P2")]
    for matrix in matrices:
        if not isinstance(matrix, list) or not matrix:
            raise ValueError("expected three nonempty matrices")
        if any(not isinstance(r, list) or not r for r in matrix):
            raise ValueError("matrix rows must be nonempty lists")
    e, p1, p2 = matrices
    p, c = len(e), len(e[0])
    for matrix in matrices:
        if len(matrix) != p or any(len(r) != c for r in matrix):
            raise ValueError("matrices must have the same rectangular dimensions")
    for i in range(p):
        for j in range(c):
            triple = (e[i][j], p1[i][j], p2[i][j])
            if any(type(z) is not int for z in triple) or triple not in TRIPLES:
                raise ValueError(f"inadmissible entry triple at ({i + 1}, {j + 1})")
    horizon = data.get("T")
    if type(horizon) is not int or horizon < 1:
        raise ValueError("T must be a positive integer")
    ii = indices(data, "rows", horizon * (3 * p + 1))
    jj = indices(data, "columns", horizon * (p + c))
    if len(ii) != len(jj):
        raise ValueError("minor must be square")
    checked = check_two_blocks(make_matrix(e, p1, p2, 2))
    matrix = make_matrix(e, p1, p2, horizon)
    det = determinant([[matrix[i][j] for j in jj] for i in ii])
    return {
        "two_block_core_minors_checked": checked,
        "two_blocks_TU": True,
        "T": horizon,
        "minor_determinant": det,
        "counterexample": abs(det) > 1,
    }


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("witness", type=Path)
    args = parser.parse_args()
    try:
        print(json.dumps(verify(json.loads(args.witness.read_text(encoding="utf-8")))))
    except (OSError, TypeError, ValueError) as error:
        parser.exit(2, f"{error}\n")
