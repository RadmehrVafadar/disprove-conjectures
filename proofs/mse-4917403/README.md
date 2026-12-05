# A decimal recurrence with alternating ratios 25 and 4

Bryle Morga proposed a classification of the possible ratios in a decimal recurrence on May 16, 2024.
The positive starting values `(1, 25)` give ratios `25, 4, 25, 4, ...` and disprove that classification.
The author's separate question about the starting values `(1, 3)` remains open in the sources checked here. [Original question](https://math.stackexchange.com/q/4917403)

## Statement

For positive integers $a,b$, let $F(a,b)$ be the least multiple $qb$, with integer $q\ge 2$, whose decimal representation contains the decimal digits of $a$ as a subsequence.
The selected positions must increase, and the selected digits may have gaps between them.
Starting from $a_1,a_2$, define $a_{n+2}=F(a_n,a_{n+1})$.
Morga's second conjecture says that for every valid starting pair the ratios $a_{n+1}/a_n$ eventually equal 10, alternate between 2 and 5, or tend to infinity. [Question and revisions](https://math.stackexchange.com/posts/4917403/revisions)

## Proof

Take $a_1=1$ and $a_2=25$.
The first three proper multiples of 25 are 50, 75 and 100.
The first occurrence of the digit 1 is in 100, so $F(1,25)=100$.

The decimal representation of $100q$ is that of $q$ followed by two zeroes.
Both digits of 25 must therefore be selected from $q$.
No integer $2\le q<25$ contains 25 as a subsequence, while $q=25$ does.
It follows that $F(25,100)=2500$.

For any decimal strings $u,v$, appending the same number $d$ of zeroes to both preserves and reflects subsequence containment.
In the forward direction, append the final $d$ positions to the original match.
In the reverse direction, a match of the augmented strings must leave at least $d$ positions after the matched copy of $u$.
That copy is therefore entirely within the first $|v|$ positions.
In particular, the eligible multipliers $q$ for $(100a,100b)$ are precisely those for $(a,b)$.

The pair $(a_3,a_4)=(100,2500)$ equals $100(a_1,a_2)$.
Applying the same two recurrence steps at each scale gives

$$
a_{2m+1}=100^m,\qquad a_{2m+2}=25\cdot100^m\quad(m\ge0).
$$

All terms are positive integers and every recurrence step has the least required proper multiple.
The successive ratios are 25 at odd indices and 4 at even indices.
This bounded sequence violates all three proposed alternatives.

## Exact replay

From the repository root, run the following commands with Python and Ruff.

```text
python proofs/mse-4917403/verify.py proofs/mse-4917403/witness.json
python -m unittest discover -s proofs/mse-4917403 -v
ruff check proofs/mse-4917403
ruff format --check proofs/mse-4917403
```

The checker enumerates every smaller multiplier, matching decimal digits from right to left with integer division and remainder.
It verifies both minimal values and the common power-of-ten scale before reporting periodic ratios.
The tests cover the witness, both bounded behaviors listed by Morga, invalid starting values, and invalid scaling certificates.
An independent test enumerates every choice of digit positions for a collection of inputs.
The Lean theorem proves the least-multiplier recurrence at every index and rules out each proposed ratio behavior. [Formal proof](Proof.lean) · [Paper](paper.pdf) · [LaTeX source](paper.tex)

## Prior work

No prior public disproof found as of 2026-12-05.

- All five revisions of Morga's question state the three alternatives.
  There were zero answers, three comments and zero linked questions at the time of checking.
  Two comments discuss terminology and one discusses the starting pair $(1,3)$. [Revisions](https://math.stackexchange.com/posts/4917403/revisions) · [Comments](https://api.stackexchange.com/2.3/questions/4917403/comments?site=math&filter=withbody) · [Answers](https://api.stackexchange.com/2.3/questions/4917403/answers?site=math) · [Linked questions](https://api.stackexchange.com/2.3/questions/4917403/linked?site=math)
- Morga's OEIS entry concerns $(1,3)$ and records the alternating 2 and 5 behavior for $(1,2)$.
  The public entry, its available archived versions and Kevin Ryde's program were checked.
  The cross-reference A004643 records the terms from $(1,2)$. [A372880](https://oeis.org/A372880) · [Sequence history](https://github.com/oeis/oeisdata/commits/main/seq/A372/A372880.seq) · [Ryde's code](https://oeis.org/A372880/a372880.c.txt) · [A004643](https://oeis.org/A004643)
- The full OEIS names and terms snapshots included 402,960 named sequences.
  Searches for five-term prefixes from $(1,25)$, $(1,125)$ and $(99,396)$ found no match.
  Entry names describing the second-order digit-subsequence multiple recurrence yielded A372880. [Names](https://oeis.org/names.gz) · [Terms](https://oeis.org/stripped.gz)
- Searches used the question and sequence identifiers, Morga's name, the phrases “smallest proper multiple” and “subsequence of its digits”, the successive terms $1,25,100,2500$, alternating factors 4 and 25, and alternative starting pairs.
  They covered the Stack Exchange sites, GitHub commits, issues and repository READMEs, a local full-text and path index of 34 public mathematics archives, Hexagon, Palomar, Valency, and web-indexed MathDB records. [GitHub commit search](https://github.com/search?q=A372880&type=commits) · [Hexagon](https://hexagonmath.org/api/v1/works?q=A372880) · [Palomar](https://data.palomar-registry.org/api/v1/results?q=A372880) · [Valency via DataCite](https://api.datacite.org/dois?prefix=10.83295&query=4917403)
