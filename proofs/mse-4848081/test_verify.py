import json
import unittest
from fractions import Fraction as Q
from pathlib import Path

from verify import check, gradient


class StationarityTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.witness = json.loads(Path(__file__).with_name("witness.json").read_text())

    def test_witness(self):
        self.assertEqual(
            check(self.witness),
            {(Q(87, 256), Q(105, 169)), (Q(27, 196), Q(120, 169))},
        )

    def test_independent_elimination_and_hessian(self):
        # In a=sqrt(1-p), b=sqrt(1-q), stationarity gives b=1/(2a)
        # and 8*C*a^3-4*a^2+1=0. Multiply three linear factors independently.
        c = Q(self.witness["constant"])
        coefficients = [Q(1)]
        for constant, linear in ((-13, 16), (-13, 14), (13, 30)):
            expanded = [Q(0)] * (len(coefficients) + 1)
            for i, coefficient in enumerate(coefficients):
                expanded[i] += constant * coefficient
                expanded[i + 1] += linear * coefficient
            coefficients = expanded
        self.assertEqual(coefficients, [2197, 0, -4 * 2197, 8 * c * 2197])
        recovered = set()
        determinants = []
        for a in (Q(13, 16), Q(13, 14)):
            b = 1 / (2 * a)
            p, q = 1 - a * a, 1 - b * b
            self.assertEqual((1 - b * b - 2 * c * a, 1 - 2 * a * b), (0, 0))
            recovered.add((p, q))
            determinants.append(q / (16 * a**3 * b**3) - 1 / (4 * a**2))
        self.assertEqual(recovered, check(self.witness))
        self.assertLess(determinants[0], 0)
        self.assertGreater(determinants[1], 0)

    def test_original_objective_in_dimension_three(self):
        p, q, r = Q(3, 4), Q(5, 9), Q(7, 16)
        c, a, b, d = Q(2), Q(1, 2), Q(2, 3), Q(3, 4)
        self.assertEqual(
            gradient(c, (p, q, r)),
            (c - q * r / (2 * a), r * (a - 1 / (2 * b)), q * a + b - 1 / (2 * d)),
        )

    def test_case_with_a_unique_critical_point(self):
        # For C=1 and n=1, 1-1/(2*sqrt(1-p)) strictly decreases to -infinity.
        self.assertEqual(
            check({"constant": 1, "points": [["3/4"], ["5/9"]]}), {(Q(3, 4),)}
        )

    def test_duplicates_do_not_give_two_points(self):
        data = {**self.witness, "points": [self.witness["points"][0]] * 2}
        self.assertEqual(len(check(data)), 1)

    def test_invalid_constant_and_coordinates(self):
        for c in (0, -1):
            with self.subTest(c=c), self.assertRaises(ValueError):
                check({**self.witness, "constant": c})
        for p in (-1, 0, 1, 2, 0.25):
            with self.subTest(p=p), self.assertRaises(ValueError):
                check({"constant": 1, "points": [[p]]})

    def test_unusable_certificates(self):
        for points in ([], [[]], [["1/2"]], [["3/4"], ["3/4", "3/4"]]):
            with self.subTest(points=points), self.assertRaises(ValueError):
                check({"constant": 1, "points": points})


if __name__ == "__main__":
    unittest.main()
