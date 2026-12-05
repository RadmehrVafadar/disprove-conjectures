import json
import unittest
from fractions import Fraction as F
from pathlib import Path

from verify import check


def witness():
    return json.loads(Path(__file__).with_name("witness.json").read_text())


def ceil_div(a, b):
    return -(-a // b)


def face_margins():
    """Independently certify the signs of the two-dimensional period map."""
    scale = 10**24
    midpoint = (37033801557372960 * 10**9, 2377270228177647 * 10**9)
    half_width = (58 * 10**18, 10**18)
    segments = 1024
    margins = []
    for fixed, direction in ((0, -1), (0, 1), (1, -1), (1, 1)):
        bounds = []
        for j in range(segments):
            initial = []
            for k, (center, radius) in enumerate(zip(midpoint, half_width)):
                if k == fixed:
                    boundary = center + direction * radius
                    initial.append((boundary, boundary))
                else:
                    initial.append(
                        (
                            center - radius + 2 * j * radius // segments,
                            center - radius + ceil_div(2 * (j + 1) * radius, segments),
                        )
                    )
            u, v = initial
            for _ in range(7):
                low = v[0] * scale // u[1]
                high = ceil_div(v[1] * scale, u[0])
                if low <= 0:
                    raise ValueError("interval reaches a pole")
                u, v = (
                    v,
                    (
                        low + scale**3 // high**2,
                        high + ceil_div(scale**3, low**2),
                    ),
                )
            final = (u, v)[fixed]
            old = initial[fixed]
            # On the low face, T^7_i - x_i is positive, on the high face negative.
            bounds.append(final[0] - old[1] if direction < 0 else old[0] - final[1])
        margins.append(min(bounds))
    return margins


class SevenCycleTests(unittest.TestCase):
    def test_witness(self):
        report = check(witness())
        self.assertEqual(report["conclusion"], "counterexample")
        self.assertLess(report["inverse_norm"], 80)
        self.assertLess(report["residual"], F(2, 10**10))
        self.assertLess(report["hessian_bound"], 19)
        self.assertLess(report["lipschitz"], F(2, 1000))
        self.assertLess(report["image_radius"], F(12, 10**9))

    def test_independent_period_map(self):
        self.assertEqual(
            face_margins(),
            [
                755524808487939215,
                755452702814028682,
                337467938813905975,
                337488124830414432,
            ],
        )

    def test_convergent_controls(self):
        for cycle in (["2"], ["9/4", "9/2"], ["9/2", "9/4"]):
            result = check({"centers": cycle, "relative_radius": 0})
            self.assertEqual(result["conclusion"], "parity limits exist")

    def test_outside_positive_domain(self):
        for x in (0, -1):
            with self.assertRaisesRegex(ValueError, "strictly positive"):
                check({"centers": [x, 2], "relative_radius": 0})

    def test_decimal_centers_alone_are_not_an_exact_cycle(self):
        data = witness()
        data["relative_radius"] = 0
        with self.assertRaisesRegex(ValueError, "fails the recurrence"):
            check(data)

    def test_uncertified_box(self):
        data = witness()
        data["centers"][0] = "38"
        self.assertEqual(check(data)["conclusion"], "inconclusive")

    def test_invalid_radii_and_binary_float_input(self):
        for r in (-1, 1, 0.000001):
            with self.assertRaises(ValueError):
                check({"centers": [2], "relative_radius": r})


if __name__ == "__main__":
    unittest.main()
