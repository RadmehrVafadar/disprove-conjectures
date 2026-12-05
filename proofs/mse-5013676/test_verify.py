import json
import unittest
from fractions import Fraction as F
from pathlib import Path

from verify import check


def family(r):
    return {
        "breakpoint": str(r),
        "quadratic_coefficient": str(1 / (r * (2 - r))),
        "linear_coefficient": str(2 / (2 - r)),
    }


class BoundaryTests(unittest.TestCase):
    def test_witness(self):
        data = json.loads(Path(__file__).with_name("witness.json").read_text())
        self.assertEqual(
            check(data),
            {
                "conclusion": "counterexample",
                "boundary_maximum": F(10, 9),
                "interior_value": F(92, 81),
                "maximum": F(92, 81),
                "interior_minus_boundary": F(2, 81),
            },
        )

    def test_independent_gap_formula(self):
        # The maximum tangent intercept is M=2/(2-r). At the join h=-rf'=rM.
        # The gap M^2(1-2r^2)-M simplifies to this rational expression.
        for r in (F(1, 20), F(1, 5), F(1, 4), F(1, 3), F(3, 4)):
            result = check(family(r))
            self.assertEqual(result["boundary_maximum"], 2 / (2 - r))
            self.assertEqual(
                result["interior_minus_boundary"], 2 * r * (1 - 4 * r) / (2 - r) ** 2
            )

    def test_boundary_control(self):
        result = check(family(F(1, 2)))
        self.assertEqual(result["conclusion"], "boundary maximum")
        self.assertEqual(result["maximum"], F(4, 3))

    def test_equal_interior_and_boundary(self):
        result = check(family(F(1, 4)))
        self.assertEqual(result["conclusion"], "boundary maximum")
        self.assertEqual(result["interior_minus_boundary"], 0)

    def test_discontinuous_input(self):
        data = family(F(1, 5))
        data["linear_coefficient"] = 1
        with self.assertRaisesRegex(ValueError, "discontinuous"):
            check(data)

    def test_continuous_but_nondifferentiable_input(self):
        data = {
            "breakpoint": "1/2",
            "quadratic_coefficient": 2,
            "linear_coefficient": 1,
        }
        with self.assertRaisesRegex(ValueError, "derivatives differ"):
            check(data)

    def test_outside_interval_and_inexact_values(self):
        for val in ("2", "-1", 0.25):
            data = family(F(1, 5))
            data["breakpoint"] = val
            with self.assertRaises(ValueError):
                check(data)


if __name__ == "__main__":
    unittest.main()
