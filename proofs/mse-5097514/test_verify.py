"""Reproduce the witness and exercise the conjecture's hypotheses."""

import json
import unittest
from pathlib import Path

from verify import count_good_edges


class GoodEdgeTests(unittest.TestCase):
    def test_public_witness(self):
        rows = json.loads(
            Path(__file__).with_name("witness.json").read_text(encoding="utf-8")
        )
        self.assertEqual(count_good_edges(rows), 100)
        # Independently transpose the incidence matrix and inspect every marked cell.
        board = [[v in neighbors for v in range(26)] for neighbors in rows]
        columns = list(zip(*board))
        counted = sum(
            marked and sum(row) > sum(columns[v])
            for row in board
            for v, marked in enumerate(row)
        )
        self.assertEqual(counted, 100)

    def test_admissible_control(self):
        rows = [[(u + v) % 26 for v in range(4 + (u < 5))] for u in range(25)]
        self.assertEqual(count_good_edges(rows), 16)

    def test_outside_hypotheses(self):
        rows = [[(u + v) % 26 for v in range(4 + (u < 5))] for u in range(25)]
        with self.assertRaisesRegex(ValueError, "105 edges"):
            count_good_edges([rows[0][1:], *rows[1:]])
        with self.assertRaisesRegex(ValueError, "positive degree"):
            count_good_edges([[v for v in row if v != 25] for row in rows])
        with self.assertRaisesRegex(ValueError, "parallel"):
            count_good_edges([[0, 0], *rows[1:]])


if __name__ == "__main__":
    unittest.main()
