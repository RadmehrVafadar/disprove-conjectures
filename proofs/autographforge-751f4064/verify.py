"""Check AutoGraphForge 751f4064 using a planar rotation and integer counts."""

import json
from collections import Counter
from itertools import combinations
from pathlib import Path


def read_witness():
    return json.loads(Path(__file__).with_name("witness.json").read_text("utf-8"))


def vertices(mask):
    while mask:
        bit = mask & -mask
        yield bit.bit_length() - 1
        mask ^= bit


def graph_and_faces(rotation):
    """Read a simple graph and certify its supplied planar rotation system."""
    n = len(rotation)
    graph = [set(row) for row in rotation]
    for v, row in enumerate(rotation):
        if len(row) != len(graph[v]) or any(
            u not in range(n) or u == v or v not in graph[u] for u in row
        ):
            raise ValueError("invalid simple undirected graph")
    if n < 2 or any(len(row) != 3 for row in graph):
        return graph, None

    unseen = set(range(n))
    components = 0
    while unseen:
        components += 1
        stack = [unseen.pop()]
        while stack:
            neighbors = graph[stack.pop()] & unseen
            unseen -= neighbors
            stack.extend(neighbors)

    arcs = {(v, u) for v in range(n) for u in graph[v]}
    edge_count = len(arcs) // 2
    faces = 0
    while arcs:
        faces += 1
        u, v = next(iter(arcs))
        while (u, v) in arcs:
            arcs.remove((u, v))
            row = rotation[v]
            u, v = v, row[(row.index(u) + 1) % len(row)]
    if n - edge_count + faces != 2 * components:
        raise ValueError("the supplied cyclic orders do not certify planarity")
    return graph, faces


def total_domination_number(graph):
    order = len(graph)
    for size in range((order + 2) // 3, order + 1):
        for selection in combinations(range(order), size):
            chosen = set(selection)
            if all(neighbors & chosen for neighbors in graph):
                return size
    raise ValueError("no total dominating set")


def maximal_matching_counts(graph):
    """Each leaf chooses disjoint edges and an independent unmatched set."""
    neighbors = [sum(1 << u for u in row) for row in graph]
    counts = Counter()

    def count(remaining, unmatched, size):
        if remaining == 0:
            counts[size] += 1
            return
        bit = remaining & -remaining
        v = bit.bit_length() - 1
        rest = remaining ^ bit
        if not neighbors[v] & unmatched:
            count(rest, unmatched | bit, size)
        for u in vertices(neighbors[v] & rest):
            count(rest ^ (1 << u), unmatched, size + 1)

    count((1 << len(graph)) - 1, 0, 0)
    return dict(sorted(counts.items()))


def is_maximal_matching(graph, edges):
    used = set()
    for u, v in edges:
        if u not in range(len(graph)) or v not in graph[u] or u in used or v in used:
            return False
        used.update((u, v))
    return all(v in used or row <= used for v, row in enumerate(graph))


def verdict(rotation):
    graph, faces = graph_and_faces(rotation)
    if faces is None:
        return "outside hypotheses"
    minimum = min(maximal_matching_counts(graph))
    return "counterexample" if minimum > total_domination_number(graph) else "satisfies"


def main():
    data = read_witness()
    graph, faces = graph_and_faces(data["rotation"])
    if faces is None:
        raise ValueError("witness fails the cubic or nontrivial hypothesis")
    total = total_domination_number(graph)
    chosen = set(data["total_dominating_set"])
    if len(chosen) != total or not all(row & chosen for row in graph):
        raise ValueError("invalid total dominating set")
    counts = maximal_matching_counts(graph)
    minimum = min(counts)
    chosen_edges = data["maximal_matching"]
    if len(chosen_edges) != minimum or not is_maximal_matching(graph, chosen_edges):
        raise ValueError("invalid maximal matching")
    if minimum <= total:
        raise ValueError("witness satisfies the inequality")
    print(
        f"order={len(graph)}, size={sum(map(len, graph)) // 2}, degree=3, faces={faces}"
    )
    print(f"maximal matchings by size: {counts}")
    print(f"minimum maximal matching={minimum} > total domination={total}")


if __name__ == "__main__":
    main()
