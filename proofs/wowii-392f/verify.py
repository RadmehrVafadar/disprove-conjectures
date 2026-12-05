"""Calculate both sides of Graffiti.pc 392f exactly from an edge list."""

import json
from functools import cache
from pathlib import Path
from typing import NamedTuple


class Values(NamedTuple):
    two_domination: int
    matching: int
    neighborhood_matching: int
    one_neighbor: int

    @property
    def bound(self):
        return self.matching + self.neighborhood_matching + self.one_neighbor


def two_domination_number(neighbors):
    # For each neighbor u of v, D must meet {v} union (N(v) minus {u}).
    # If v is outside D, this is exactly the condition that it sees two members.
    clauses = {
        frozenset({v} | (hood - {u})) for v, hood in enumerate(neighbors) for u in hood
    }
    minimal = []
    for clause in sorted(clauses, key=lambda c: (len(c), sorted(c))):
        if not any(earlier <= clause for earlier in minimal):
            minimal.append(clause)
    hits = [0] * len(neighbors)
    for i, clause in enumerate(minimal):
        for v in clause:
            hits[v] |= 1 << i

    @cache
    def minimum_cover(unmet):
        if not unmet:
            return 0
        i = (unmet & -unmet).bit_length() - 1
        return 1 + min(minimum_cover(unmet & ~hits[v]) for v in minimal[i])

    return minimum_cover((1 << len(minimal)) - 1)


def evaluate(order, edges):
    if type(order) is not int or order <= 2:
        raise ValueError("expected more than two vertices")
    neighbors = [set() for _ in range(order)]
    for a, b in edges:
        if any(type(v) is not int or not 0 <= v < order for v in (a, b)):
            raise ValueError("invalid endpoint")
        if a == b or a in neighbors[b]:
            raise ValueError("expected a simple graph")
        neighbors[a].add(b)
        neighbors[b].add(a)
    vertices = frozenset(range(order))
    seen = {0}
    stack = [0]
    while stack:
        extra = neighbors[stack.pop()] - seen
        seen.update(extra)
        stack.extend(extra)
    if seen != vertices:
        raise ValueError("expected a connected graph")

    @cache
    def matching(remaining):
        if not remaining:
            return 0
        v = min(remaining)
        rest = remaining - {v}
        best = matching(rest)
        for u in neighbors[v] & rest:
            best = max(best, 1 + matching(rest - {u}))
        return best

    minimum_degree = min(map(len, neighbors))
    near_minimum = set().union(
        *(hood for hood in neighbors if len(hood) == minimum_degree)
    )
    near_two = frozenset().union(*(hood for hood in neighbors if len(hood) == 2))
    return Values(
        two_domination_number(neighbors),
        matching(vertices),
        matching(near_two),
        sum(len(hood & near_minimum) == 1 for hood in neighbors),
    )


def witness():
    return json.loads(Path(__file__).with_name("witness.json").read_text("utf-8"))


if __name__ == "__main__":
    values = evaluate(**witness())
    print(f"2-domination number = {values.two_domination}")
    print(f"matching number = {values.matching}")
    print(f"matching number on N(A2) = {values.neighborhood_matching}")
    print(f"vertices with one neighbor in N(A) = {values.one_neighbor}")
    if values.two_domination <= values.bound:
        raise SystemExit("the graph satisfies the inequality")
    print(f"Counterexample: {values.two_domination} > {values.bound}")
