"""Select affected results and check each independently at the requested revision."""

import argparse
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PROOFS = ROOT / "proofs"
MATHLIB_PROJECT = ROOT / "ci" / "mathlib"
SHARED = {"lean-toolchain", "lakefile.toml", "lake-manifest.json", "Hunt.lean"}


def affected(base=None, head="HEAD"):
    tracked = (
        subprocess.check_output(
            ["git", "ls-files", "-z", "--", "proofs/*/README.md"], cwd=ROOT
        )
        .decode()
        .split("\0")
    )
    results = {p.split("/")[1] for p in tracked if p and (ROOT / p).is_file()}
    if not base or set(base) == {"0"}:
        return sorted(results)
    if subprocess.run(
        ["git", "cat-file", "-e", f"{base}^{{commit}}"],
        cwd=ROOT,
        capture_output=True,
        check=False,
    ).returncode:
        return sorted(results)
    paths = (
        subprocess.check_output(
            ["git", "diff", "--no-renames", "--name-only", "-z", base, head, "--"],
            cwd=ROOT,
        )
        .decode()
        .split("\0")
    )
    return select_changed(results, paths)


def select_changed(results, paths):
    if any(
        p in SHARED or p.startswith(("Hunt/", "ci/", ".github/workflows/"))
        for p in paths
    ):
        return sorted(results)
    return sorted({p.split("/")[1] for p in paths if p.startswith("proofs/")} & results)


def run(args, **kwargs):
    kwargs.setdefault("cwd", ROOT)
    subprocess.run(args, check=True, **kwargs)


def mathlib_imports(source):
    return re.findall(r"^import (Mathlib(?:\.\w+)*)\s*$", source, re.MULTILINE)


def prepare_mathlib(names):
    imports = set()
    for name in names:
        proof = PROOFS / name / "Proof.lean"
        if proof.is_file():
            imports.update(mathlib_imports(proof.read_text(encoding="utf-8")))
    if imports:
        if (MATHLIB_PROJECT / "lean-toolchain").read_text().strip() != (
            ROOT / "lean-toolchain"
        ).read_text().strip():
            raise ValueError(
                "the mathlib project and the root require different Lean releases"
            )
        compiled = MATHLIB_PROJECT / ".lake/packages/mathlib/.lake/build/lib/lean"
        missing = sorted(
            name
            for name in imports
            if not compiled.joinpath(*name.split(".")).with_suffix(".olean").is_file()
        )
        if missing:
            run(["lake", "exe", "cache", "get", *missing], cwd=MATHLIB_PROJECT)
        run(["lake", "build", "Hunt"], cwd=MATHLIB_PROJECT)


def check_lean(folder):
    source = (folder / "Proof.lean").read_text(encoding="utf-8")
    project = (
        ["lake", "--dir", str(MATHLIB_PROJECT)] if mathlib_imports(source) else ["lake"]
    )
    # Ask Lean for the transitive axioms of the actual result declaration.
    with tempfile.TemporaryDirectory() as tmp:
        audit = Path(tmp) / "Audit.lean"
        audit.write_text(source + "\n#print axioms counterexample\n", encoding="utf-8")
        result = subprocess.run(
            [*project, "env", "lean", "-DwarningAsError=true", str(audit)],
            cwd=ROOT,
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
            check=False,
        )
    output = result.stdout + result.stderr
    print(output, end="")
    if result.returncode or "sorryAx" in output:
        raise ValueError("Lean compilation or admission check failed")
    if "'counterexample' does not depend on any axioms" in output:
        return
    match = re.search(r"'counterexample' depends on axioms:\s*\[([^\]]*)\]", output)
    if not match:
        raise ValueError("the final theorem's axiom report is missing")
    allowed = {
        "propext",
        "Classical.choice",
        "Quot.sound",
        "Lean.ofReduceBool",
        "Lean.trustCompiler",
    }
    axioms = {x.strip() for x in match[1].split(",") if x.strip()}
    if axioms - allowed:
        raise ValueError(f"unexpected proof axioms: {sorted(axioms - allowed)}")


def check_paper(folder):
    pdf = (folder / "paper.pdf").read_bytes()
    if not pdf.startswith(b"%PDF-") or b"%%EOF" not in pdf[-1024:]:
        raise ValueError("the committed paper.pdf is missing or incomplete")
    with tempfile.TemporaryDirectory() as tmp:
        if shutil.which("tectonic"):
            run(["tectonic", "--outdir", tmp, str(folder / "paper.tex")])
            if not (Path(tmp) / "paper.pdf").is_file():
                raise ValueError("Tectonic did not produce the paper")
            return
        command = [
            "pdflatex",
            "-interaction=nonstopmode",
            "-halt-on-error",
            "-no-shell-escape",
            f"-output-directory={tmp}",
            str(folder / "paper.tex"),
        ]
        for _ in range(2):
            subprocess.run(command, cwd=folder, check=True, stdout=subprocess.DEVNULL)
        if not (Path(tmp) / "paper.pdf").is_file():
            raise ValueError("LaTeX did not produce the paper")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("mode", choices=("list", "lean", "paper", "python"))
    parser.add_argument("--base")
    parser.add_argument("--head", default="HEAD")
    args = parser.parse_args()
    names = affected(args.base, args.head)
    mathlib_error = None
    if args.mode == "list":
        print("\n".join(names))
        return 0
    if args.mode == "lean" and names:
        pin = (ROOT / "lean-toolchain").read_text().strip().split(":v")[-1]
        version = subprocess.check_output(["lean", "--version"], cwd=ROOT, text=True)
        if not re.search(rf"\bversion {re.escape(pin)}(?:,|\s|\))", version):
            raise ValueError(f"expected Lean {pin}, found {version.strip()}")
        run(["lake", "build"])
        run(["lake", "env", "lean", "-DwarningAsError=true", "ci/TestGraph.lean"])
        try:
            prepare_mathlib(names)
        except (OSError, ValueError, subprocess.CalledProcessError) as error:
            mathlib_error = error
    failures = []
    verified = []
    for name in names:
        print(f"Checking {name}", flush=True)
        folder = PROOFS / name
        try:
            if args.mode == "lean":
                if mathlib_error is not None and mathlib_imports(
                    (folder / "Proof.lean").read_text(encoding="utf-8")
                ):
                    raise ValueError(f"mathlib setup failed: {mathlib_error}")
                check_lean(folder)
                verified.append(name)
            elif args.mode == "paper":
                check_paper(folder)
            else:
                run(
                    [
                        sys.executable,
                        "-B",
                        "-m",
                        "unittest",
                        "discover",
                        "-s",
                        str(folder),
                        "-v",
                    ]
                )
        except (OSError, ValueError, subprocess.CalledProcessError) as error:
            print(f"{name}: {error}", file=sys.stderr, flush=True)
            failures.append(name)
    if failures:
        print(f"Failed: {', '.join(failures)}", file=sys.stderr)
    summary, revision = os.getenv("GITHUB_STEP_SUMMARY"), os.getenv("GITHUB_SHA")
    if args.mode == "lean" and summary and revision:
        with Path(summary).open("a", encoding="utf-8") as log:
            log.write(f"### Lean checks at `{revision}`\n\n")
            for name in verified:
                log.write(f"- Lean-verified `{name}`\n")
            for name in failures:
                log.write(f"- Failed `{name}`\n")
    return int(bool(failures))


if __name__ == "__main__":
    raise SystemExit(main())
