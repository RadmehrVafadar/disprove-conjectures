import itertools
import json
import math
import unittest
from pathlib import Path

from verify import check_two_blocks, make_matrix, verify


def witness():
    return json.loads(Path(__file__).with_name("witness.json").read_text())


class BlockTests(unittest.TestCase):
    def test_witness(self):
        result = verify(witness())
        self.assertEqual(result["two_block_core_minors_checked"], 6434)
        self.assertTrue(result["two_blocks_TU"])
        self.assertEqual(result["minor_determinant"], -2)
        self.assertTrue(result["counterexample"])

    def test_independent_permutation_expansion(self):
        data = witness()
        matrix = make_matrix(data["E"], data["P1"], data["P2"], data["T"])
        minor = [[matrix[i - 1][j - 1] for j in data["columns"]] for i in data["rows"]]
        nonzero = [[j for j, entry in enumerate(r) if entry] for r in minor]
        terms = []
        for cols in itertools.product(*nonzero):
            if len(set(cols)) == len(cols):
                inversions = sum(
                    x > y for i, x in enumerate(cols) for y in cols[i + 1 :]
                )
                terms.append(
                    (-1) ** inversions * math.prod(r[j] for r, j in zip(minor, cols))
                )
        self.assertEqual(terms, [-1, -1])

    def test_satisfying_case(self):
        data = {
            "E": [[0]],
            "P1": [[0]],
            "P2": [[0]],
            "T": 3,
            "rows": [4],
            "columns": [2],
        }
        result = verify(data)
        self.assertEqual(result["minor_determinant"], 1)
        self.assertFalse(result["counterexample"])
        self.assertEqual(check_two_blocks(make_matrix([[0]], [[0]], [[0]], 3)), 0)

    def test_outside_entry_rules(self):
        data = witness()
        data["P1"][0][1] = 1
        with self.assertRaisesRegex(ValueError, "inadmissible entry triple"):
            verify(data)

    def test_two_block_premise(self):
        data = {
            "E": [[1, -1]],
            "P1": [[0, 0]],
            "P2": [[0, 0]],
            "T": 3,
            "rows": [1],
            "columns": [1],
        }
        with self.assertRaisesRegex(ValueError, "two-block matrix"):
            verify(data)

    def test_repeated_row_indices(self):
        data = witness()
        data["rows"][1] = data["rows"][0]
        with self.assertRaisesRegex(ValueError, "duplicate rows"):
            verify(data)


if __name__ == "__main__":
    unittest.main()
