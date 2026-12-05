# Counterexample to AutoGraphForge 94acc505

**Withdrawn from the open-conjecture count on 2026-12-04.**
This 34-vertex certificate remains available for audit and formal verification.
The proposed inequality already fails as a consequence of published bounds that predate AutoGraphForge.

Ján Pastorek's AutoGraphForge proposes that every nontrivial subcubic tree $T$ satisfies $\gamma_t(T)+8\le 5b(T)$.
Here nontrivial means at least two vertices, subcubic means maximum degree at most three, $\gamma_t$ is the total domination number, and $b$ is the burning number.
The source writes the inequality as $\gamma_t(T)/5+8/5\le b(T)$. [Published conjecture, normalized line 1990](https://github.com/JanPastorek/AutoGraphForge/blob/4d1a8afc99447cacd2328cca20e47b6493e8dbc5/results/survivors_by_touch_normalised.txt#L1990) · [Pastorek's paper](https://arxiv.org/abs/2609.03478)

## Witness and proof

Start with a root with three children.
Every vertex at depth one or two has two children, and each vertex at depth three has one leaf child.
The levels have sizes $1,3,6,12,12$, respectively.
The resulting graph is a tree on 34 vertices since every vertex except the root has a unique parent and reaches the root by following its parents.
The root and the vertices at depths one and two have degree three, those at depth three have degree two, and the leaves have degree one. [Edge list](witness.json)

A total dominating set has to contain a neighbor of every vertex, including each vertex of the set itself.
Each leaf forces its depth-three parent into every total dominating set, accounting for 12 vertices.
For each of the six depth-two vertices, choose one of its depth-three children.
The chosen child also needs a neighbor in the set, either its depth-two parent or its leaf child.
These six pairs are mutually disjoint and contain none of the 12 forced vertices.
The root needs a neighbor at depth one, giving a nineteenth vertex.
Conversely, all vertices at depths two and three together with one depth-one vertex totally dominate the tree, so $\gamma_t(T)=19$.

In graph burning, each round ignites one vertex and allows fires from the preceding round to spread one edge.
Ignite the root in round one.
By the end of round five the first fire alone reaches every vertex because all vertices are within four edges of the root.
Therefore $5b(T)\le25$, while $\gamma_t(T)+8=27$. [Definition of graph burning](https://arxiv.org/abs/1507.06524)

## Independent replay

Run the following commands from this directory with Python 3.10 or later.
The checker validates the graph hypotheses, computes the minimum number of open neighborhoods covering the vertices, and enumerates legal burning states for all lengths shorter than the radius upper bound.

```sh
python verify.py
python -m unittest -v test_verify
```

The exact values are $\gamma_t(T)=19$ and $b(T)=5$.
The controls include the four-vertex path, which attains equality, and graphs violating the tree, degree or order hypotheses.

## Prior-work check

Bessy, Bonato, Janssen and Rautenbach proved $b(G)\le\sqrt{12n/7}+3$ for every connected graph on $n$ vertices.
On every subcubic graph each selected vertex can totally dominate at most three vertices, so $\gamma_t(G)\ge\lceil n/3\rceil$.
Consequently $\gamma_t(G)+8>5b(G)$ on every sufficiently large subcubic tree.
For example, at $n=900$ the same bounds give $\gamma_t+8\ge308$ and $b<43$, hence $5b\le210$.
The archived finite witness gives a smaller explicit example of this prior mathematical consequence. [Bessy, Bonato, Janssen and Rautenbach, *Bounds on the Burning Number* (2015 preprint, revised 2016)](https://arxiv.org/abs/1511.06023)

The 2026-12-04 search had found no earlier report identifying this exact released row.
Searches used the identifier `94acc505`, normalized line 1990 and raw line 2055, Pastorek's name, the equivalent inequality $\gamma_t\le5b-8$, and terms including subcubic tree, radius four, subdivided terminal edges and 34 vertices.
The author's refutation list contained 1,413 records and the public independent screen contained 1,081 refutations.
Checking their distinct labeled witness graphs against this inequality found no violation among the 10 qualifying trees in the author's list or the 37 in the independent screen, including its original and reduced witnesses. [Author's refutations](https://github.com/JanPastorek/AutoGraphForge/blob/4d1a8afc99447cacd2328cca20e47b6493e8dbc5/results/cegis_refuted.json) · [Independent screen and results](https://github.com/aarushbathula/graph-refutations/blob/HEAD/RESULTS.md)

The author's issue 10 reports a different bound on total domination and burning for chordal claw-free graphs, using a clique with pendant leaves.
The separate classification for paths concerns vertex clique cover and burning.
The checked public result indexes yielded no disproof of this subcubic-tree inequality. [Author's issues](https://github.com/JanPastorek/AutoGraphForge/issues) · [Issue 10](https://github.com/JanPastorek/AutoGraphForge/issues/10) · [Path clique-cover result](https://github.com/Manateek1/path23) · [Public proof index](https://github.com/vjdad4m/maths) · [Additional graph refutations](https://github.com/AIAYN-creator/graffiti-counterexamples)
