import json
import unittest
from fractions import Fraction as F
from math import ceil, floor
from pathlib import Path

from verify import LEFT, RIGHT, check, enclosure


class EndpointTests(unittest.TestCase):
    def test_witness(self):
        data = json.loads(Path(__file__).with_name("witness.json").read_text())
        result = check(data)
        self.assertEqual(result["conclusion"], "counterexample")
        self.assertEqual(
            result["endpoint_minus_interior"],
            [(358747, 358994), (6207666, 6207913)],
        )

    def test_increasing_and_decreasing_controls(self):
        # f_2(x)=x and f_3(x)=1/x+1/2 attain their minima at opposite ends.
        for index, better in ((2, 0), (3, 1)):
            result = check({"index": index, "point": [5, 4]})
            self.assertLess(result["endpoint_minus_interior"][better][1], 0)
            self.assertIn("endpoint is at least as good", result["conclusion"])

    def test_against_exact_rationals(self):
        for x in (LEFT, F(5, 4), RIGHT):
            a, b = F(2), x
            for n in range(1, 13):
                low, high = enclosure(x, n, 10**9)
                self.assertLessEqual(low, 10**9 * a)
                self.assertLessEqual(10**9 * a, high)
                a, b = b, 1 / a + 1 / b

    def test_independent_binary_enclosures(self):
        # Use fractions and round each reciprocal separately on a binary grid.
        grid = 2**170

        def evaluate(x):
            previous, current = (F(2), F(2)), (x, x)
            for _ in range(3, 184):
                a, b = previous
                c, d = current
                lo = F(floor(grid / b) + floor(grid / d), grid)
                hi = F(ceil(grid / a) + ceil(grid / c), grid)
                previous, current = current, (lo, hi)
            return current

        lo, hi = evaluate(F(5, 4))
        for edge, lower in ((LEFT, 358870), (RIGHT, 6207789)):
            a, b = evaluate(edge)
            self.assertGreater((a - hi) * 10**36, lower)
            self.assertLess((b - lo) * 10**36, lower + 1)

    def test_wrong_index(self):
        for index in (1, 2.5, True):
            with self.assertRaisesRegex(ValueError, "index"):
                check({"index": index, "point": [5, 4]})

    def test_point_outside_or_at_endpoint(self):
        for point in ([1, 1], [7, 6], [3, 2], [2, 1]):
            with self.assertRaisesRegex(ValueError, "strictly inside"):
                check({"index": 183, "point": point})

    def test_malformed_rational(self):
        for point in ([5, 0], [1.25], [True, 1]):
            with self.assertRaisesRegex(ValueError, "positive denominator"):
                check({"index": 183, "point": point})


if __name__ == "__main__":
    unittest.main()
