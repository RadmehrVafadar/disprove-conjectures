"""Check bounded branch heads and an escaping orbit using exact integer arithmetic."""

import json
from math import lcm
from pathlib import Path


def index(value, start, step):
    """Return the position on a one-sided progression or None outside it."""
    if step == 0:
        return 0 if value == start else None
    quotient, remainder = divmod(value - start, step)
    return quotient if remainder == 0 and quotient >= 0 else None


def sample_range(progressions):
    """Cover the finite middle and a complete period beyond each outside endpoint."""
    bound = max(abs(start) for start, _ in progressions)
    period = lcm(*(abs(step) for _, step in progressions if step))
    return range(-bound - period, bound + period + 1)


def apply(branches, value):
    for a, b, c, d in branches:
        n = index(value, a, b)
        if n is not None:
            return c + d * n
    raise ValueError("input outside the branch domains")


def image_of_ray(branches, start, step):
    for a, b, c, d in branches:
        n = index(start, a, b)
        if n is not None and b and step % b == 0 and step // b >= 0:
            return c + d * n, d * (step // b)
    raise ValueError("ray itinerary does not stay within one branch at this step")


def check(data):
    """Check arithmetic progressions giving a bijection with periodic branch heads."""
    branches = data["branches"]
    if not branches or any(
        len(row) != 4 or any(type(v) is not int for v in row) for row in branches
    ):
        raise ValueError("each branch requires four integers")
    for a, b, c, d in branches:
        if (b == 0) != (d == 0):
            raise ValueError(
                "singleton and infinite branches cannot be paired bijectively"
            )
        if a * b < 0 or c * d < 0:
            raise ValueError("a progression fails the sign condition")
        if b != d and (a - c) * (b - d) <= 0:
            raise ValueError("a branch fails the strict quotient condition")
    domains = [(a, b) for a, b, _, _ in branches]
    for value in sample_range(domains):
        if sum(index(value, a, b) is not None for a, b in domains) != 1:
            raise ValueError("domains must partition the integers for this certificate")
    images = [(c, d) for _, _, c, d in branches]
    for value in sample_range(images):
        if not any(index(value, c, d) is not None for c, d in images):
            raise ValueError(f"map is not surjective: {value} has no preimage")
        if sum(index(value, c, d) is not None for c, d in images) > 1:
            raise ValueError("image progressions must be disjoint for this certificate")
    if all(a == c and b == d for a, b, c, d in branches):
        return "All orbits are fixed points."

    cycle = data["head_cycle"]
    if any(type(x) is not int for x in cycle) or len(cycle) != len(set(cycle)):
        raise ValueError("the common cycle must contain distinct integers")
    if not {a for a, _ in domains} <= set(cycle):
        raise ValueError("cycle omits a branch head")
    if [apply(branches, x) for x in cycle] != cycle[1:] + cycle[:1]:
        raise ValueError("the proposed head cycle does not close as listed")

    start, step = data["ray"]
    steps = data["steps"]
    if any(type(v) is not int for v in (start, step, steps)) or step <= 0 or steps < 1:
        raise ValueError("ray certificate needs an increasing ray and positive period")
    first, stride = start, step
    for _ in range(steps):
        first, stride = image_of_ray(branches, first, stride)
    offset = index(first, start, step)
    factor, remainder = divmod(stride, step)
    if offset is None or remainder or factor < 1 or (factor == 1 and offset == 0):
        raise ValueError("ray certificate does not establish an escaping orbit")
    return (
        f"Counterexample: f^{steps} sends ray index n to {factor}*n + {offset}. "
        f"The orbit of {start + step} is unbounded."
    )


if __name__ == "__main__":
    witness = Path(__file__).with_name("witness.json")
    print(check(json.loads(witness.read_text(encoding="utf-8"))))
