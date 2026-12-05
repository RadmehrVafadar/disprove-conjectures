"""Check Written on the Wall II 394 directly from a finite simple graph."""

import json
from dataclasses import dataclass
from functools import cache
from itertools import combinations
from pathlib import Path


@dataclass(frozen=True)
class Counts:
    two_domination: int
    matching: int
    degree_two_edges: int
    minimum_local_vertices: tuple[int, ...]

    @property
    def bound(self):
        return self.matching + self.degree_two_edges + len(self.minimum_local_vertices)


def evaluate(order, edges):
    if type(order) is not int or order < 3:
        raise ValueError("the graph must have at least three vertices")
    neighbors = [set() for _ in range(order)]
    for a, b in edges:
        if any(type(v) is not int or not 0 <= v < order for v in (a, b)):
            raise ValueError("endpoint outside the vertex set")
        if a == b or b in neighbors[a]:
            raise ValueError("the graph must be simple")
        neighbors[a].add(b)
        neighbors[b].add(a)

    seen = {0}
    pending = [0]
    while pending:
        new = neighbors[pending.pop()] - seen
        seen.update(new)
        pending.extend(new)
    if len(seen) != order:
        raise ValueError("the graph must be connected")

    vertices = frozenset(range(order))

    def is_two_dominating(choice):
        return all(len(neighbors[v] & choice) >= 2 for v in vertices - choice)

    two_domination = next(
        k
        for k in range(order + 1)
        if any(is_two_dominating(set(choice)) for choice in combinations(vertices, k))
    )

    @cache
    def maximum_matching(remaining):
        if not remaining:
            return 0
        v = min(remaining)
        rest = remaining - {v}
        return max(
            [maximum_matching(rest)]
            + [1 + maximum_matching(rest - {w}) for w in neighbors[v] & rest]
        )

    def local_independence(v):
        hood = neighbors[v]
        for k in range(len(hood), -1, -1):
            for choice in combinations(hood, k):
                if all(b not in neighbors[a] for a, b in combinations(choice, 2)):
                    return k
        raise AssertionError("the empty set is independent")

    local = [local_independence(v) for v in range(order)]
    minimum = min(local)
    degree_two = {v for v in vertices if len(neighbors[v]) == 2}
    return Counts(
        two_domination,
        maximum_matching(vertices),
        sum(b in neighbors[a] for a, b in combinations(degree_two, 2)),
        tuple(v for v in range(order) if local[v] == minimum),
    )


def read_witness():
    return json.loads(Path(__file__).with_name("witness.json").read_text("utf-8"))


if __name__ == "__main__":
    result = evaluate(**read_witness())
    print(f"2-domination number = {result.two_domination}")
    print(f"maximum matching size = {result.matching}")
    print(f"edges between degree-two vertices = {result.degree_two_edges}")
    print(
        f"minimum-local-independence vertices = {list(result.minimum_local_vertices)}"
    )
    if result.two_domination <= result.bound:
        raise SystemExit("the graph satisfies the proposed bound")
    print(f"Counterexample: {result.two_domination} > {result.bound}")
