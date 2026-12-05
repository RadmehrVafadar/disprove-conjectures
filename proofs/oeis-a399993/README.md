# A counterexample to the proposed formula for OEIS A399993

At $n=365$, the conjectured value is $425{,}208{,}326{,}400$, but an admissible arithmetic progression has middle term $340{,}402{,}233{,}600$.

## Statement

Write $\tau(t)$ for the number of positive divisors of $t$.
Sajid Hussain defines $a(n)$ as the least middle term of a strictly increasing arithmetic progression of three positive squares, each with exactly $6n-3$ divisors.
He conjectures that $a(n)=(13m)^2$, where $m$ is the least positive integer coprime to $7\cdot13\cdot17$ with $\tau(m^2)=2n-1$. [OEIS A399993](https://oeis.org/A399993) · [Dated source](https://github.com/oeis/oeisdata/blob/69300b2bf22e51f574b763b527edd1b8f7a8fde7/seq/A399/A399993.seq)

## Counterexample

The identity $7^2+23^2=2\cdot17^2$ supplies a second progression of prime squares.
Multiply all three by $34{,}320^2$, where $34{,}320=2^4\cdot3\cdot5\cdot11\cdot13$ is coprime to $7\cdot17\cdot23$.
The result is

$$
240{,}240^2,\quad 583{,}440^2,\quad 789{,}360^2.
$$

Each square has one prime of exponent eight and five distinct primes of exponent two, giving $9\cdot3^5=2{,}187=6\cdot365-3$ divisors.
Hence $a(365)\le 583{,}440^2$.

To find the conjectured value, write $m=\prod_i p_i^{e_i}$.
Since $\prod_i(2e_i+1)=2\cdot365-1=729=3^6$, every exponent has the form $e_i=(3^{r_i}-1)/2$ with $r_i\ge1$ and $\sum_i r_i=6$.
For any fixed exponent list the minimum puts the largest exponents on the smallest allowed primes, which begin $2,3,5,11,19,23$.

If some $r_i\ge 4$, this minimum is at least $2^{40}$.
If the largest $r_i$ is three, the power of two is $2^{13}$ and the square of the odd part must have 27 divisors.
The odd numbers below seven are $1,3,5$, whose squares have at most three divisors, so $m\ge 2^{13}\cdot7>50{,}160$.
For the remaining partitions of six the exponents are all one or four.

| Number of exponents equal to four | Least possible $m$ |
| ---: | ---: |
| 0 | $2\cdot3\cdot5\cdot11\cdot19\cdot23=144{,}210$ |
| 1 | $2^4\cdot3\cdot5\cdot11\cdot19=50{,}160$ |
| 2 | $2^4\cdot3^4\cdot5\cdot11=71{,}280$ |
| 3 | $2^4\cdot3^4\cdot5^4=810{,}000$ |

Thus the conjecture gives $(13\cdot50{,}160)^2=652{,}080^2>583{,}440^2$, contradicting the upper bound from the displayed progression.

## Verification

Run these commands from the repository root with Python 3.
The checker factors the three roots, checks the progression, and scans every positive scale through 50,160 to establish the conjectured minimum independently of the exponent argument.

```sh
python proofs/oeis-a399993/verify.py
python -m unittest discover -s proofs/oeis-a399993
```

## Prior work

No prior public disproof of the formula was found as of December 4, 2026.
The entry's revision of December 1 states the conjecture and reports exhaustive verification for $n\le50$.
Its table ends at 50 and its linked program describes how to compute individual terms. [OEIS revision](https://github.com/oeis/oeisdata/blob/69300b2bf22e51f574b763b527edd1b8f7a8fde7/seq/A399/A399993.seq) · [Author's table](https://oeis.org/A399993/b399993.txt) · [Author's program](https://oeis.org/A399993/a399993_2.txt)

Searches covered the sequence identifier, author, equal-divisor condition, proposed formula, prime triple, scaling factors, and numerical witness.
The primitive triple $(7,17,23)$ was already recorded in 2017 in a discussion of square progressions. [Earlier construction](https://math.stackexchange.com/questions/2382382/perfect-squares-relatively-prime-and-increasing-arithmetic-progression/2382521)
