# An 18-vertex counterexample to AutoGraphForge 6888743e

Ján Pastorek’s catalog proposes $3\gamma_{dR}(G)\le 7\alpha(G)+5$ for nontrivial connected cubic graphs.
Here $\alpha$ is the largest size of an independent vertex set.
A double Roman dominating function labels vertices with $0,1,2,3$ so that each zero has a neighbor labeled 3 or two neighbors labeled 2, and each one has a neighbor labeled at least 2.
The minimum sum of the labels is $\gamma_{dR}$. [Source row 2588](https://github.com/JanPastorek/AutoGraphForge/blob/4d1a8afc99447cacd2328cca20e47b6493e8dbc5/results/survivors_by_touch_normalised.txt#L2588) · [Release record](https://github.com/JanPastorek/AutoGraphForge/blob/4d1a8afc99447cacd2328cca20e47b6493e8dbc5/results/cegis_results.json) · [Original definition](https://doi.org/10.1016/j.dam.2016.03.017)

The graph below has $\gamma_{dR}=16$ and $\alpha=6$, giving $48>47$.

## The graph

Take three identical blocks, numbered $i=0,1,2$ cyclically.
Block $i$ has vertices $6i+j$ for $0\le j<6$ and contains the triangles with local labels $0,1,2$ and $3,4,5$.
Add the edges $1$–$4$ and $2$–$5$ within every block.
Join vertex $3$ of each block to vertex $0$ of the next block.
Each block is a triangular prism with one rung removed, and its two vertices on the removed rung are called its terminals.
Their external edges restore degree three, and all other vertices already have degree three.
The resulting graph is simple, connected, and has 18 vertices.
The six triangles cover every vertex, and local vertices $1$ and $5$ of each block form a six-vertex independent set.
Thus $\alpha=6$. [Edge list](witness.json)

## Double Roman domination

There is an optimal labeling without ones.
If a one has a neighboring three, lower the one to zero.
Otherwise raise a neighboring two to three and lower the one to zero, preserving the weight.
Iterate this operation until every label is zero, two or three.

For one block let $w$ be its label sum, let $q$ count its positive terminals, and let $r$ count its zero terminals that require a positive external neighbor because the labels inside the block do not protect them.
Write $d=q-r$.
Summed over all three blocks, $\sum d\ge 0$ because each terminal counted by $r$ has its own distinct positive external neighbor.

The four nonterminals form a 4-cycle.
Each terminal sees two consecutive vertices of that cycle, and their two pairs are disjoint.
One positive vertex cannot protect all four nonterminals, so $w\ge4$.
If $w=4$, both positives are twos.
A positive terminal would leave two nonterminals on the opposite side outside its neighborhood, and only one other positive could protect them.
Hence the two twos are opposite on the 4-cycle, and both terminals need external help, giving $d=-2$.
If $w=5$, the labels are a three and a two.
All four nonterminals must be in the closed neighborhood of the three or be the two itself.
The three therefore lies on the 4-cycle and the two lies opposite it.
Precisely one terminal needs external help, so $d=-1$.
If $w\ge6$, use $d\le2$.
Together these cases give $2w\ge10+d$, with equality possible only when $(w,d)=(4,-2)$ or $(6,2)$.

Summing gives total weight at least 15.
Equality would require three numbers from $\{-2,2\}$ to sum to zero, which is impossible.
Weight 16 is attained by labeling vertices $0,3,6,9$ with three and $13,17$ with two, leaving every other vertex zero.
This proves the claimed violation.

The [paper](paper.pdf) gives the block argument in one page. [LaTeX source](paper.tex)
The [Lean proof](Proof.lean) models all four vertex labels, checks the 4,096 labelings of a block, and proves the lower bound by summing the constraints on the three blocks.
It also verifies an independent set of size six and a labeling of weight sixteen.

## Replay

Run these commands from the repository root with Python 3.10 or later.

```sh
python proofs/autographforge-6888743e/check.py
python -m unittest discover -s proofs/autographforge-6888743e
```

The checker independently enumerates the possible sets of positive vertices.
For each such set that dominates the graph, the exact cheapest labeling puts a three on every vertex that is the unique positive neighbor of some outside vertex and a two everywhere else in the set.
A separate recurrence computes the independence number.
The tests include the witness, the complete graph on four vertices, disconnected and noncubic cases, and malformed input. [Prior-work search](prior-work.md)
