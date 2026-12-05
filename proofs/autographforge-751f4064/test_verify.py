import unittest

from verify import (
    graph_and_faces,
    is_maximal_matching,
    maximal_matching_counts,
    read_witness,
    total_domination_number,
    verdict,
)


class CubicPlanarTests(unittest.TestCase):
    def test_witness_and_certificates(self):
        data = read_witness()
        graph, faces = graph_and_faces(data["rotation"])
        self.assertEqual(faces, 11)
        self.assertEqual(verdict(data["rotation"]), "counterexample")
        self.assertEqual(total_domination_number(graph), 6)
        self.assertEqual(min(maximal_matching_counts(graph)), 7)
        self.assertTrue(is_maximal_matching(graph, data["maximal_matching"]))
        self.assertFalse(is_maximal_matching(graph, data["maximal_matching"][:-1]))

    def test_tetrahedron_satisfies(self):
        rotation = [[1, 2, 3], [0, 3, 2], [0, 1, 3], [0, 2, 1]]
        graph, faces = graph_and_faces(rotation)
        self.assertEqual(faces, 4)
        self.assertEqual(verdict(rotation), "satisfies")
        self.assertEqual(maximal_matching_counts(graph), {2: 3})
        self.assertEqual(total_domination_number(graph), 2)

    def test_noncubic_cycle_and_trivial_graph(self):
        self.assertEqual(
            verdict([[1, 3], [0, 2], [1, 3], [0, 2]]), "outside hypotheses"
        )
        self.assertEqual(verdict([[]]), "outside hypotheses")

    def test_nonplanar_graph_rejected_by_embedding_check(self):
        bipartite = [[3, 4, 5] for _ in range(3)] + [[0, 1, 2] for _ in range(3)]
        with self.assertRaisesRegex(ValueError, "certify planarity"):
            verdict(bipartite)

    def test_malformed_graph(self):
        with self.assertRaisesRegex(ValueError, "simple undirected"):
            verdict([[1], []])


if __name__ == "__main__":
    unittest.main()
