import unittest

from verify import evaluate, make_graph, read_witness, valid_matching, valid_singletons


class RainbowMatchingTests(unittest.TestCase):
    def test_counterexample_under_both_conventions(self):
        data = read_witness()
        graph = make_graph(data["branches"])
        self.assertEqual(evaluate(data["branches"]), (9, 10, 10))
        self.assertTrue(valid_matching(graph, data["matching"]))
        self.assertTrue(valid_singletons(graph, data["red"], data["blue"]))

    def test_three_tetrahedra_satisfy(self):
        matching, singleton, unrestricted = evaluate(["tetrahedron"] * 3)
        self.assertEqual(matching, 7)
        self.assertLessEqual(unrestricted, singleton)
        self.assertLessEqual(singleton, matching)

    def test_outside_hypotheses(self):
        for branches in ([], ["tetrahedron", "triangular prism"]):
            with self.subTest(branches=branches):
                self.assertIsNone(evaluate(branches))

    def test_invalid_certificates(self):
        data = read_witness()
        graph = make_graph(data["branches"])
        self.assertFalse(valid_matching(graph, [(0, 5), (0, 12)]))
        self.assertFalse(valid_singletons(graph, data["red"][:-1], data["blue"]))
        self.assertFalse(valid_singletons(graph, data["red"], data["red"]))


if __name__ == "__main__":
    unittest.main()
