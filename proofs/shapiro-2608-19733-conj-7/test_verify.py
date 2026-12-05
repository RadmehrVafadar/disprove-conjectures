import json
import unittest
from pathlib import Path

from verify import automaton, coefficients, verify


def witness():
    return json.loads(Path(__file__).with_name("witness.json").read_text())


class DenominatorTests(unittest.TestCase):
    def test_counterexample(self):
        result = verify(witness())
        self.assertTrue(result["counterexample"])
        self.assertEqual(result["reachable_nonempty_states"], 9)
        self.assertEqual(result["verified_coefficients"], 160)

    def test_known_formula_with_geometric_denominator(self):
        data = witness()
        data.update(
            composition=[1, 3],
            numerator_degree_in_t=8,
            denominator_coefficients_in_t_squared=[1, 1],
        )
        result = verify(data)
        self.assertEqual(result["geometric_factor_lengths"], (2,))
        self.assertFalse(result["counterexample"])

    def test_nonanchored(self):
        self.assertEqual(verify({"composition": [2, 1]}), {"anchored": False})

    def test_incorrect_coefficient(self):
        data = witness()
        data["denominator_coefficients_in_t_squared"][2] = 3
        with self.assertRaisesRegex(ValueError, "degree 28"):
            verify(data)

    def test_second_composition(self):
        data = witness()
        data["composition"] = [5, 1, 3, 5]
        self.assertTrue(verify(data)["counterexample"])

    def test_small_direct_merge_and_insert_enumeration(self):
        parts, limit = (1, 2, 1), 12
        by_weight = [0] * (limit + 1)
        seen = {parts}
        queue = [parts]
        for word in queue:
            n = sum(word)
            by_weight[n] += (-1) ** len(word)
            moves = [
                word[:j] + (word[j] + word[j + 1],) + word[j + 2 :]
                for j in range(len(word) - 1)
            ]
            if n + 2 <= limit:
                moves.extend(word[:j] + (2,) + word[j:] for j in range(len(word) + 1))
            for target in moves:
                if target not in seen:
                    seen.add(target)
                    queue.append(target)
        states, transitions = automaton(parts)
        self.assertEqual(coefficients(parts, states, transitions, limit), by_weight)


if __name__ == "__main__":
    unittest.main()
