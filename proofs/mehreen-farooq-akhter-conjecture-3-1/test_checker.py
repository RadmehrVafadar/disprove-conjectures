import itertools
import json
import unittest
from pathlib import Path

from check import fullerene, representations, verify


class CertificateTests(unittest.TestCase):
    def setUp(self):
        self.data = json.loads(
            Path(__file__).with_name("witness.json").read_text(encoding="utf-8")
        )
        self.graph = fullerene(self.data["n"])

    def test_witness_and_distance_certificate(self):
        measured = verify(self.data)
        table = {v: tuple(row) for v, row in self.data["distance_table"].items()}
        self.assertEqual(measured, table)
        for column, part in enumerate(self.data["parts"]):
            for vertex, neighbors in self.graph.items():
                value = table[vertex][column]
                self.assertEqual(value == 0, vertex in part)
                self.assertTrue(
                    all(abs(value - table[w][column]) <= 1 for w in neighbors)
                )
                if value:
                    self.assertTrue(
                        any(table[w][column] == value - 1 for w in neighbors)
                    )

    def test_family_structure(self):
        self.assertEqual(len(self.graph), 48)
        self.assertTrue(all(len(neighbors) == 3 for neighbors in self.graph.values()))
        self.assertEqual(sum(map(len, self.graph.values())) // 2, 72)

    def test_four_part_partition_from_source(self):
        singletons = ["a5", "z2", "z5"]
        parts = [[v] for v in singletons] + [sorted(set(self.graph) - set(singletons))]
        codes = representations(self.graph, parts)
        self.assertEqual(len(set(codes.values())), len(self.graph))
        with self.assertRaisesRegex(ValueError, "fewer than four"):
            verify({**self.data, "parts": parts})

    def test_exact_dimension_four_control(self):
        # K4 is a cubic plane graph with four triangular faces.
        vertices = list("abcd")
        complete = {u: set(vertices) - {u} for u in vertices}
        for parts in range(1, 5):
            resolving = False
            for colors in itertools.product(range(parts), repeat=4):
                if set(colors) != set(range(parts)):
                    continue
                partition = [
                    [u for u, k in zip(vertices, colors) if k == j]
                    for j in range(parts)
                ]
                codes = representations(complete, partition)
                resolving |= len(set(codes.values())) == 4
            self.assertEqual(resolving, parts == 4)

    def test_collision_and_invalid_partition(self):
        with self.assertRaisesRegex(ValueError, "same distance"):
            verify({**self.data, "parts": [list(self.graph)]})
        duplicate = [*self.data["parts"], [self.data["parts"][0][0]]]
        with self.assertRaisesRegex(ValueError, "entire vertex set"):
            verify({**self.data, "parts": duplicate})

    def test_outside_hypotheses(self):
        for value in (4, False, 1.2):
            with self.assertRaises(ValueError):
                verify({**self.data, "n": value})


if __name__ == "__main__":
    unittest.main()
