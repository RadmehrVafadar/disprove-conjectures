"""Replay the witness and a square on which the predicted equality holds."""

import json
import unittest
from collections import Counter, defaultdict, deque
from itertools import combinations_with_replacement
from pathlib import Path

from check import check


def omitted_pairs(degrees):
    """All multisets of two-color omissions with the given color multiplicities."""
    first = next((i for i, degree in enumerate(degrees) if degree), None)
    if first is None:
        yield ()
        return
    partners = [j for j in range(first + 1, len(degrees)) if degrees[j]]
    for endpoints in combinations_with_replacement(partners, degrees[first]):
        remaining = list(degrees)
        remaining[first] = 0
        for j in endpoints:
            remaining[j] -= 1
        if min(remaining) < 0:
            continue
        pairs = tuple((1 << first) | (1 << j) for j in endpoints)
        for tail in omitted_pairs(remaining):
            yield pairs + tail


def fill_square(rows, columns, k):
    """Try every legal assignment for the prescribed line omissions."""
    size = len(rows)
    palette = (1 << k) - 1
    groups = defaultdict(list)
    available = []
    for i, row in enumerate(rows):
        for j, column in enumerate(columns):
            cell = i * size + j
            available.append(palette & ~(row | column))
            for key in (("row", i), ("column", j), ("absence", row & column)):
                groups[key].append(cell)
    conflicts = [set() for _ in available]
    for group in groups.values():
        for cell in group:
            conflicts[cell].update(group)
    for cell, neighbors in enumerate(conflicts):
        neighbors.remove(cell)

    def search(choices):
        unassigned = [cell for cell, mask in enumerate(choices) if mask]
        if not unassigned:
            return True
        cell = min(unassigned, key=lambda u: choices[u].bit_count())
        for color in range(k):
            bit = 1 << color
            if not (choices[cell] & bit):
                continue
            if any(choices[v] == bit for v in conflicts[cell]):
                continue
            remaining = choices.copy()
            remaining[cell] = 0
            for v in conflicts[cell]:
                remaining[v] &= ~bit
            if search(remaining):
                return True
        return False

    return all(available) and search(available)


def check_two_extra_colors(n):
    """Decide whether a square has an onto locating coloring with n+2 colors."""
    k = n + 2
    tested = 0
    for degrees in combinations_with_replacement(range(n), k):
        if sum(degrees) != 2 * n or sum(d * d for d in degrees) < n * n - k:
            continue
        lines = list(omitted_pairs(tuple(reversed(degrees))))
        for i, rows in enumerate(lines):
            for columns in lines[i:]:
                buckets = Counter(row & col for row in rows for col in columns)
                if any(size > k - mask.bit_count() for mask, size in buckets.items()):
                    continue
                tested += 1
                if fill_square(rows, columns, k):
                    return True, tested
    return False, tested


class CheckerTests(unittest.TestCase):
    def setUp(self):
        witness = Path(__file__).with_name("witness.json")
        self.board = json.loads(witness.read_text(encoding="utf-8"))

    def test_witness(self):
        self.assertEqual(check(self.board), (5, 5, 7))

    def test_independent_graph_distances(self):
        board = self.board
        vertices = [(i, j) for i, row in enumerate(board) for j in range(len(row))]
        adjacent = {
            v: [w for w in vertices if w != v and (w[0] == v[0] or w[1] == v[1])]
            for v in vertices
        }
        self.assertEqual(sum(map(len, adjacent.values())) // 2, 100)
        codes = {v: [] for v in vertices}
        for color in sorted({board[i][j] for i, j in vertices}):
            queue = deque(v for v in vertices if board[v[0]][v[1]] == color)
            distances = dict.fromkeys(queue, 0)
            while queue:
                v = queue.popleft()
                for w in adjacent[v]:
                    self.assertNotEqual(board[v[0]][v[1]], board[w[0]][w[1]])
                    if w not in distances:
                        distances[w] = distances[v] + 1
                        queue.append(w)
            for v in vertices:
                codes[v].append(distances[v])
        self.assertEqual(len({tuple(code) for code in codes.values()}), 25)

    def test_predicted_equality_for_six(self):
        board = [
            [0, 1, 2, 3, 4, 5],
            [2, 5, 8, 1, 3, 4],
            [3, 2, 1, 4, 7, 0],
            [4, 7, 0, 6, 5, 3],
            [6, 3, 5, 0, 1, 2],
            [7, 0, 3, 5, 2, 8],
        ]
        self.assertEqual(check(board), (6, 6, 9))
        self.assertEqual(check_two_extra_colors(6), (False, 61))

    def test_smaller_satisfiable_enumeration(self):
        possible, _ = check_two_extra_colors(5)
        self.assertTrue(possible)

    def test_dimensions_outside_hypotheses(self):
        with self.assertRaisesRegex(ValueError, "outside"):
            check(self.board[:4])

    def test_proper_but_nonlocating(self):
        cyclic = [[(i + j) % 5 for j in range(5)] for i in range(5)]
        with self.assertRaisesRegex(ValueError, "same color code"):
            check(cyclic)

    def test_improper(self):
        self.board[0][0] = self.board[0][1]
        with self.assertRaisesRegex(ValueError, "adjacent"):
            check(self.board)


if __name__ == "__main__":
    unittest.main()
