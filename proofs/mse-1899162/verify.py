"""Check an interior value against both endpoints of Delanoy's interval."""

import json
from fractions import Fraction
from pathlib import Path

LEFT = Fraction(7, 6)
RIGHT = Fraction(3, 2)
SCALE = 10**36


def enclosure(x, n, scale=SCALE):
    """Return integers enclosing scale times f_n(x) by outward rounding."""
    if x <= 0 or n < 1 or scale < 1:
        raise ValueError("the recurrence requires positive inputs")
    previous = (2 * scale, 2 * scale)
    if n == 1:
        return previous
    numerator = x.numerator * scale
    current = (numerator // x.denominator, -(-numerator // x.denominator))
    for _ in range(3, n + 1):
        a, b = previous
        c, d = current
        if a <= 0 or c <= 0:
            raise ValueError("precision too coarse to enclose the positive reciprocal")
        # The sum of reciprocals decreases in each argument.
        lower = scale**2 * (b + d) // (b * d)
        upper = -(-(scale**2) * (a + c) // (a * c))
        previous, current = current, (lower, upper)
    return current


def check(data):
    n, coords = data["index"], data["point"]
    if type(n) is not int or n < 2:
        raise ValueError("the index must be an integer of at least two")
    if (
        not isinstance(coords, list)
        or len(coords) != 2
        or any(type(c) is not int for c in coords)
        or coords[1] <= 0
    ):
        raise ValueError("the test point needs two integers and a positive denominator")
    x = Fraction(*coords)
    if not LEFT < x < RIGHT:
        raise ValueError("the test point must be strictly inside the interval")
    lo, hi = enclosure(x, n)
    gaps = []
    for edge in (LEFT, RIGHT):
        elo, ehi = enclosure(edge, n)
        gaps.append((elo - hi, ehi - lo))
    if any(upper <= 0 for _, upper in gaps):
        conclusion = "an endpoint is at least as good as the test point"
    elif all(lower > 0 for lower, _ in gaps):
        conclusion = "counterexample"
    else:
        conclusion = "inconclusive at the working precision"
    return {
        "index": n,
        "point": str(x),
        "scale": SCALE,
        "endpoint_minus_interior": gaps,
        "conclusion": conclusion,
    }


if __name__ == "__main__":
    witness = Path(__file__).with_name("witness.json")
    print(json.dumps(check(json.loads(witness.read_text(encoding="utf-8")))))
