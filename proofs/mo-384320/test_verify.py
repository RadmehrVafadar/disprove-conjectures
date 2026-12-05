import json
import unittest
from pathlib import Path

from verify import apply, check


class OrbitTests(unittest.TestCase):
    def setUp(self):
        self.data = json.loads(Path(__file__).with_name("witness.json").read_text())

    def test_witness(self):
        self.assertIn("ray index n to 2*n + 0", check(self.data))
        x = 3
        for k in range(32):
            self.assertEqual(x, 2 + 2**k)
            x = apply(self.data["branches"], apply(self.data["branches"], x))

    def test_identity_has_only_bounded_orbits(self):
        self.data["branches"] = [[a, b, a, b] for a, b, _, _ in self.data["branches"]]
        self.assertEqual(check(self.data), "All orbits are fixed points.")

    def test_earlier_nonsurjective_example(self):
        self.data["branches"] = [[1, 2, 2, 4], [2, 2, 1, 2], [0, -1, 1, 1]]
        with self.assertRaisesRegex(ValueError, "not surjective"):
            check(self.data)

    def test_bad_branch_head_certificate(self):
        self.data["head_cycle"].remove(0)
        with self.assertRaisesRegex(ValueError, "omits a branch head"):
            check(self.data)

    def test_bad_ray_certificate(self):
        self.data["steps"] = 1
        with self.assertRaisesRegex(ValueError, "does not establish"):
            check(self.data)

    def test_common_cycle(self):
        self.data["head_cycle"].reverse()
        with self.assertRaisesRegex(ValueError, "does not close"):
            check(self.data)

    def test_overlap_of_image_rays(self):
        self.data["branches"] = [[0, 1, 0, 1], [-1, -1, 0, -1]]
        with self.assertRaisesRegex(ValueError, "disjoint"):
            check(self.data)


if __name__ == "__main__":
    unittest.main()
