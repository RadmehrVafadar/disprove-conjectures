import unittest

from check_proofs import mathlib_imports, select_changed


class Changes(unittest.TestCase):
    def test_change_to_one_result(self):
        self.assertEqual(select_changed({"a", "b"}, ["proofs/b/witness.json"]), ["b"])

    def test_shared_changes_recheck_every_result(self):
        for path in (
            "lean-toolchain",
            "lakefile.toml",
            "lake-manifest.json",
            "Hunt.lean",
            "Hunt/Graph.lean",
            "ci/lean-linux.sha256",
            "ci/mathlib/lake-manifest.json",
            ".github/workflows/proofs.yml",
        ):
            with self.subTest(path=path):
                self.assertEqual(select_changed({"b", "a"}, [path]), ["a", "b"])

    def test_deleted_proof_and_front_page(self):
        self.assertEqual(
            select_changed({"a"}, ["proofs/removed/Proof.lean", "README.md"]), []
        )

    def test_only_mathlib_proofs_request_their_imports(self):
        self.assertEqual(mathlib_imports("import Hunt.Rook\n"), [])
        self.assertEqual(
            mathlib_imports("import Hunt.Rook\nimport Mathlib.Data.Real.Basic\n"),
            ["Mathlib.Data.Real.Basic"],
        )


if __name__ == "__main__":
    unittest.main()
