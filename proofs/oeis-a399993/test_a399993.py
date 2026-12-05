import unittest

from verify import check


class CounterexampleTests(unittest.TestCase):
    def test_counterexample(self):
        middle, prediction = check(365, (240240, 583440, 789360), 50160)
        self.assertEqual((middle, prediction), (340402233600, 425208326400))
        self.assertLess(middle, prediction)

    def test_conjecture_holds_for_first_term(self):
        self.assertEqual(check(1, (7, 13, 17), 1), (169, 169))

    def test_outside_hypotheses(self):
        for n, roots in [(0, (7, 13, 17)), (1, (1, 2, 3)), (1, (1, 5, 7))]:
            with self.subTest(n=n, roots=roots), self.assertRaises(ValueError):
                check(n, roots, 1)
