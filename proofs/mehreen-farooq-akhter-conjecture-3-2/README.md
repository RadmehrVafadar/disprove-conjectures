# A three-part resolving partition of F₄[1]

Naila Mehreen, Rashid Farooq and Shehnaz Akhter conjectured that the graph F₄[n] in their Figure 4 has partition dimension four for every positive integer n.
At n = 1, the following partition has 24 distinct distance triples, so the partition dimension is at most three. [Conjecture 3.2, p. 351](https://www.aimspress.com/aimspress-data/math/2018/3/PDF/Math-03-03-343.pdf#page=9)

## Graph and partition

Use the paper's labels a₁,…,a₈, the x and b rows of five vertices each and the y and z rows of three vertices each.
Each of the four rows is a path in index order.
Join xᵢ to bᵢ for i = 1,3,5, and add x₂y₁, x₄y₃, b₂z₁, b₄z₃ and y₂z₂.
At the left end add a₁x₁, a₁b₁, a₁a₂, the triangle a₂a₃a₄, and the edges a₃y₁ and a₄z₁.
At the right end add a₅x₅, a₅b₅, a₅a₆, the triangle a₆a₇a₈, and the edges a₇y₃ and a₈z₃.
This is Figure 4 specialized at the admissible value n = 1.
It has 24 vertices and 36 edges, and its cubic plane embedding has four triangular and ten hexagonal faces. [Figure 4, p. 349](https://www.aimspress.com/aimspress-data/math/2018/3/PDF/Math-03-03-343.pdf#page=7)

Take the following three nonempty parts.

- P₁ = {a₅, a₆, a₇, a₈, b₅, z₃}.
- P₂ = {a₁, a₂, a₃, a₄}.
- P₃ contains all remaining vertices.

## Proof

For a vertex v and a part P let d(v,P) be the length of a shortest path from v to a vertex of P.
A partition resolves a graph when the ordered vectors of these distances distinguish every vertex.
Each three-digit entry gives the distances to P₁, P₂ and P₃ in that order.

| Vertex row | Distance triples in index order |
| --- | --- |
| a | `501 402 401 301 061 052 041 042` |
| b | `410 320 230 140 051` |
| x | `510 420 330 240 150` |
| y | `310 220 130` |
| z | `210 120 031` |

Each distance column vanishes exactly on its listed part, changes by at most one across an edge, and has a neighbor with value one smaller at every positive vertex.
The edge condition gives a lower bound on the length of any path to the part, and a chain of decreasing values attains it.
Thus these are the exact distances.
All 24 triples differ, which proves pd(F₄[1]) ≤ 3 < 4.
The lower bound of three in Lemma 3.2 of the source gives equality.

## Replay

From the repository root, use Python 3.10 or later.
The [Lean proof](Proof.lean) checks the Figure 4 edge rules and certifies each distance using walks in the graph. [Paper](paper.pdf) · [LaTeX source](paper.tex)

```sh
python proofs/mehreen-farooq-akhter-conjecture-3-2/check.py
python -m unittest discover -s proofs/mehreen-farooq-akhter-conjecture-3-2
```

The checker reconstructs Figure 4 and computes each column by breadth-first search.
The tests separately verify the local conditions for every stored distance and check the authors' four-part partition on the same graph.
A complete graph on four vertices provides an exact dimension-four control in the ambient class of cubic plane graphs. [Witness and distance table](witness.json) · [Prior-work search](PRIOR_WORK.md)
