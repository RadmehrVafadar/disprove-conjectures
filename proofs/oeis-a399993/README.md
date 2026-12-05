# A counterexample to the proposed formula for OEIS A399993

**Withdrawn from the hunt's count of new disproofs.**
Two public disproofs appeared on December 2, 2026, before this repository's submission.
The proof and checker below document an independently obtained witness at $n=365$. [Earlier disproof at $n=1201$](https://github.com/dumbjack/oeis-a399993-disproof/blob/7609eb4d3550fb8149704f2a62905923e0cc17a9/README.md) · [Earlier disproof at $n=284$](https://github.com/zhanfan-818/a399993-disproof/blob/5f5e84e510deaeffb7e7da772cc8d5b204e29c34/README.md)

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

## Earlier public disproofs

On December 2, 2026, `dumbjack` published an infinite family whose $n=1201$ instance uses the roots $210^3(23,37,47)$.
All three squares have 7,203 divisors and their middle root is $342{,}657{,}000$, below the predicted $13\cdot330^3=467{,}181{,}000$. [Dated proof and Lean source](https://github.com/dumbjack/oeis-a399993-disproof/commit/7609eb4d3550fb8149704f2a62905923e0cc17a9)

Later that day, Shi Hanghang published the roots $17{,}160(7,17,23)$ at $n=284$.
All three squares have 1,701 divisors and the middle root is $291{,}720$, below the predicted $308{,}880$.
The same primitive triple appears in the $n=365$ witness above. [Dated manuscript and verification code](https://github.com/zhanfan-818/a399993-disproof/commit/5f5e84e510deaeffb7e7da772cc8d5b204e29c34)

Joe Bos recorded the $n=284$ counterexample in OEIS revision 17 on December 2, 2026.
Shi Hanghang added the infinite family and its preprint to the public revision history on December 3.
The repeat search found these entries in the OEIS edit history and found both repositories through GitHub's public indexes. [Joe Bos's revision](https://oeis.org/history/view?seq=A399993&v=17) · [Shi Hanghang's revision](https://oeis.org/history/view?seq=A399993&v=21) · [Zenodo preprint](https://doi.org/10.5281/zenodo.24751971)
