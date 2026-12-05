import unittest

from verify import Counts, evaluate, read_witness


class Conjecture394Tests(unittest.TestCase):
    def test_published_witness(self):
        result = evaluate(**read_witness())
        self.assertEqual(result, Counts(9, 7, 0, (1,)))
        self.assertGreater(result.two_domination, result.bound)

    def test_one_block_attains_the_bound(self):
        edges = [(a, b) for a, b in read_witness()["edges"] if max(a, b) < 9]
        result = evaluate(9, edges)
        self.assertEqual(result, Counts(5, 4, 0, (1,)))
        self.assertEqual(result.two_domination, result.bound)

    def test_cycle_has_edges_among_degree_two_vertices(self):
        result = evaluate(4, [(0, 1), (1, 2), (2, 3), (3, 0)])
        self.assertEqual(result, Counts(2, 2, 4, (0, 1, 2, 3)))

    def test_outside_hypotheses(self):
        for order, edges in [
            (2, [(0, 1)]),
            (3, [(0, 1)]),
            (3, [(0, 1), (1, 2), (2, 2)]),
            (3, [(0, 1), (1, 2), (1, 0)]),
            (3, [(0, 1), (1, 3)]),
        ]:
            with self.subTest(order=order, edges=edges), self.assertRaises(ValueError):
                evaluate(order, edges)


if __name__ == "__main__":
    unittest.main()
