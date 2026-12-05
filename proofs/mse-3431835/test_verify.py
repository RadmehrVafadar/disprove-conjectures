import itertools
import json
import unittest
from pathlib import Path

from verify import verify


def witness():
    return json.loads(Path(__file__).with_name("witness.json").read_text())


class OrthantTests(unittest.TestCase):
    def test_witness(self):
        result = verify(witness())
        self.assertEqual(result["orthants_with_a_violating_ray"], 16)
        self.assertEqual(result["orthants"], 16)
        self.assertTrue(result["counterexample"])

    def test_majority_construction(self):
        values = set()
        for signs in itertools.product((-1, 1), repeat=4):
            i, j = next(
                (i, j)
                for i, j in itertools.combinations(range(3), 2)
                if signs[i] == signs[j]
            )
            v = list(signs)
            v[i] *= 3
            v[j] *= 2
            # 3A = (4I_3 - J_3) direct sum (3).
            q_num = 4 * sum(x * x for x in v[:3]) - sum(v[:3]) ** 2 + 3 * v[3] ** 2
            values.add(q_num)
            self.assertLess(q_num, 3 * sum(x * x for x in v))
            self.assertLess(q_num, 3 * 16 * min(x * x for x in v))
        self.assertEqual(values, {23, 43})

    def test_satisfying_case(self):
        data = {
            "matrix_numerator": [[1, 0], [0, 1]],
            "denominator": 1,
            "magnitudes": [1, 2],
        }
        self.assertEqual(verify(data)["orthants_with_a_violating_ray"], 0)

    def test_rational_points_on_the_ellipsoid(self):
        numerator = witness()["matrix_numerator"]
        for signs in itertools.product((-1, 1), repeat=4):
            i, j = next(
                pair
                for pair in itertools.combinations(range(3), 2)
                if signs[pair[0]] == signs[pair[1]]
            )
            same = signs[0] == signs[1] == signs[2]
            w = [24, 24, 24, 68 if same else 28]
            w[i], w[j] = 72, 48
            w = [x * s for x, s in zip(w, signs)]
            form = sum(
                w[i] * numerator[i][j] * w[j]
                for i, j in itertools.product(range(4), repeat=2)
            )
            self.assertEqual(form, 3 * 16 * 23**2)
            self.assertEqual(sum(x * x for x in w), 12688 if same else 8848)
            self.assertGreater(min(abs(x) for x in w), 23)

    def test_outside_positive_definiteness(self):
        data = {
            "matrix_numerator": [[1, 2], [2, 1]],
            "denominator": 1,
            "magnitudes": [1, 2],
        }
        with self.assertRaisesRegex(ValueError, "positive definite"):
            verify(data)

    def test_outside_normalization(self):
        data = witness()
        data["matrix_numerator"][0][0] = 2
        with self.assertRaisesRegex(ValueError, "unit diagonal"):
            verify(data)


if __name__ == "__main__":
    unittest.main()
