"""Check the regular-palm family and its asymptotic coefficient in exact arithmetic."""

import argparse
import json
from collections import deque
from fractions import Fraction
from itertools import permutations, product
from pathlib import Path


def paired_arms(length, size):
    if type(length) is not int or length < 2 or length % 2:
        raise ValueError("this construction takes a positive even arm length")
    if type(size) is not int or size < 2:
        raise ValueError("each palette must contain at least two colors")
    palettes = [range(1 + j * size, 1 + (j + 1) * size) for j in range(length // 2)]
    for pairs in product(*(permutations(palette, 2) for palette in palettes)):
        yield tuple(color for pair in pairs for color in pair)


def check_coloring(arms):
    if len(arms) < 2 or not arms[0]:
        raise ValueError("a regular palm requires at least two nonempty arms")
    length = len(arms[0])
    adjacent = [[]]
    colors = [0]
    for arm in arms:
        if len(arm) != length:
            raise ValueError(
                "unequal arm lengths lie outside the regular-palm hypothesis"
            )
        parent = 0
        for color in arm:
            if type(color) is not int or color < 0:
                raise ValueError("expected nonnegative integer colors")
            if colors[parent] == color:
                raise ValueError("an edge has equal endpoint colors")
            vertex = len(colors)
            colors.append(color)
            adjacent[parent].append(vertex)
            adjacent.append([parent])
            parent = vertex

    distances = []
    for color in sorted(set(colors)):
        queue = deque(v for v, value in enumerate(colors) if value == color)
        distance = [-1] * len(colors)
        for v in queue:
            distance[v] = 0
        while queue:
            u = queue.popleft()
            for v in adjacent[u]:
                if distance[v] < 0:
                    distance[v] = distance[u] + 1
                    queue.append(v)
        distances.append(distance)
    if len(set(zip(*distances))) != len(colors):
        raise ValueError("two vertices have the same vector of distances to the colors")
    return len(colors), len(distances)


def limiting_powers(length):
    """Compare the kth powers of the constructed and conjectured coefficients."""
    pairs = length // 2
    # At each depth the two local distances recover the ordered pair of colors.
    # The earliest occurrence on another arm gives the lower bound t + first.
    for t in range(1, length + 1):
        for first in range(1, length, 2):
            left, right = abs(t - first), abs(t - first - 1)
            if left == right or max(left, right) >= t + first:
                raise ValueError("unresolved ordered pair")
    # (pairs*p+1)^length / [p*(p-1)]^pairs has equal numerator and
    # denominator degrees when length = 2*pairs. Divide leading coefficients.
    return Fraction(pairs**length), 4 * Fraction(length - 1, 2) ** length


def check(data):
    if (
        not isinstance(data, dict)
        or not {"arm_length", "example_palette_size"} <= data.keys()
    ):
        raise ValueError("expected arm_length and example_palette_size")
    length, size = data["arm_length"], data["example_palette_size"]
    arms = list(paired_arms(length, size))
    expected = (size * (size - 1)) ** (length // 2)
    vertices, colors = check_coloring(arms)
    if len(arms) != expected or (vertices, colors) != (
        1 + length * expected,
        1 + size * (length // 2),
    ):
        raise ValueError("unexpected arm, vertex or color count")
    bound, prediction = limiting_powers(length)
    return len(arms), vertices, colors, bound, prediction


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("witness", type=Path)
    args = parser.parse_args()
    try:
        arms, vertices, colors, bound, prediction = check(
            json.loads(args.witness.read_text(encoding="utf-8"))
        )
    except (OSError, ValueError) as error:
        parser.exit(2, f"Invalid input: {error}\n")
    print(
        f"Finite replay: {arms} arms, {vertices} distinct distance vectors, {colors} colors."
    )
    print(f"Limiting coefficient powers: upper bound {bound}, conjecture {prediction}.")
    return 0 if bound < prediction else 1


if __name__ == "__main__":
    raise SystemExit(main())
