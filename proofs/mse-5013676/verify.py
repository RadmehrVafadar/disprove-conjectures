"""Certify a boundary maximum or its failure for a quadratic joined to a line."""

import json
from fractions import Fraction
from pathlib import Path


def check(data):
    """Use f(x)=1-a*x^2 up to r and f(x)=b*(1-x) thereafter."""
    values = [
        data[k] for k in ("breakpoint", "quadratic_coefficient", "linear_coefficient")
    ]
    if any(type(v) not in (str, int) for v in values):
        raise ValueError("the coefficients and breakpoint must be exact rationals")
    r, a, b = map(Fraction, values)
    if not 0 < r < 1 or a <= 0 or b <= 0:
        raise ValueError(
            "the breakpoint must be interior and the coefficients positive"
        )
    if 1 - a * r**2 != b * (1 - r):
        raise ValueError("the pieces are discontinuous at the breakpoint")
    if 2 * a * r != b:
        raise ValueError("the one-sided derivatives differ at the breakpoint")

    # The values and derivatives agree at r. Each branch decreases from its
    # left to its right endpoint, and the full curve runs from 1 to 0.
    nodes = [
        (Fraction(0), Fraction(1), Fraction(0)),
        (r, 1 - a * r**2, -2 * a * r),
        (Fraction(1), Fraction(0), -b),
    ]
    boundary = []
    for x, fx, dx in nodes:
        for y, fy, dy in nodes:
            val = (fx - x * dx) * (fy - y * dy) - 2 * x * y * dx * dy
            if x == y == r:
                interior = val
            else:
                boundary.append(val)
    # For fixed y the expression is affine in x^2 on [0,r] and affine in x
    # on [r,1]. The same holds with the variables exchanged.
    edge_max = max(boundary)
    return {
        "conclusion": "counterexample" if interior > edge_max else "boundary maximum",
        "boundary_maximum": edge_max,
        "interior_value": interior,
        "maximum": max(edge_max, interior),
        "interior_minus_boundary": interior - edge_max,
    }


if __name__ == "__main__":
    witness = Path(__file__).with_name("witness.json")
    print(
        json.dumps(check(json.loads(witness.read_text(encoding="utf-8"))), default=str)
    )
