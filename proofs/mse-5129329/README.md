# A strict local minimum for total Euclidean distance on the square lattice

The twelve points of a $4\times3$ rectangle give a counterexample to NPC-NOOB's conjecture that moving one point can improve any nonoptimal lattice configuration.
Every single-point move increases total distance by at least $206/1000$, yet a second twelve-point set saves more than $19/10$.

## Source and statement

For a finite set $S\subset\mathbb Z^2$ of $k$ distinct points, let $F(S)=\sum_{\{u,v\}\subset S}\|u-v\|_2$, summing over unordered pairs of distinct points.
The conjecture states that whenever a $k$-point set has smaller total distance than $S$, there are $p\in S$ and $q\in\mathbb Z^2\setminus S$ such that $F((S\setminus\{p\})\cup\{q\})<F(S)$.
NPC-NOOB posted this assertion as item 2 on March 19, 2026.
It became item 1 on October 31 when the author removed two different assertions about extending optimal sets. [Original question](https://math.stackexchange.com/q/5129329) · [Revision history](https://math.stackexchange.com/posts/5129329/revisions)

## Proof

Take $R=\{0,1,2,3\}\times\{0,1,2\}$ and let $Q$ consist of the points of $\{0,1,2,3\}^2$ except its four corners.
Each is a set of twelve distinct integer points.
The table counts all $\binom{12}{2}=66$ pairs by squared distance.

| Squared distance | 1 | 2 | 4 | 5 | 8 | 9 | 10 | 13 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| $R$ | 17 | 12 | 10 | 14 | 4 | 3 | 4 | 2 |
| $Q$ | 16 | 14 | 8 | 16 | 4 | 4 | 4 | 0 |

Thus $F(R)-F(Q)=2(1-\sqrt2-\sqrt5+\sqrt{13})>19/10$.
For instance, $\sqrt2<1.415$, $\sqrt5<2.237$, and $\sqrt{13}>3.605$ follow by squaring integers.

For a move from $p$ to $q$, the change is

$$
\Delta(p,q)=\sum_{v\in R\setminus\{p\}}\bigl(\|q-v\|_2-\|p-v\|_2\bigr).
$$

It suffices to check $q$ in $B=(\{-1,\ldots,4\}\times\{-1,\ldots,3\})\setminus R$.
For any more distant lattice point, clamping its two coordinates to these intervals gives a point of $B$ and can only decrease each distance to $R$.
The projected point stays outside $R$ because at least one clamped coordinate is an exterior endpoint.
The set $B$ contains $30-12=18$ possible destinations.

Reflections in the rectangle's two central axes reduce $p$ to one of the four rows below.
Each entry is a lower bound on $1000\Delta(p,q)$ for all eighteen $q\in B$.

| Removed point $p$ | Minimum of the integer lower bounds |
|---|---:|
| $(0,0)$ | 206 |
| $(0,1)$ | 3841 |
| $(1,0)$ | 5767 |
| $(1,1)$ | 9927 |

To reproduce a row, group the positive and negative terms of $\Delta$ by squared distance $s$ and let $m_s$ be their signed multiplicities.
Write $l_s=\lfloor\sqrt{10^6s}\rfloor$ and $h_s=l_s+\mathbf 1_{l_s^2<10^6s}$.
For each candidate destination the integer $\sum_s\min(m_sl_s,m_sh_s)$ bounds $1000\Delta$ from below.
The least of these eighteen integers gives the table entry.
All four entries are positive, so no replacement improves $R$ although $Q$ is strictly better.

## Replay

Run from the repository root with Python 3.

~~~sh
python -B proofs/mse-5129329/verify.py
python -B -m unittest discover -s proofs/mse-5129329 -v
~~~

The [Lean proof](Proof.lean) verifies the Euclidean distance bounds and reduces every exterior lattice replacement to a point on the border tested below.
The checker enumerates all 216 moves from the full rectangle and certifies a lower bound of $1906/1000$ for the competing total-distance gap.
The tests include a set with a genuinely improving move, a globally optimal pair, unequal cardinalities, repeated points, nonintegral coordinates and signed root bounds.
An independent calculation bounded each distance separately by bisection with denominator $10^8$ before adding all 66 pair distances for each replacement.
It gave lower bounds $95526941/50000000$ on the competing total gap and $10350363/50000000$ on every one-point increase. [Paper](paper.pdf) · [LaTeX source](paper.tex)

## Prior-work search

**No prior public disproof found as of December 5, 2026.**
The question had no posted answers on that date.
Its three public comments addressed the metric, minimization and pair counting.
The author's withdrawal on October 31 concerned smaller optimal subsets and insertion nearest the centroid. [Question and comments](https://math.stackexchange.com/q/5129329) · [Revisions](https://math.stackexchange.com/posts/5129329/revisions)

Demaine and coauthors studied the analogous lattice optimization with Manhattan distance.
Their 2011 paper gives a table of Manhattan-optimal towns and discusses the Euclidean version as a separate problem in Section 6. [Authors' paper](https://erikdemaine.org/papers/MinAvgDistance_CGTA/paper.pdf#page=21)

The searches used the author, title, question number, local improvement by point replacement, Euclidean $n$-towns, the $3\times4$ rectangle, the corner-deleted square and the numerical totals.
They covered MathOverflow, mathematical literature, MathDB, Valency, public GitHub repositories, commits and issues, and the local index of public conjecture archives.
The exact title returned no results in the three GitHub searches. [Repositories](https://github.com/search?q=%22Optimization+of+total+distance+between+k+points%22+in%3Areadme&type=repositories) · [Commits](https://github.com/search?q=%22Optimization+of+total+distance+between+k+points%22&type=commits) · [Issues and pull requests](https://github.com/search?q=%22Optimization+of+total+distance+between+k+points%22&type=issues)
