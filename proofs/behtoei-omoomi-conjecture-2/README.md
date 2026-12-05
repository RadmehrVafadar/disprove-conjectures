# Seven colors locate the 5 by 5 rook graph

Ali Behtoei and Behnaz Omoomi conjectured that $\chi_L(K_m\mathbin{\square}K_n)=n+3$ whenever $\lceil(n+3)/2\rceil<m\le n$.
This is Conjecture 2 on page 234 of *Ars Combinatoria* 126 (2016), 221–235. [Published statement](https://combinatorialpress.com/article/ars/Volume%20126/volume-126-paper-19.pdf#page=14) · [Authors' preprint, section 4](https://arxiv.org/pdf/1106.3453#page=11)

For a proper coloring onto $q$ colors, let $C_a$ be the nonempty class of color $a$.
The code of a vertex $v$ is the vector of shortest distances $d(v,C_a)=\min_{w\in C_a}d(v,w)$, in the same color order for every vertex.
A locating coloring gives distinct codes to all vertices, and $\chi_L$ is the minimum number of colors in such a coloring.

## Counterexample

Take $m=n=5$, which satisfies $\lceil(5+3)/2\rceil=4<5\le5$.
In the Cartesian product, distinct cells are adjacent precisely when they share a row or column.
This is a connected simple graph on 25 vertices, since two cells with different rows and columns are joined by a path through either cross-corner.
Color the cells with the following matrix. [Machine-readable witness](witness.json)

```text
0 1 2 3 4
1 3 4 0 6
2 0 1 6 5
3 6 0 5 1
5 2 6 4 0
```

All seven colors appear, and each row and column has five distinct entries, so the coloring is proper.
For a cell of color $a$, the code has zero at $a$, distance two at each color missing from both its row and its column, and distance one everywhere else.
The table lists the sets of colors at distance two for all cells of each color, scanning the matrix row by row.

| Cell color | Sets of colors at distance two |
| --- | --- |
| 0 | {6}, {2}, {4}, ∅, {3} |
| 1 | {5}, ∅, {3}, {2} |
| 2 | {5}, {4}, ∅ |
| 3 | ∅, {5}, {4} |
| 4 | ∅, {5}, {1} |
| 5 | {3}, {2}, ∅ |
| 6 | {2}, ∅, {4}, {3} |

The zero coordinate separates cells of different colors, and no set repeats within any table row.
All 25 codes are distinct, so $\chi_L(K_5\mathbin{\square}K_5)\le7<8$.

## Replay

Run these commands from this directory with Python 3.10 or newer and its standard library.

```shell
python check.py witness.json
python -m unittest -v
```

The tests independently compute distances by breadth-first search and check all 100 graph edges for propriety.
They also reject a matrix outside the hypothesis, an improper coloring, and a proper coloring with repeated codes.

## A case satisfying the conjecture

For $m=n=6$, the tests verify a locating 9-color matrix and exhaustively exclude eight colors.
Every locating coloring with fewer than eight colors would refine to one with eight by repeatedly splitting a nonsingleton color class.
The old distance to that class is the minimum of the distances to its two new classes.
Thus the original code can be recovered from the refined code, and propriety is preserved.

In an onto 8-coloring, every 6-cell line omits two colors.
Let $d_a$ count rows omitting color $a$.
It also counts columns omitting $a$, since the occurrences of $a$ lie in distinct rows and distinct columns.
Consequently $0\le d_a\le5$ and $\sum_a d_a=12$.
At most eight cells can have an empty set of colors at distance two, one for each cell color, so $\sum_a d_a^2\ge36-8$ by counting color omissions from both lines through a cell.

The test enumerates all sorted multiplicities satisfying these conditions, then all multisets of omitted pairs for rows and columns with those multiplicities.
Row and column permutations preserve existence, as does transposition.
At most $8-|S|$ cells can have exactly $S$ as their set of colors at distance two, since their own colors must be distinct and outside $S$.
After this filter, 61 patterns remain.
For every pattern, the test tries each available color at a cell, requiring different colors in each row, each column, and each group with the same missing set.
All 61 patterns fail, while the identical procedure finds a 7-color assignment for the 5 by 5 graph.

The dated literature and public archive checks are recorded in [the prior-work log](PRIOR_WORK.md).

The [Lean proof](Proof.lean) verifies the board using shortest-path distances.
The [paper](paper.pdf) includes every color signature. [LaTeX source](paper.tex)
