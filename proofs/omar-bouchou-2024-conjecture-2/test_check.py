import json
import unittest
from itertools import combinations, product
from pathlib import Path

from check import adjacency, check, outer_independent_double_roman_number


def admissible(graph, labels):
    neighbors = [set() for _ in range(graph["order"])]
    for u, v in graph["edges"]:
        neighbors[u].add(v)
        neighbors[v].add(u)
    for v, label in enumerate(labels):
        adjacent = [labels[w] for w in neighbors[v]]
        if label == 0 and (
            0 in adjacent or (3 not in adjacent and adjacent.count(2) < 2)
        ):
            return False
        if label == 1 and not any(other >= 2 for other in adjacent):
            return False
    return True


class ConjectureTests(unittest.TestCase):
    def test_witness(self):
        graph = json.loads(Path(__file__).with_name("witness.json").read_text("utf-8"))
        self.assertEqual(
            check(graph),
            {
                "status": "counterexample",
                "order": 12,
                "minimum_degree": 3,
                "outer_independent_double_roman_number": 14,
                "upper_bound": 13,
            },
        )
        self.assertEqual(sum(graph["labeling"]), 14)
        self.assertTrue(admissible(graph, graph["labeling"]))

    def test_complete_graph_attains_bound(self):
        graph = {"order": 4, "edges": list(combinations(range(4), 2))}
        result = check(graph)
        self.assertEqual(result["status"], "satisfies")
        self.assertEqual(result["outer_independent_double_roman_number"], 5)

    def test_small_degree(self):
        self.assertEqual(
            check({"order": 3, "edges": list(combinations(range(3), 2))}),
            {"status": "outside_hypotheses"},
        )

    def test_disconnected(self):
        edges = list(combinations(range(4), 2)) + list(combinations(range(4, 8), 2))
        self.assertEqual(
            check({"order": 8, "edges": edges}), {"status": "outside_hypotheses"}
        )

    def test_duplicate_edges(self):
        with self.assertRaises(ValueError):
            check({"order": 2, "edges": [(0, 1), (1, 0)]})

    def test_all_four_vertex_graphs_against_definition(self):
        pairs = list(combinations(range(4), 2))
        for edge_mask in range(1 << len(pairs)):
            edges = [edge for i, edge in enumerate(pairs) if edge_mask & (1 << i)]
            graph = {"order": 4, "edges": edges}
            expected = min(
                sum(labels)
                for labels in product(range(4), repeat=4)
                if admissible(graph, labels)
            )
            self.assertEqual(
                outer_independent_double_roman_number(adjacency(graph)), expected
            )
