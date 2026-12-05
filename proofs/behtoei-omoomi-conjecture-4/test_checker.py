"""Verify the obstruction, the factor hypotheses, and a satisfying product."""

import json
import unittest
from itertools import combinations, product
from pathlib import Path

from check import check


class ProductTests(unittest.TestCase):
    def test_witness(self):
        data = json.loads(Path(__file__).with_name("witness.json").read_text())
        result = check(data)
        self.assertTrue(result["counterexample"])
        self.assertEqual(result["vertices"], 4096)
        self.assertEqual(result["maximum_cells_under_counting_bound"], 3651)

    def test_scalar_bound_by_sum(self):
        # With a+b=t, the maximum product occurs at floor(t/2), ceil(t/2).
        for total in range(129):
            self.assertLessEqual(min(67, (total // 2) * ((total + 1) // 2)), 4 * total)
        self.assertEqual(
            sum(len(list(combinations(range(3), r))) for r in range(1, 4)), 7
        )

    def test_product_satisfying_the_conjecture(self):
        # K2 has locating number 2. Its four-vertex square admits four singleton colors.
        cells = list(product(range(2), repeat=2))
        codes = [tuple((i != r) + (j != c) for r, c in cells) for i, j in cells]
        self.assertEqual(len(set(codes)), 4)
        self.assertLessEqual(len(cells), 2 + 3)
        result = check({"complete_factor_order": 2, "pattern_coefficient": 1})
        self.assertFalse(result["counterexample"])

    def test_outside_factor_hypotheses(self):
        for n in (0, -1, True):
            with self.assertRaisesRegex(ValueError, "positive integer order"):
                check({"complete_factor_order": n, "pattern_coefficient": 4})

    def test_invalid_certificate(self):
        with self.assertRaisesRegex(ValueError, "coefficient fails"):
            check({"complete_factor_order": 64, "pattern_coefficient": 3})


if __name__ == "__main__":
    unittest.main()
