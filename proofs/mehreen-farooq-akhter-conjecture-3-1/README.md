# A three-part resolving partition of F₃[5]

Naila Mehreen, Rashid Farooq and Shehnaz Akhter conjectured that the graph F₃[n] in their Figure 3 has partition dimension four for every integer n ≥ 5.
At n = 5, the following partition has 48 distinct distance triples, so the partition dimension is at most three. [Conjecture 3.1, p. 349](https://www.aimspress.com/aimspress-data/math/2018/3/PDF/Math-03-03-343.pdf#page=7)

## Graph and partition

Use the paper's labels a₁,…,a₆, z₁,…,z₆ and xᵢ, yᵢ, bᵢ, cᵢ for 1 ≤ i ≤ 9.
Each of the x, y, b and c rows is a path in index order.
At odd i join xᵢ to bᵢ and yᵢ to cᵢ, and at even i join bᵢ to cᵢ.
In each of the x and y rows add the edges with index pairs (2,8) and (4,6).
The a vertices form a 6-cycle in order, and their respective extra neighbors are x₁, x₉, z₄, y₉, y₁ and z₁.
The z vertices form triangles 123 and 456, with edges z₂b₁, z₃c₁, z₅b₉ and z₆c₉.
This is Figure 3 specialized at the admissible value n = 5.
It has 48 vertices and 72 edges, and its cubic plane embedding has four triangular and 22 hexagonal faces. [Figure 3, p. 346](https://www.aimspress.com/aimspress-data/math/2018/3/PDF/Math-03-03-343.pdf#page=4)

The entries in each row give the part of each consecutively indexed vertex, starting at one.

| Vertex row | Part numbers |
| --- | --- |
| a | `211122` |
| b | `222333111` |
| c | `223333311` |
| x | `222231111` |
| y | `233333331` |
| z | `222111` |

## Proof

For a vertex v and a part P let d(v,P) be the length of a shortest path from v to a vertex of P.
A partition resolves a graph when the ordered vectors of these distances distinguish every vertex.
In the table below, each three-digit entry gives the distances to parts 1, 2 and 3, in that order.

| Vertex row | Distance triples in index order |
| --- | --- |
| a | `104 014 023 012 102 203` |
| b | `303 402 301 310 220 130 031 042 033` |
| c | `302 401 410 420 330 240 140 041 032` |
| x | `204 103 202 101 110 011 022 013 024` |
| y | `201 210 320 430 440 340 230 120 021` |
| z | `304 404 403 034 044 043` |

Each distance column vanishes exactly on its listed part, changes by at most one across an edge, and has a neighbor with value one smaller at every positive vertex.
The edge condition gives a lower bound on the length of any path to the part, and a chain of decreasing values attains it.
Thus these are the exact distances.
All 48 triples differ, which proves pd(F₃[5]) ≤ 3 < 4.
The lower bound of three in Lemma 3.1 of the source gives equality.

## Replay

From the repository root, use Python 3.10 or later.
The [Lean proof](Proof.lean) checks the Figure 3 edge rules and certifies each distance using walks in the graph. [Paper](paper.pdf) · [LaTeX source](paper.tex)

```sh
python proofs/mehreen-farooq-akhter-conjecture-3-1/check.py
python -m unittest discover -s proofs/mehreen-farooq-akhter-conjecture-3-1
```

The checker reconstructs Figure 3 and computes each column by breadth-first search.
The tests separately verify the local conditions for every stored distance and check the authors' four-part partition on the same graph.
A complete graph on four vertices provides an exact dimension-four control in the ambient class of cubic plane graphs. [Witness and distance table](witness.json) · [Prior-work search](PRIOR_WORK.md)
