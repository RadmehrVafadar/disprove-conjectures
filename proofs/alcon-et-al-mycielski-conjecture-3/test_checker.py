import json
import unittest
from itertools import product
from pathlib import Path

from check import check, graph, mycielskian


class CheckerTests(unittest.TestCase):
    def setUp(self):
        path = Path(__file__).with_name("witness.json")
        self.witness = json.loads(path.read_text(encoding="utf-8"))

    def test_witness(self):
        self.assertEqual(check(self.witness), (5, 5))

    def test_direct_base_lower_bound(self):
        edges = self.witness["edges"]
        for colors in product(range(4), repeat=7):
            if any(colors[u] == colors[v] for u, v in edges):
                continue
            masks = [0] * 7
            for u, v in edges:
                masks[u] |= 1 << colors[v]
                masks[v] |= 1 << colors[u]
            self.assertLess(len(set(zip(colors, masks))), 7)

    def test_mycielski_edges_independently(self):
        n = self.witness["order"]
        edges = {tuple(edge) for edge in self.witness["edges"]}
        lifted = set(edges)
        for u, v in edges:
            lifted.update(((u, n + v), (v, n + u)))
        lifted.update((n + v, 2 * n) for v in range(n))
        self.assertEqual((len(edges), len(lifted)), (9, 34))
        adjacent = mycielskian(graph(n, self.witness["edges"]))
        self.assertEqual(
            lifted, {(u, v) for u in range(2 * n + 1) for v in adjacent[u] if u < v}
        )
        colors = self.witness["mycielski_colors"]
        masks = [0] * len(colors)
        for u, v in lifted:
            self.assertNotEqual(colors[u], colors[v])
            masks[u] |= 1 << colors[v]
            masks[v] |= 1 << colors[u]
        self.assertEqual(len(set(zip(colors, masks))), 15)

    def test_conjecture_holds_for_single_edge(self):
        self.assertEqual(
            check(
                {
                    "order": 2,
                    "edges": [[0, 1]],
                    "base_colors": [0, 1],
                    "mycielski_colors": [0, 1, 0, 1, 2],
                }
            ),
            (2, 3),
        )

    def test_loop_outside_hypotheses(self):
        self.witness["edges"].append([0, 0])
        with self.assertRaisesRegex(ValueError, "simple graph"):
            check(self.witness)

    def test_coloring_collision(self):
        self.witness["mycielski_colors"][0] = self.witness["mycielski_colors"][1]
        with self.assertRaisesRegex(ValueError, "neighbor-locating"):
            check(self.witness)


if __name__ == "__main__":
    unittest.main()
