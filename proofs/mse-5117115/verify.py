"""Verify a hitting-time game and compare its optimal and shortest-path moves."""

import argparse
import json
from collections import deque
from fractions import Fraction
from pathlib import Path


def check(data: dict) -> tuple[set[int], set[int]]:
    """Return the optimal and shortest-path first moves for a valid certificate."""
    fields = (
        "start",
        "target",
        "chance_numerator",
        "chance_denominator",
        "value_denominator",
    )
    if not isinstance(data, dict) or any(type(data.get(k)) is not int for k in fields):
        raise ValueError("vertex labels and rational parameters must be integers")
    denom = data["chance_denominator"]
    if denom <= 0 or not 0 < data["chance_numerator"] <= denom:
        raise ValueError("the probability must be in (0, 1]")
    p = Fraction(data["chance_numerator"], denom)
    if (2 - p) ** 2 >= 2:
        raise ValueError("the probability must exceed the proposed threshold")

    nums = data.get("value_numerators")
    scale = data["value_denominator"]
    if not isinstance(nums, list) or not nums or scale <= 0:
        raise ValueError("expected a nonempty vector and positive denominator")
    if any(type(x) is not int or x < 0 for x in nums):
        raise ValueError("the value numerators must be nonnegative integers")
    n = len(nums)
    start, target = data["start"], data["target"]
    if not 0 <= start < n or not 0 <= target < n or nums[target] != 0:
        raise ValueError("invalid start, target or terminal value")

    adj = [set() for _ in range(n)]
    if not isinstance(data.get("edges"), list):
        raise TypeError("expected a list of undirected edges")
    for edge in data["edges"]:
        if not isinstance(edge, list) or len(edge) != 2:
            raise ValueError("each edge needs two endpoints")
        if any(type(v) is not int or not 0 <= v < n for v in edge):
            raise ValueError("invalid edge endpoint")
        u, v = edge
        if u == v or v in adj[u]:
            raise ValueError("the graph must be simple")
        adj[u].add(v)
        adj[v].add(u)

    distance = {target: 0}
    queue = deque([target])
    while queue:
        u = queue.popleft()
        for v in adj[u]:
            if v not in distance:
                distance[v] = distance[u] + 1
                queue.append(v)
    if len(distance) != n:
        raise ValueError("the graph must be connected")

    for u, neighbors in enumerate(adj):
        if u == target:
            continue
        low = min(nums[v] for v in neighbors)
        high = max(nums[v] for v in neighbors)
        if nums[u] != scale + p * low + (1 - p) * high:
            raise ValueError(f"the Bellman equation fails at vertex {u}")
    if start == target:
        return set(), set()
    best = min(nums[v] for v in adj[start])
    optimal = {v for v in adj[start] if nums[v] == best}
    shortest = {v for v in adj[start] if distance[v] == distance[start] - 1}
    return optimal, shortest


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "file", nargs="?", type=Path, default=Path(__file__).with_name("witness.json")
    )
    args = parser.parse_args()
    try:
        data = json.loads(args.file.read_text(encoding="utf-8"))
        optimal, shortest = check(data)
    except (TypeError, ValueError, OSError) as exc:
        parser.exit(2, f"Invalid certificate: {exc}\n")
    print(
        f"Optimal first moves {sorted(optimal)}, shortest-path first moves {sorted(shortest)}"
    )
    return 0 if optimal and optimal.isdisjoint(shortest) else 1


if __name__ == "__main__":
    raise SystemExit(main())
