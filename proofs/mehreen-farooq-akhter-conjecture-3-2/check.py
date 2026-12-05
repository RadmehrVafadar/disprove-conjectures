"""Verify a resolving partition for the stated fullerene family using integer distances."""

import argparse
import json
from collections import defaultdict, deque
from itertools import pairwise
from pathlib import Path


def fullerene(n):
    """Transcribe Figure 4, including the two end triangles at each end."""
    if type(n) is not int or n < 1:
        raise ValueError("Conjecture 3.2 requires a positive integer n")
    graph = defaultdict(set)

    def edge(u, v):
        graph[u].add(v)
        graph[v].add(u)

    def path(*vertices):
        for u, v in pairwise(vertices):
            edge(u, v)

    last = 6 * n - 1
    middle = last - 2
    for row, length in [("x", last), ("b", last), ("y", middle), ("z", middle)]:
        path(*(f"{row}{i}" for i in range(1, length + 1)))
    for i in range(1, last + 1, 2):
        edge(f"x{i}", f"b{i}")
    for i in range(2, last, 2):
        edge(f"x{i}", f"y{i - 1}")
        edge(f"b{i}", f"z{i - 1}")
    for i in range(2, middle, 2):
        edge(f"y{i}", f"z{i}")

    for a, i, j in [(1, 1, 1), (5, last, middle)]:
        edge(f"a{a}", f"x{i}")
        edge(f"a{a}", f"b{i}")
        edge(f"a{a}", f"a{a + 1}")
        path(f"a{a + 1}", f"a{a + 2}", f"a{a + 3}", f"a{a + 1}")
        edge(f"a{a + 2}", f"y{j}")
        edge(f"a{a + 3}", f"z{j}")
    return dict(graph)


def distance_from(graph, starts):
    distances = dict.fromkeys(starts, 0)
    queue = deque(starts)
    while queue:
        vertex = queue.popleft()
        for neighbor in graph[vertex]:
            if neighbor not in distances:
                distances[neighbor] = distances[vertex] + 1
                queue.append(neighbor)
    return distances


def representations(graph, parts):
    if not isinstance(parts, list) or not parts:
        raise ValueError("expected a list of nonempty vertex classes")
    if any(not isinstance(part, list) or not part for part in parts):
        raise ValueError("each part must be a nonempty list")
    vertices = [vertex for part in parts for vertex in part]
    if len(vertices) != len(graph) or set(vertices) != set(graph):
        raise ValueError("expected a partition of the entire vertex set")
    columns = [distance_from(graph, part) for part in parts]
    if any(len(column) != len(graph) for column in columns):
        raise ValueError("the graph must be connected")
    return {vertex: tuple(column[vertex] for column in columns) for vertex in graph}


def verify(data):
    graph = fullerene(data["n"])
    parts = data["parts"]
    codes = representations(graph, parts)
    if len(parts) >= 4:
        raise ValueError("a refuting partition must have fewer than four parts")
    if len(set(codes.values())) != len(graph):
        raise ValueError("two vertices have the same distance representation")
    return codes


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "witness",
        nargs="?",
        type=Path,
        default=Path(__file__).with_name("witness.json"),
    )
    witness = json.loads(parser.parse_args().witness.read_text(encoding="utf-8"))
    found = verify(witness)
    print(f"{len(found)} distinct distance triples on {len(found)} vertices")
