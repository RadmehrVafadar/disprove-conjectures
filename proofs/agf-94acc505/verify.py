"""Check AutoGraphForge 94acc505 on a finite, simple, subcubic tree."""

import json
from functools import cache
from pathlib import Path


def vertices(mask):
    while mask:
        bit = mask & -mask
        yield bit.bit_length() - 1
        mask ^= bit


def spread(burned, neighbors):
    reached = burned
    for vertex in vertices(burned):
        reached |= neighbors[vertex]
    return reached


def tree(order, edges):
    if type(order) is not int or order < 2:
        raise ValueError("the tree must be nontrivial")
    neighbors = [0] * order
    for u, v in edges:
        if any(type(w) is not int or not 0 <= w < order for w in (u, v)):
            raise ValueError("endpoints must be vertices of the tree")
        if u == v or neighbors[u] & (1 << v):
            raise ValueError("the tree must be simple")
        neighbors[u] |= 1 << v
        neighbors[v] |= 1 << u
    if len(edges) != order - 1:
        raise ValueError("a tree of this order needs exactly order - 1 edges")
    if any(row.bit_count() > 3 for row in neighbors):
        raise ValueError("the tree must be subcubic")
    reached = 1
    while (following := spread(reached, neighbors)) != reached:
        reached = following
    if reached.bit_count() != order:
        raise ValueError("the tree must be connected")
    return neighbors


def total_domination_number(neighbors):
    order = len(neighbors)
    by_degree = sorted(range(order), key=lambda v: neighbors[v].bit_count())

    @cache
    def cover(remaining):
        if not remaining:
            return 0
        # A neighbor of this uncovered vertex must be selected.
        u = next(v for v in by_degree if remaining & (1 << v))
        return 1 + min(cover(remaining & ~neighbors[v]) for v in vertices(neighbors[u]))

    return cover((1 << order) - 1)


def burning_number(neighbors):
    order = len(neighbors)
    full = (1 << order) - 1
    # A first ignition at a center burns the tree in radius + 1 rounds.
    balls = [1 << v for v in range(order)]
    upper = 1
    while full not in balls:
        balls = [spread(ball, neighbors) for ball in balls]
        upper += 1

    states = {0}
    for rounds in range(1, upper):
        following = set()
        for burned in states:
            expanded = spread(burned, neighbors)
            if (full ^ expanded).bit_count() <= 1:
                return rounds
            if rounds + 1 < upper:
                for source in vertices(full ^ burned):
                    following.add(expanded | (1 << source))
        states = following
    return upper


def evaluate(order, edges):
    neighbors = tree(order, edges)
    return total_domination_number(neighbors), burning_number(neighbors)


def read_witness():
    return json.loads(Path(__file__).with_name("witness.json").read_text("utf-8"))


if __name__ == "__main__":
    domination, burning = evaluate(**read_witness())
    print(f"total domination number = {domination}, burning number = {burning}")
    print(f"total domination number + 8 = {domination + 8}, 5b = {5 * burning}")
    if domination + 8 <= 5 * burning:
        raise SystemExit("the witness satisfies the proposed inequality")
