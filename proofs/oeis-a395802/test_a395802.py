import json
import unittest
from pathlib import Path

from verify import check, neighbors


def witness():
    return json.loads(Path(__file__).with_name("witness.json").read_text())


class ShellTests(unittest.TestCase):
    def test_witness(self):
        self.assertEqual(check(witness()), (31, 23, 29))

    def test_one_triangle_attains_the_prediction(self):
        data = {
            "hole": {"U": [[0, 0]]},
            "shell": {"H": [[0, 0], [1, 0], [0, 1]], "D": [[0, -1], [-1, 0]]},
        }
        self.assertEqual(check(data), (1, 5, 1))

    def test_incomplete_shell(self):
        data = witness()
        data["shell"]["H"].remove([2, 0])
        with self.assertRaises(ValueError):
            check(data)

    def test_isolated_exterior_cell(self):
        data = witness()
        shell = {kind: data["hole"][kind] + data["shell"][kind] for kind in "HUD"}
        shell["H"].remove([0, 0])  # Leave the center as a trapped exterior cell.
        shell["H"].remove([-1, 0])
        with self.assertRaisesRegex(ValueError, "exterior"):
            check({"hole": {"H": [[-1, 0]]}, "shell": shell})

    def test_incidence_is_symmetric(self):
        for kind in ("U", "D", "H"):
            cell = (kind, 2, -3)
            for other in neighbors(cell):
                self.assertIn(cell, neighbors(other))


if __name__ == "__main__":
    unittest.main()
