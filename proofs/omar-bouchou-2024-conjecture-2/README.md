# A connected counterexample to Omar and Bouchou's Conjecture 2

Abdelhak Omar and Ahmed Bouchou conjectured that the outer-independent double Roman domination number of a connected graph of order $n$ and minimum degree at least three is at most $n+1$.
Their Conjecture 2 on page 2 states the inequality for graphs generally, and their conclusion on page 5 explicitly includes connectedness.
The connected graph below has order 12, minimum degree three and outer-independent double Roman domination number 14. [MOAD 2024 paper](https://moad2024.sciencesconf.org/572492/document)

## Definition

An outer-independent double Roman dominating function assigns each vertex a label in $\{0,1,2,3\}$.
Vertices labeled zero form an independent set.
Each zero must have a neighbor labeled three or two distinct neighbors labeled two.
Each vertex labeled one must have a neighbor labeled at least two.
The minimum possible sum of the labels is $\gamma_{\mathrm{oidR}}(G)$.

## Witness

Take three vertex-disjoint copies of $K_4$ on vertices $\{0,1,2,3\}$, $\{4,5,6,7\}$ and $\{8,9,10,11\}$.
Add the three edges of a triangle on vertices $0,4,8$, the attachment vertices.
This constructs the corona $K_3\circ K_3$.
The graph is finite, simple and connected, since its three cliques are joined by this triangle.
Each attachment vertex has degree five and each of the nine other vertices has degree three. [Edge list and labeling](witness.json)

## Proof

Each $K_4$ contains at most one zero, since its vertices are pairwise adjacent.
If the clique had weight at most three, its labels would have to be $0,1,1,1$.
At least one vertex with no neighbor outside its clique would then have label one and no neighbor of label at least two.
Thus every clique has weight at least four.

In a clique of weight four, the only possibilities up to permutation are $1,1,1,1$ and $0,1,1,2$.
The first possibility again leaves a vertex labeled one without a qualifying neighbor.
In the second possibility the zero has just one neighbor labeled two inside the clique.
It therefore needs a neighbor outside the clique, so it must be the attachment vertex.
The attachment vertices form a triangle, hence at most one of them can be zero.
The three cliques consequently have total weight at least $4+5+5=14$.

In vertex order from 0 to 11, the labels $(0,2,1,1), (3,0,1,1), (3,0,1,1)$ attain this lower bound.
The three zeros are pairwise nonadjacent, and each sees a three.
Every one sees a two or a three in its own clique.
Thus $\gamma_{\mathrm{oidR}}(G)=14>13=n+1$.

## Exact replay

Run the following commands from the repository root with Python 3.10 or later.

```sh
python proofs/omar-bouchou-2024-conjecture-2/check.py
python -m unittest discover -s proofs/omar-bouchou-2024-conjecture-2
```

The checker enumerates the set $H$ of vertices labeled two or three and every eligible independent zero set $Z$ disjoint from $H$.
Every vertex outside $H$ needs a neighbor in $H$.
For each such pair $(H,Z)$, the forced threes are exactly the sole neighbors in $H$ of zeros having just one such neighbor.
Giving all other guards label two, and the remaining positive vertices label one, produces the cheapest admissible labeling for that pair.
This calculation uses the full edge list and requires no clique decomposition.
The tests also check the displayed labeling, the complete graph $K_4$, low-degree and disconnected graphs, and the optimizer against all labelings of all 64 simple graphs on four numbered vertices. [Prior-work search](prior-work.md)

The [Lean theorem](Proof.lean) checks all 256 possible labelings of a four-clique and proves a lower bound of 14 for every admissible labeling of the full graph.
It also verifies the graph hypotheses and the labeling attaining 14.
The [paper](paper.pdf) presents the proof in one page. [LaTeX source](paper.tex)
