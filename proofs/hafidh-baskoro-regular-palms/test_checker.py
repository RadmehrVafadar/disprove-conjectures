import json
import unittest
from fractions import Fraction
from pathlib import Path

from check import check, check_coloring, paired_arms


class CheckerTests(unittest.TestCase):
    def test_witness(self):
        data = json.loads(
            Path(__file__).with_name("witness.json").read_text(encoding="utf-8")
        )
        self.assertEqual(check(data), (144, 577, 9, 16, Fraction(81, 4)))

    def test_length_two_matches_known_coefficient(self):
        self.assertEqual(
            check({"arm_length": 2, "example_palette_size": 5}), (20, 41, 6, 1, 1)
        )

    def test_unequal_arms_outside_hypotheses(self):
        with self.assertRaisesRegex(ValueError, "unequal arm lengths"):
            check_coloring([(1, 2), (2, 1, 3)])

    def test_indistinguishable_arms(self):
        with self.assertRaisesRegex(ValueError, "same vector"):
            check_coloring([(1, 2, 3, 4), (1, 2, 3, 4)])

    def test_nonproper_resolving_candidate(self):
        with self.assertRaisesRegex(ValueError, "equal endpoint"):
            check_coloring([(1, 1, 3, 4), (2, 1, 4, 3)])

    def test_color_distances_by_tree_paths(self):
        arms = list(paired_arms(4, 3))
        locations = {color: [] for color in range(7)}
        locations[0].append((-1, 0))
        for i, arm in enumerate(arms):
            for d, color in enumerate(arm, 1):
                locations[color].append((i, d))
        codes = set()
        for entries in locations.values():
            for i, d in entries:
                code = tuple(
                    min(abs(d - e) if i == j else d + e for j, e in targets)
                    for targets in locations.values()
                )
                self.assertNotIn(code, codes)
                codes.add(code)
        self.assertEqual(len(codes), 145)

    def test_fixed_gap_certificate(self):
        # With p = 21 + s the exact uniform gap polynomial has positive coefficients.
        # (21/10)^2*p*(p-1) - (2*p+1)^2 = (41*s^2+881*s+320)/100.
        for s in (0, 1, 7, 389, 10**6):
            p = 21 + s
            gap = 441 * p * (p - 1) - 100 * (2 * p + 1) ** 2
            self.assertEqual(gap, 41 * s**2 + 881 * s + 320)
            self.assertGreater(gap, 0)
        self.assertLess(Fraction(441, 100), Fraction(9, 2))


if __name__ == "__main__":
    unittest.main()
