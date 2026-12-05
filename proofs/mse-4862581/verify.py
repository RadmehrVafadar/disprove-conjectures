"""Certify a seven-cycle for the Singapore 2023 recurrence with rational arithmetic."""

import json
from fractions import Fraction
from pathlib import Path


def coefficients(centers):
    """Coefficients after writing every cyclic variable as c_i (1 + t_i)."""
    n = len(centers)
    result = []
    for i, a in enumerate(centers):
        b, c = centers[(i + 1) % n], centers[(i + 2) % n]
        result.append((b / (a * c), (a / b) ** 2 / c))
    return result


def invert(matrix):
    n = len(matrix)
    work = [
        row[:] + [Fraction(i == j) for j in range(n)] for i, row in enumerate(matrix)
    ]
    for j in range(n):
        pivot = next((i for i in range(j, n) if work[i][j]), None)
        if pivot is None:
            raise ValueError("the center Jacobian is singular")
        work[j], work[pivot] = work[pivot], work[j]
        work[j] = [v / work[j][j] for v in work[j]]
        for i in range(n):
            if i != j:
                factor = work[i][j]
                work[i] = [v - factor * w for v, w in zip(work[i], work[j])]
    return [row[n:] for row in work]


def check(data):
    literals, radius = data["centers"], data["relative_radius"]
    if not isinstance(literals, list) or not literals:
        raise ValueError("a cyclic list of rational centers is required")
    if any(type(v) not in (str, int) for v in [*literals, radius]):
        raise ValueError("use integers or rational strings for all coordinates")
    centers = [Fraction(v) for v in literals]
    radius = Fraction(radius)
    if min(centers) <= 0 or not 0 <= radius < 1:
        raise ValueError("the entire search box must be strictly positive")

    weights = coefficients(centers)
    n = len(weights)
    residual = max(abs(1 - a - b) for a, b in weights)
    # Repeatedly adding 2 visits these centers within a single parity subsequence.
    orbits = [centers] if n % 2 else [centers[::2], centers[1::2]]
    separated = any(
        min(orbit) * (1 + radius) < max(orbit) * (1 - radius) for orbit in orbits
    )
    if not radius:
        if residual:
            raise ValueError("the proposed exact orbit fails the recurrence")
        return {"conclusion": "counterexample" if separated else "parity limits exist"}
    if n != 7:
        raise ValueError("the isolation certificate is for a seven-cycle")

    jacobian = [[Fraction(0) for _ in range(n)] for _ in range(n)]
    for i, (a, b) in enumerate(weights):
        jacobian[i][i] = 1 - 3 * b
        jacobian[i][(i + 1) % n] = 2 - 3 * a
        jacobian[i][(i + 2) % n] = Fraction(1)
    inverse_norm = max(sum(map(abs, row)) for row in invert(jacobian))

    # Sum of absolute second derivatives on the cube for one quartic and two cubics.
    hessian_bound = 12 * (1 + radius) ** 2 + 6 * (1 + radius) * max(
        a + b for a, b in weights
    )
    lipschitz = inverse_norm * hessian_bound * radius
    image_radius = inverse_norm * residual + lipschitz * radius
    certified = lipschitz < 1 and image_radius <= radius
    return {
        "conclusion": "counterexample" if certified and separated else "inconclusive",
        "inverse_norm": inverse_norm,
        "residual": residual,
        "hessian_bound": hessian_bound,
        "lipschitz": lipschitz,
        "image_radius": image_radius,
    }


if __name__ == "__main__":
    source = Path(__file__).with_name("witness.json")
    report = check(json.loads(source.read_text(encoding="utf-8")))
    for key, value in report.items():
        if isinstance(value, Fraction):
            # Print an upper bound rounded up to the next 10^-12.
            scale = 10**12
            upper = -(-value.numerator * scale // value.denominator)
            print(f"{key} <= {upper}/{scale}")
        else:
            print(f"{key}: {value}")
