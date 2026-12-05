"""Check the connected form of Omar and Bouchou's Conjecture 2."""

import argparse
import json
from pathlib import Path


def adjacency(graph):
    order = graph["order"]
    if type(order) is not int or order < 0:
        raise ValueError("order must be a nonnegative integer")
    neighbors = [0] * order
    for u, v in graph["edges"]:
        if (
            type(u) is not int
            or type(v) is not int
            or not (0 <= u < order and 0 <= v < order)
        ):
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
        mask ^= bit


def is_connected(neighbors):
    if not neighbors:
        return False
    reached = 1
    pending = [0]
    while pending:
        newly_reached = neighbors[pending.pop()] & ~reached
        reached |= newly_reached
        pending.extend(vertices(newly_reached))
    return reached.bit_count() == len(neighbors)


def outer_independent_double_roman_number(neighbors):
    n = len(neighbors)
    full = (1 << n) - 1
    zero_sets = [
        mask
        for mask in range(full + 1)
        if all(not (neighbors[v] & mask) for v in vertices(mask))
    ]
    best = 2 * n  # The all-two labeling is admissible.
    for guards in range(full + 1):
        # Guards are exactly the vertices with labels 2 or 3.
        weak = full ^ guards
        if any(not (neighbors[v] & guards) for v in vertices(weak)):
            continue
        for zeros in zero_sets:
            if zeros & guards:
                continue
            base = n + guards.bit_count() - zeros.bit_count()
            if base >= best:
                continue
            threes = 0
            for v in vertices(zeros):
                defenders = neighbors[v] & guards
                if defenders.bit_count() == 1:
                    threes |= defenders
            best = min(best, base + threes.bit_count())
    return best


def check(graph):
    neighbors = adjacency(graph)
    minimum_degree = min((row.bit_count() for row in neighbors), default=0)
    if minimum_degree < 3 or not is_connected(neighbors):
        return {"status": "outside_hypotheses"}
    value = outer_independent_double_roman_number(neighbors)
    bound = len(neighbors) + 1
    return {
        "status": "counterexample" if value > bound else "satisfies",
        "order": len(neighbors),
        "minimum_degree": minimum_degree,
        "outer_independent_double_roman_number": value,
        "upper_bound": bound,
    }


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "graph", nargs="?", type=Path, default=Path(__file__).with_name("witness.json")
    )
    print(json.dumps(check(json.loads(parser.parse_args().graph.read_text("utf-8")))))
