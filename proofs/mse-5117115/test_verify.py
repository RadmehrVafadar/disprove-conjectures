"""Verify the published certificate, closed-form calculations and controls."""

import json
import unittest
from fractions import Fraction
from pathlib import Path

from verify import check


def witness():
    return json.loads(
        Path(__file__).with_name("witness.json").read_text(encoding="utf-8")
    )


class HittingTimeTests(unittest.TestCase):
    def test_unique_nonshortest_move(self):
        self.assertEqual(check(witness()), ({6}, {1}))

    def test_closed_form_independently_recovers_values(self):
        p = Fraction(3, 5)
        q = 1 - p
        r = q / p
        c = 1 / (p - q)
        # Along the reflected path, the outermost one-step value increment is 1.
        arm = [Fraction(0)]
        for j in range(1, 9):
            arm.append(arm[-1] + c - (c - 1) * r ** (8 - j))
        # The other arc joins vertex 1 to the target in five steps.
        drop = c + (arm[2] - 5 * c) * (1 - r) / (1 - r**5)
        arc = [arm[2]]
        for _ in range(5):
            arc.append(arc[-1] - drop)
            drop = (1 + q * drop) / p
        self.assertEqual(arc[-1], 0)
        values = [arc[1], arm[2], arm[1], arm[0], arc[4], arc[3], arc[2], *arm[3:]]
        data = witness()
        stored = [
            Fraction(v, data["value_denominator"]) for v in data["value_numerators"]
        ]
        self.assertEqual(values, stored)
        self.assertEqual(values[1] - values[6], Fraction(485, 17091))

    def test_shortest_path_control(self):
        data = witness()
        data.update(
            start=2,
            target=0,
            edges=[[0, 1], [1, 2]],
            value_numerators=[0, 7, 10],
            value_denominator=3,
        )
        self.assertEqual(check(data), ({1}, {1}))

    def test_outside_hypotheses_and_false_certificate(self):
        for key, value, message in [
            ("edges", [[0, 0]], "simple"),
            ("edges", [], "connected"),
            ("chance_numerator", 2, "threshold"),
            ("value_numerators", [0] * 13, "Bellman"),
        ]:
            with self.subTest(key=key), self.assertRaisesRegex(ValueError, message):
                data = witness()
                data[key] = value
                check(data)


if __name__ == "__main__":
    unittest.main()
