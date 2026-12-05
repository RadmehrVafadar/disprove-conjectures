import itertools
import json
import unittest
from pathlib import Path

from verify import contains_digits, verify


class RecurrenceTests(unittest.TestCase):
    def test_witness(self):
        data = json.loads(Path(__file__).with_name("witness.json").read_text())
        self.assertEqual(
            verify(data),
            {
                "cycle_terms": [1, 25, 100, 2500],
                "repeating_ratios": [25, 4],
                "counterexample": True,
            },
        )

    def test_published_alternating_example(self):
        result = verify({"starting_values": [1, 2], "scale": 10})
        self.assertEqual(result["repeating_ratios"], [2, 5])
        self.assertFalse(result["counterexample"])

    def test_constant_ten(self):
        result = verify({"starting_values": [1, 10], "scale": 100})
        self.assertEqual(result["repeating_ratios"], [10, 10])
        self.assertFalse(result["counterexample"])

    def test_outside_hypotheses(self):
        for invalid in [0, -1, True, 2.5]:
            with self.subTest(invalid=invalid), self.assertRaises(ValueError):
                verify({"starting_values": [invalid, 25], "scale": 100})

    def test_invalid_cycle_certificate(self):
        for scale in [10, 20, 100]:
            with self.subTest(scale=scale), self.assertRaises(ValueError):
                verify({"starting_values": [1, 3], "scale": scale})

    def test_subsequences_against_all_index_selections(self):
        for target in [10, 25, 50, 75, 100, 150, 225, 2050, 2500, 10001]:
            digits = str(target)
            eligible = {
                "".join(choice)
                for k in range(1, len(digits) + 1)
                for choice in itertools.combinations(digits, k)
            }
            for wanted in [1, 5, 10, 11, 20, 25, 50, 100, 101, 205, 2500]:
                self.assertEqual(
                    contains_digits(target, wanted), str(wanted) in eligible
                )


if __name__ == "__main__":
    unittest.main()
