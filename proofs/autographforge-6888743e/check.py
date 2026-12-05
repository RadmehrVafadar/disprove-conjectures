"""Replay AutoGraphForge 6888743e on a finite graph with exact integers."""

import argparse
import json
from functools import cache
from pathlib import Path


def adjacency(graph):
    n = graph["order"]
    if type(n) is not int or n < 0:
        raise ValueError("order must be a nonnegative integer")
    neighbors = [0] * n
    for u, v in graph["edges"]:
        if type(u) is not int or type(v) is not int or not (0 <= u < n and 0 <= v < n):
            raise ValueError("edge endpoint outside the graph")
        if u == v or neighbors[u] & (1 << v):
            raise ValueError("loops and duplicate edges are excluded")
        neighbors[u] |= 1 << v
        neighbors[v] |= 1 << u
    return neighbors


def vertices(mask):
    while mask:
        bit = mask & -mask
        yield bit.bit_length() - 1
        mask -= bit


def is_connected(neighbors):
    if not neighbors:
        return False
    reached = 1
    frontier = 1
    while frontier:
        adjacent = 0
        for v in vertices(frontier):
            adjacent |= neighbors[v]
        frontier = adjacent & ~reached
        reached |= frontier
    return reached.bit_count() == len(neighbors)


def independence_number(neighbors):
    @cache
    def maximum(remaining):
        if not remaining:
            return 0
        bit = remaining & -remaining
        v = bit.bit_length() - 1
        other = remaining ^ bit
        return max(maximum(other), 1 + maximum(other & ~neighbors[v]))

    return maximum((1 << len(neighbors)) - 1)


def double_roman_number(neighbors):
    full = (1 << len(neighbors)) - 1
    best = 2 * len(neighbors)
    for support in range(1, full + 1):
        base_weight = 2 * support.bit_count()
        if base_weight >= best:
            continue
        # A zero vertex with precisely one positive neighbor forces that label to 3.
        threes = 0
        for v in vertices(full ^ support):
            guards = neighbors[v] & support
            if not guards:
                break
            if guards.bit_count() == 1:
                threes |= guards
        else:
            best = min(best, base_weight + threes.bit_count())
    return best


def check(graph):
    neighbors = adjacency(graph)
    if (
        len(neighbors) < 2
        or not is_connected(neighbors)
        or any(line.bit_count() != 3 for line in neighbors)
    ):
        return {"status": "outside_hypotheses"}
    alpha = independence_number(neighbors)
    double_roman = double_roman_number(neighbors)
    left, right = 3 * double_roman, 7 * alpha + 5
    return {
        "status": "counterexample" if left > right else "satisfies",
        "order": len(neighbors),
        "independence_number": alpha,
        "double_roman_domination_number": double_roman,
        "left": left,
        "right": right,
    }


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "graph", nargs="?", type=Path, default=Path(__file__).with_name("witness.json")
    )
    print(json.dumps(check(json.loads(parser.parse_args().graph.read_text("utf-8")))))
