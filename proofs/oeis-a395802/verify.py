"""Check a finite hole and shell in the triangular vertex-face incidence graph."""

import argparse
import json
from pathlib import Path

Cell = tuple[str, int, int]


def parse_cells(groups: dict) -> set[Cell]:
    if not isinstance(groups, dict) or not set(groups) <= {"H", "U", "D"}:
        raise ValueError("cell kinds must be H, U or D")
    cells = set()
    for kind, coordinates in groups.items():
        if not isinstance(coordinates, list):
            raise TypeError("each cell kind requires a list of coordinates")
        for pair in coordinates:
            if (
                not isinstance(pair, list)
                or len(pair) != 2
                or any(type(i) is not int for i in pair)
            ):
                raise ValueError("each cell requires two integer coordinates")
            cell = (kind, *pair)
            if cell in cells:
                raise ValueError("duplicate cell")
            cells.add(cell)
    return cells


def neighbors(cell: Cell) -> tuple[Cell, ...]:
    kind, i, j = cell
    if kind == "U":
        return (("H", i, j), ("H", i + 1, j), ("H", i, j + 1))
    if kind == "D":
        return (("H", i + 1, j + 1), ("H", i + 1, j), ("H", i, j + 1))
    return (
        ("U", i, j),
        ("U", i - 1, j),
        ("U", i, j - 1),
        ("D", i - 1, j - 1),
        ("D", i - 1, j),
        ("D", i, j - 1),
    )


def connected(cells: set[Cell]) -> bool:
    if not cells:
        return False
    start = next(iter(cells))
    visited = {start}
    pending = [start]
    while pending:
        for neighbor in neighbors(pending.pop()):
            if neighbor in cells and neighbor not in visited:
                visited.add(neighbor)
                pending.append(neighbor)
    return len(visited) == len(cells)


def exterior_connected(occupied: set[Cell]) -> bool:
    # Enclose all cell corners in a triangular-grid rectangle with a free collar.
    low_i = min(i for _, i, _ in occupied) - 2
    high_i = max(i for _, i, _ in occupied) + 3
    low_j = min(j for _, _, j in occupied) - 2
    high_j = max(j for _, _, j in occupied) + 3
    patch = {
        ("H", i, j) for i in range(low_i, high_i + 1) for j in range(low_j, high_j + 1)
    }
    patch.update(
        (k, i, j)
        for k in ("U", "D")
        for i in range(low_i, high_i)
        for j in range(low_j, high_j)
    )
    return connected(patch - occupied)


def check(data: dict) -> tuple[int, int, int]:
    if not isinstance(data, dict) or set(data) != {"hole", "shell"}:
        raise ValueError("expected a hole and a shell")
    hole = parse_cells(data["hole"])
    shell = parse_cells(data["shell"])
    if hole & shell:
        raise ValueError("hole and shell overlap")
    if not connected(hole) or not connected(shell):
        raise ValueError("the hole and shell must each be nonempty and connected")
    occupied = hole | shell
    if any(other not in occupied for cell in hole for other in neighbors(cell)):
        raise ValueError("the shell misses an edge neighbor of the hole")
    if not exterior_connected(occupied):
        raise ValueError("the exterior is disconnected")
    return len(hole), len(shell), (len(shell) ** 2 + 6) // 18


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "witness",
        type=Path,
        nargs="?",
        default=Path(__file__).with_name("witness.json"),
    )
    args = parser.parse_args()
    try:
        hole, shell, bound = check(json.loads(args.witness.read_text(encoding="utf-8")))
    except (TypeError, ValueError, OSError) as error:
        print(f"Ineligible input: {error}")
        return 2
    print(f"Hole = {hole}, shell = {shell}, proposed maximum = {bound}.")
    return 0 if hole > bound else 1


if __name__ == "__main__":
    raise SystemExit(main())
