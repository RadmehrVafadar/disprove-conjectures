"""Exact matching and two-color domination for a hub with planar branches."""

import json
from functools import cache
from itertools import combinations
from pathlib import Path


def read_witness():
    return json.loads(Path(__file__).with_name("witness.json").read_text("utf-8"))


def make_graph(branches):
    """Join edge-subdivided tetrahedra and rung-subdivided prisms to vertex 0."""
    graph = [set()]
    for branch in branches:
        if branch == "tetrahedron":
            order = 4
            edges = set(combinations(range(4), 2))
            divided = (0, 1)
        elif branch == "triangular prism":
            order = 6
            edges = set(combinations(range(3), 2)) | set(combinations(range(3, 6), 2))
            edges.update((i, i + 3) for i in range(3))
            divided = (0, 3)
        else:
            raise ValueError(f"unknown branch {branch!r}")
        edges.remove(divided)
        edges.update((i, order) for i in divided)
        start = len(graph)
        graph.extend(set() for _ in range(order + 1))
        for i, j in edges:
            graph[start + i].add(start + j)
            graph[start + j].add(start + i)
        graph[0].add(start + order)
        graph[start + order].add(0)
    return graph


def vertices(mask):
    while mask:
        bit = mask & -mask
        yield bit.bit_length() - 1
        mask ^= bit


def matching_number(graph):
    neighbors = [sum(1 << v for v in row) for row in graph]

    @cache
    def biggest(remaining):
        if not remaining:
            return 0
        bit = remaining & -remaining
        u = bit.bit_length() - 1
        rest = remaining ^ bit
        best = biggest(rest)
        for v in vertices(neighbors[u] & rest):
            best = max(best, 1 + biggest(rest ^ (1 << v)))
        return best

    return biggest((1 << len(graph)) - 1)


def rainbow_number(graph, singleton):
    # State 2*v+c asks whether v is colored or sees color c on a neighbor.
    cover = [
        (3 << (2 * v)) | sum(1 << (2 * u + color) for u in graph[v])
        for v in range(len(graph))
        for color in (0, 1)
    ]
    states = len(cover)
    choices = [
        tuple(i for i, mask in enumerate(cover) if mask & (1 << state))
        for state in range(states)
    ]
    capacity = max(mask.bit_count() for mask in cover)

    @cache
    def possible(missing, forbidden, budget):
        if not missing:
            return True
        if missing.bit_count() > budget * capacity:
            return False
        # Choose the state with the least total coverage amongst its choices.
        pivot = min(
            vertices(missing),
            key=lambda state: sum(
                (cover[i] & missing).bit_count()
                for i in choices[state]
                if not forbidden & (1 << i)
            ),
        )
        for i in choices[pivot]:
            if forbidden & (1 << i):
                continue
            barred = forbidden | (1 << (i ^ 1)) if singleton else 0
            if possible(missing & ~cover[i], barred, budget - 1):
                return True
        return False

    for weight in range((states + capacity - 1) // capacity, len(graph) + 1):
        if possible((1 << states) - 1, 0, weight):
            return weight
    raise ValueError("no rainbow labeling")


def valid_singletons(graph, red, blue):
    red, blue = set(red), set(blue)
    colored = red | blue
    return (
        not red & blue
        and colored <= set(range(len(graph)))
        and all(
            v in colored or (row & red and row & blue) for v, row in enumerate(graph)
        )
    )


def valid_matching(graph, edges):
    endpoints = set()
    for u, v in edges:
        if (
            u not in range(len(graph))
            or v not in graph[u]
            or u in endpoints
            or v in endpoints
        ):
            return False
        endpoints.update((u, v))
    return True


def evaluate(branches):
    graph = make_graph(branches)
    # Each allowed branch is planar, and attaching planar components by bridges
    # preserves planarity. The hub is the only vertex whose degree can vary.
    if len(graph) < 2 or any(len(row) != 3 for row in graph):
        return None
    return (
        matching_number(graph),
        rainbow_number(graph, True),
        rainbow_number(graph, False),
    )


def main():
    data = read_witness()
    graph = make_graph(data["branches"])
    values = evaluate(data["branches"])
    if values is None:
        raise ValueError("witness outside hypotheses")
    matching, singleton, unrestricted = values
    if not valid_matching(graph, data["matching"]) or len(data["matching"]) != matching:
        raise ValueError("invalid matching certificate")
    if not valid_singletons(graph, data["red"], data["blue"]):
        raise ValueError("invalid rainbow certificate")
    if (
        len(data["red"]) + len(data["blue"]) != singleton
        or not matching < unrestricted <= singleton
    ):
        raise ValueError("witness fails the claimed disproof")
    print(
        f"order={len(graph)}, size={sum(map(len, graph)) // 2}, degree=3, planar by construction"
    )
    print(
        f"singleton rainbow={singleton}, set-valued rainbow={unrestricted}, matching={matching}"
    )


if __name__ == "__main__":
    main()
