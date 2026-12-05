"""Certify a monomial-over-polynomial formula for Shapiro's signed enumerator."""

import argparse
import json
from functools import cache
from itertools import accumulate
from pathlib import Path


def automaton(parts):
    cumulative = list(accumulate(parts, initial=0))
    weight = cumulative[-1]
    states = [frozenset({0})]
    indices = {states[0]: 0}
    transitions = []
    for state in states:
        row = [None]
        for letter in range(1, weight + 2):
            target = frozenset(
                end
                for start in state
                for end in range(start, len(cumulative))
                if (gap := letter - (cumulative[end] - cumulative[start])) >= 0
                and gap % 2 == 0
            )
            if target and target not in indices:
                indices[target] = len(states)
                states.append(target)
            row.append(indices.get(target))
        transitions.append(row)
    return states, transitions


def coefficients(parts, states, transitions, limit):
    weight = sum(parts)
    signed = [[0] * len(states) for _ in range(limit + 1)]
    signed[0][0] = 1
    for total, counts in enumerate(signed):
        for letter in range(1, limit - total + 1):
            representative = (
                letter if letter < weight else weight + (letter - weight) % 2
            )
            for i, count in enumerate(counts):
                target = transitions[i][representative]
                if target is not None:
                    signed[total + letter][target] -= count
    accepting = [i for i, state in enumerate(states) if len(parts) in state]
    return [sum(counts[i] for i in accepting) for counts in signed]


@cache
def geometric_factors(poly):
    if poly == (1,):
        return ()
    for length in range(2, len(poly) + 1):
        remainder = list(poly)
        quotient = [0] * (len(poly) - length + 1)
        for i in reversed(range(len(quotient))):
            quotient[i] = remainder[i + length - 1]
            for j in range(length):
                remainder[i + j] -= quotient[i]
        if not any(remainder):
            factors = geometric_factors(tuple(quotient))
            if factors is not None:
                return (length,) + factors
    return None


def verify(data):
    parts = data["composition"]
    if not isinstance(parts, list) or not parts:
        raise ValueError("a composition is a nonempty list of positive integers")
    if any(type(v) is not int or v < 1 for v in parts):
        raise ValueError("all parts must be positive integers")
    if len(parts) > 1 and (parts[0] % 2 == 0 or parts[-1] % 2 == 0):
        return {"anchored": False}

    degree = data["numerator_degree_in_t"]
    leading = data["numerator_coefficient"]
    denominator = data["denominator_coefficients_in_t_squared"]
    if type(degree) is not int or degree < 0 or type(leading) is not int or not leading:
        raise ValueError("expected a nonzero integer monomial")
    if (
        not isinstance(denominator, list)
        or not denominator
        or any(type(a) is not int for a in denominator)
        or denominator[0] != 1
        or denominator[-1] == 0
    ):
        raise ValueError("the denominator needs integer coefficients and constant one")

    states, transitions = automaton(parts)
    max_entry_degree = max(2, sum(parts) + 1)
    limit = len(states) * max_entry_degree + max(degree, 2 * (len(denominator) - 1))
    series = coefficients(parts, states, transitions, limit)
    for n in range(limit + 1):
        value = sum(
            a * series[n - 2 * j] for j, a in enumerate(denominator) if 2 * j <= n
        )
        if value != (leading if n == degree else 0):
            raise ValueError(f"rational function fails in degree {n}")
    # The denominator's constant coefficient is one, so it is coprime to the monomial.
    factors = geometric_factors(tuple(denominator))
    return {
        "anchored": True,
        "reachable_nonempty_states": len(states),
        "verified_coefficients": limit + 1,
        "geometric_factor_lengths": factors,
        "counterexample": factors is None,
    }


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "witness",
        nargs="?",
        type=Path,
        default=Path(__file__).with_name("witness.json"),
    )
    args = parser.parse_args()
    print(json.dumps(verify(json.loads(args.witness.read_text(encoding="utf-8")))))
