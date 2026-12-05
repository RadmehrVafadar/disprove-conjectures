# Four-edge arms refute two asymptotic formulas for regular palms

A regular palm $S_n(k)$ is a star with each of its $n$ edges replaced by a path of length $k$.
For fixed $k$, Yusuf Hafidh and Edy Tri Baskoro conjectured the leading term $\frac{k-1}{2}(4n)^{1/k}$ for the locating chromatic number when $k\ge4$ and for the partition dimension when $k\ge2$.
At $k=4$, the proposed coefficient of $n^{1/4}$ is $3\sqrt{2}/2$ in each case. [Locating chromatic number, Conjecture 5.1](https://arxiv.org/html/1912.05775v2#S5) · [Partition dimension, Conjecture 1, p. 271](https://ejgta.org/index.php/ejgta/article/download/1785/pdf_305#page=7)

A partition resolves a graph if the vector of shortest distances from a vertex to its parts distinguishes every vertex.
The least number of parts is the partition dimension $\operatorname{pd}$.
A locating coloring is a resolving partition in which every part is an independent set, so its minimum size $\chi_L$ satisfies $\operatorname{pd}\le\chi_L$.

## A family with fewer colors

For every integer $p\ge2$, choose disjoint palettes $A,B$, each of size $p$, and a separate color for the central vertex.
Use one four-edge arm for each quadruple $(a,b,c,d)$ with $a,b\in A$, $c,d\in B$, $a\ne b$ and $c\ne d$.
Color its vertices in that order starting from the center's neighbor.
This gives exactly $n_p=[p(p-1)]^2$ arms in a finite simple connected tree, and all its edges join different colors.

The distance to the singleton center color recovers the depth $t$ of a vertex.
For a noncentral vertex, the four rows below give the distances to the colors on its arm.
The final two columns give lower bounds for reaching each palette on another arm, since that path visits the center.

| Depth $t$ | $a$ | $b$ | $c$ | $d$ | Other-arm $A$ | Other-arm $B$ |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 0 | 1 | 2 | 3 | 2 | 4 |
| 2 | 1 | 0 | 1 | 2 | 3 | 5 |
| 3 | 2 | 1 | 0 | 1 | 4 | 6 |
| 4 | 3 | 2 | 1 | 0 | 5 | 7 |

At each depth, the distances for $a,b$ differ and are both strictly below the other-arm bound for $A$.
The two corresponding coordinates therefore recover $a$ and $b$ in order.
The same argument recovers $c$ and $d$ from the $B$ coordinates.
The distance vector determines the arm and the depth, including the center at depth zero.
The coloring is locating, giving $\operatorname{pd}(S_{n_p}(4))\le\chi_L(S_{n_p}(4))\le2p+1$.

Since $n_p\to\infty$ and $n_p^{1/4}=\sqrt{p(p-1)}$, the upper bound divided by $n_p^{1/4}$ tends to $2$.
Both conjectures require this ratio for their respective invariants to tend to $3\sqrt{2}/2>2$ along every subsequence.
Equivalently, the fourth power of the limiting upper coefficient is $16$, strictly smaller than the conjectured $81/4$.

## Replay

From the repository root, run the following commands with Python 3.10 or newer.

```sh
python proofs/hafidh-baskoro-regular-palms/check.py proofs/hafidh-baskoro-regular-palms/witness.json
python -m unittest discover -s proofs/hafidh-baskoro-regular-palms -v
```

The checker builds the $p=4$ member, computes shortest distances from all nine color classes by breadth-first search, and verifies 577 distinct vectors on 144 arms.
It also checks the depth inequalities used for every $p$ and compares the leading coefficients with exact rational arithmetic.
The unit tests independently compute distances along tree paths, check a two-edge family realizing the known limiting coefficient, and reject unequal arm lengths. [Family parameters](witness.json) · [Prior-work search](PRIOR_WORK.md)
