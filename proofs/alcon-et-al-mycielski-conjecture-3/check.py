"""Compute the neighbor-locating chromatic numbers of a graph and its Mycielskian."""

import argparse
import json
from pathlib import Path


def graph(order, edges):
    if type(order) is not int or order < 1 or not isinstance(edges, list):
        raise ValueError("expected a positive order and a list of undirected edges")
    adjacent = [set() for _ in range(order)]
    for edge in edges:
        if (
            not isinstance(edge, list)
            or len(edge) != 2
            or any(type(v) is not int or not 0 <= v < order for v in edge)
        ):
            raise ValueError("invalid edge endpoints")
        u, v = edge
        if u == v or v in adjacent[u]:
            raise ValueError("a simple graph has no loops or repeated edges")
        adjacent[u].add(v)
        adjacent[v].add(u)
    return adjacent


def mycielskian(adjacent):
    n = len(adjacent)
    original = [neighbors | {n + v for v in neighbors} for neighbors in adjacent]
    shadows = [neighbors | {2 * n} for neighbors in adjacent]
    return original + shadows + [set(range(n, 2 * n))]


def locating(adjacent, colors):
    if any(
        colors[u] == colors[v]
        for u, neighbors in enumerate(adjacent)
        for v in neighbors
    ):
        return False
    signatures = {
        (colors[u], frozenset(colors[v] for v in neighbors))
        for u, neighbors in enumerate(adjacent)
    }
    return len(signatures) == len(adjacent)


def can_color(adjacent, limit):
    """Backtrack over proper partitions in order of first occurrence of a color."""
    vertices = sorted(range(len(adjacent)), key=lambda u: -len(adjacent[u]))
    colors = [-1] * len(vertices)

    def extend(index, used):
        if index == len(vertices):
            return locating(adjacent, colors)
        u = vertices[index]
        banned = {colors[v] for v in adjacent[u]}
        for color in range(min(limit, used + 1)):
            if color in banned:
                continue
            colors[u] = color
            if extend(index + 1, max(used, color + 1)):
                return True
        colors[u] = -1
        return False

    return extend(0, 0)


def number(adjacent, certificate):
    if (
        not isinstance(certificate, list)
        or len(certificate) != len(adjacent)
        or any(type(color) is not int or color < 0 for color in certificate)
    ):
        raise ValueError("expected one nonnegative integer color per vertex")
    if not locating(adjacent, certificate):
        raise ValueError("supplied coloring is not proper and neighbor-locating")
    upper = len(set(certificate))
    return next((k for k in range(1, upper) if can_color(adjacent, k)), upper)


def check(data):
    fields = ("order", "edges", "base_colors", "mycielski_colors")
    if not isinstance(data, dict) or any(field not in data for field in fields):
        raise ValueError("missing graph or coloring fields")
    adjacent = graph(data["order"], data["edges"])
    return number(adjacent, data["base_colors"]), number(
        mycielskian(adjacent), data["mycielski_colors"]
    )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("witness", type=Path)
    args = parser.parse_args()
    try:
        base, lift = check(json.loads(args.witness.read_text(encoding="utf-8")))
    except (OSError, ValueError) as error:
        parser.exit(2, f"Invalid input: {error}\n")
    print(f"Base: {base}. Mycielskian: {lift}. Conjectured: {base + 1}.")
    if lift != base + 1:
        print("Verified counterexample.")
        return 0
    print("The conjectured equality holds for this graph.")
    return 1


if __name__ == "__main__":
    raise SystemExit(main())
