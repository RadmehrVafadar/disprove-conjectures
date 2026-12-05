import json
import unittest
from collections import Counter
from pathlib import Path

from verify import check, difference_bounds, point_set, replacement_bounds


def witness():
    return json.loads(Path(__file__).with_name("witness.json").read_text())


class PointMoveTests(unittest.TestCase):
    def test_rectangle(self):
        result = check(witness())
        self.assertTrue(result["counterexample"])
        self.assertEqual(result["moves_checked"], 216)
        self.assertGreater(result["total_gap_lower_scaled"], 1900)
        self.assertGreater(result["minimum_move_lower_scaled"], 200)

    def test_improving_move(self):
        data = {"points": [[0, 0], [2, 0]], "competitor": [[0, 0], [1, 0]]}
        self.assertFalse(check(data)["counterexample"])

    def test_unequal_or_repeated_points(self):
        data = witness()
        data["competitor"].pop()
        with self.assertRaisesRegex(ValueError, "equal cardinality"):
            check(data)
        with self.assertRaisesRegex(ValueError, "distinct"):
            point_set([[0, 0], [0, 0]])

    def test_outside_lattice(self):
        with self.assertRaisesRegex(ValueError, "integer coordinates"):
            point_set([[0, 1.25]])

    def test_global_minimizer(self):
        data = {"points": [[0, 0], [1, 0]], "competitor": [[0, 0], [2, 0]]}
        with self.assertRaisesRegex(ValueError, "strictly lower total"):
            check(data)

    def test_signed_root_enclosures(self):
        a, b = Counter({2: 1}), Counter({1: 1})
        self.assertEqual(difference_bounds(a, b), (414, 415))
        self.assertEqual(difference_bounds(b, a), (-415, -414))
        self.assertEqual(difference_bounds(a, a), (0, 0))

    def test_closest_swap(self):
        points = point_set(witness()["points"])
        lo, hi = replacement_bounds(points, (0, 0), (2, 3))
        self.assertLessEqual(lo, 207)
        self.assertGreaterEqual(hi, 208)
        self.assertGreater(lo, 200)


if __name__ == "__main__":
    unittest.main()
