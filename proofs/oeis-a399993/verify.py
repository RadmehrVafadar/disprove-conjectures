"""Check the counterexample to the OEIS A399993 formula with integer arithmetic."""

from math import gcd


def divisors_of_square(root):
    """Return the number of positive divisors of root squared for a positive root."""
    if root < 1:
        raise ValueError("root must be positive")
    remaining = root
    total = 1
    factor = 2
    while factor * factor <= remaining:
        exponent = 0
        while remaining % factor == 0:
            exponent += 1
            remaining //= factor
        total *= 2 * exponent + 1
        factor = 3 if factor == 2 else factor + 2
    return total * 3 if remaining > 1 else total


def check(n, roots, scale_limit):
    """Validate a progression and compute the witness and conjectured middle terms."""
    if n < 1:
        raise ValueError("n must be positive")
    x, y, z = roots
    if not 0 < x < y < z or x * x + z * z != 2 * y * y:
        raise ValueError("expected an increasing arithmetic progression of squares")
    counts = tuple(divisors_of_square(root) for root in roots)
    if counts != (6 * n - 3,) * 3:
        raise ValueError(f"incorrect divisor counts: {counts}")
    for m in range(1, scale_limit + 1):
        if gcd(m, 7 * 13 * 17) == 1 and divisors_of_square(m) == 2 * n - 1:
            return y * y, (13 * m) ** 2
    raise ValueError("a conjectured scale was not found within the supplied limit")


if __name__ == "__main__":
    middle, prediction = check(365, (240240, 583440, 789360), 50160)
    if middle >= prediction:
        raise SystemExit("the progression does not refute the conjecture")
    print(f"a(365) <= {middle} < {prediction} (conjectured)")
