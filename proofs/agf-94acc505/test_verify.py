import unittest

from verify import evaluate, read_witness


class TestConjecture(unittest.TestCase):
    def test_counterexample(self):
        total_domination, burning = evaluate(**read_witness())
        self.assertEqual((total_domination, burning), (19, 5))
        self.assertGreater(total_domination + 8, 5 * burning)

    def test_path_attains_equality(self):
        total_domination, burning = evaluate(4, [(0, 1), (1, 2), (2, 3)])
        self.assertEqual((total_domination, burning), (2, 2))
        self.assertEqual(total_domination + 8, 5 * burning)

    def test_hypotheses(self):
        examples = (
            (1, []),
            (3, [(0, 1), (1, 2), (2, 0)]),
            (4, [(0, 1), (1, 2), (2, 0)]),
            (5, [(0, 1), (0, 2), (0, 3), (0, 4)]),
            (3, [(0, 1), (1, 0)]),
        )
        for order, edges in examples:
            with self.subTest(edges=edges), self.assertRaises(ValueError):
                evaluate(order, edges)


if __name__ == "__main__":
    unittest.main()
