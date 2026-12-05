import tempfile
import unittest
from pathlib import Path
from unittest.mock import call, patch

from check_proofs import mathlib_imports, prepare_mathlib, select_changed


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

    def test_warm_cache_does_not_replace_modules_another_checker_is_using(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            project = root / "ci/mathlib"
            proof = root / "proofs/example"
            proof.mkdir(parents=True)
            compiled = project / ".lake/packages/mathlib/.lake/build/lib/lean/Mathlib"
            compiled.mkdir(parents=True)
            (compiled / "One.olean").touch()
            (root / "lean-toolchain").write_text("pinned")
            (project / "lean-toolchain").write_text("pinned")
            (proof / "Proof.lean").write_text(
                "import Mathlib.One\nimport Mathlib.Two\n"
            )
            with (
                patch("check_proofs.ROOT", root),
                patch("check_proofs.PROOFS", root / "proofs"),
                patch("check_proofs.MATHLIB_PROJECT", project),
                patch("check_proofs.run") as run,
            ):
                prepare_mathlib(["example"])
                self.assertEqual(
                    run.call_args_list,
                    [
                        call(
                            ["lake", "exe", "cache", "get", "Mathlib.Two"], cwd=project
                        ),
                        call(["lake", "build", "Hunt"], cwd=project),
                    ],
                )
                (compiled / "Two.olean").touch()
                run.reset_mock()
                prepare_mathlib(["example"])
                run.assert_called_once_with(["lake", "build", "Hunt"], cwd=project)


if __name__ == "__main__":
    unittest.main()
