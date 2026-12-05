import json
import unittest
from itertools import combinations
from pathlib import Path

from check import check


class CounterexampleTests(unittest.TestCase):
    def test_three_prisms(self):
        graph = json.loads(Path(__file__).with_name("witness.json").read_text("utf-8"))
        self.assertEqual(
            check(graph),
            {
                "status": "counterexample",
                "order": 18,
                "independence_number": 6,
                "double_roman_domination_number": 16,
                "left": 48,
                "right": 47,
            },
        )

    def test_complete_graph_on_four_vertices_satisfies(self):
        result = check({"order": 4, "edges": list(combinations(range(4), 2))})
        self.assertEqual(result["status"], "satisfies")
        self.assertEqual((result["left"], result["right"]), (9, 12))

    def test_non_cubic_graph(self):
        self.assertEqual(
            check({"order": 2, "edges": [[0, 1]]})["status"], "outside_hypotheses"
        )

    def test_disconnected_cubic_graph(self):
        edges = list(combinations(range(4), 2)) + list(combinations(range(4, 8), 2))
        self.assertEqual(
            check({"order": 8, "edges": edges})["status"], "outside_hypotheses"
        )

    def test_non_simple_input(self):
        with self.assertRaises(ValueError):
            check({"order": 2, "edges": [[0, 1], [1, 0]]})
