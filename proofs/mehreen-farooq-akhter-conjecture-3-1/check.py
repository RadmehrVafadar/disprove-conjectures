"""Verify a resolving partition for the stated fullerene family using integer distances."""

import argparse
import json
from collections import defaultdict, deque
from itertools import pairwise
from pathlib import Path


def fullerene(n):
    """Transcribe Figure 3, with all subscripts starting at one."""
    if type(n) is not int or n < 5:
        raise ValueError("Conjecture 3.1 requires an integer n >= 5")
    graph = defaultdict(set)

    def edge(u, v):
        graph[u].add(v)
        graph[v].add(u)

    def path(*vertices):
        for u, v in pairwise(vertices):
            edge(u, v)

    last = 4 * n - 11
    for row in ("x", "y", "b", "c"):
        path(*(f"{row}{i}" for i in range(1, last + 1)))
    for i in range(1, last + 1, 2):
        edge(f"x{i}", f"b{i}")
        edge(f"y{i}", f"c{i}")
    for i in range(2, last, 2):
        edge(f"b{i}", f"c{i}")
    for i in range(2, (last + 1) // 2, 2):
        for row in ("x", "y"):
            edge(f"{row}{i}", f"{row}{last + 1 - i}")

    path("a1", "a2", "a3", "a4", "a5", "a6", "a1")
    endpoints = ("x1", f"x{last}", "z4", f"y{last}", "y1", "z1")
    for i, endpoint in enumerate(endpoints, start=1):
        edge(f"a{i}", endpoint)
    for z, i in [(1, 1), (4, last)]:
        path(f"z{z}", f"z{z + 1}", f"z{z + 2}", f"z{z}")
        edge(f"z{z + 1}", f"b{i}")
        edge(f"z{z + 2}", f"c{i}")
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
