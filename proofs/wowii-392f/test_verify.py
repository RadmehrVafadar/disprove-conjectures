import unittest
from itertools import combinations

from verify import Values, evaluate, two_domination_number, witness


class Conjecture392fTests(unittest.TestCase):
    def test_counterexample(self):
        values = evaluate(**witness())
        self.assertEqual(values, Values(17, 14, 0, 2))
        self.assertGreater(values.two_domination, values.bound)

    def test_two_copies_attain_equality(self):
        edges = [(a, b) for a, b in witness()["edges"] if max(a, b) < 22]
        values = evaluate(22, edges)
        self.assertEqual(values, Values(12, 10, 0, 2))
        self.assertEqual(values.two_domination, values.bound)

    def test_nonzero_neighborhood_matching(self):
        edges = [(i, (i + 1) % 5) for i in range(5)]
        self.assertEqual(evaluate(5, edges), Values(3, 2, 2, 0))

    def test_cover_calculation_against_direct_definition(self):
        # All four-vertex simple graphs without isolates.
        pairs = list(combinations(range(4), 2))
        for mask in range(1 << len(pairs)):
            neighbors = [set() for _ in range(4)]
            for i, (a, b) in enumerate(pairs):
                if mask & (1 << i):
                    neighbors[a].add(b)
                    neighbors[b].add(a)
            if not all(neighbors):
                continue
            vertices = set(range(4))
            direct = min(
                n
                for n in range(5)
                for choice in combinations(vertices, n)
                if all(
                    len(neighbors[v] & set(choice)) >= 2 for v in vertices - set(choice)
                )
            )
            self.assertEqual(two_domination_number(neighbors), direct)

    def test_hypotheses(self):
        for n, edges in [(2, [(0, 1)]), (3, [(0, 1)]), (3, [(0, 0)])]:
            with self.subTest(n=n, edges=edges), self.assertRaises(ValueError):
                evaluate(n, edges)


if __name__ == "__main__":
    unittest.main()
