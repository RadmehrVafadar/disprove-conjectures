# An upper bound for two-rainbow domination fails on a 20-vertex cubic planar graph

AutoGraphForge conjecture `f1c51f7c` proposes $\gamma_{r2}(G)\leq\nu(G)$ for every nontrivial finite simple cubic planar graph, where $\nu$ is the maximum size of a matching.
The graph below has **matching number 9** and **two-rainbow domination number 10** under both the catalog's singleton-color convention and the standard set-valued convention. [Published statement, normalized line 887](https://github.com/JanPastorek/AutoGraphForge/blob/4d1a8afc99447cacd2328cca20e47b6493e8dbc5/results/survivors_by_touch_normalised.txt#L887) · [Pastorek's paper](https://arxiv.org/abs/2609.03478)

Under both conventions, each uncolored vertex must have both colors among its neighbors.
GraphCalc assigns at most one color to each vertex and minimizes the number of colored vertices.
The set-valued convention allows both colors on the same vertex and minimizes the total number of color occurrences.
We prove the lower bound even with set-valued labels and give a singleton labeling for the upper bound. [Catalog implementation](https://github.com/JanPastorek/AutoGraphForge/blob/4d1a8afc99447cacd2328cca20e47b6493e8dbc5/pipeline/invariants_graphcalc.py) · [GraphCalc labeling model](https://graphcalc.readthedocs.io/en/stable/_modules/graphcalc/graphs/invariants/domination.html#minimum_rainbow_dominating_function) · [Brešar, Henning and Rall](https://projecteuclid.org/journals/taiwanese-journal-of-mathematics/volume-12/issue-1/RAINBOW-DOMINATION-IN-GRAPHS/10.11650/twjm/1500602498.full)

## Graph and matching

Take one $K_4$ with an edge subdivided, and two triangular prisms each with a rung subdivided.
Add a hub $h$ joined to all three subdivision vertices.
Each branch is planar, and attaching its subdivision vertex to $h$ by a bridge preserves planarity.
The bridges give every subdivision vertex and the hub degree three.
The graph is finite, simple, connected and cubic, with $1+5+7+7=20$ vertices and 30 edges.

Removing $h$ leaves three odd components.
A matching can use at most one edge at $h$, leaving at least one unmatched vertex in each of two other components, so $\nu(G)\leq9$.
A matching with nine edges is recorded in [witness.json](witness.json).

## Rainbow domination

The tetrahedral branch needs at least two color occurrences.
With at most one occurrence, some original vertex is uncolored and cannot see both colors, since no original vertex has an external neighbor.

Each prism branch needs **at least four** occurrences, regardless of the hub's label.
Write its top triangle as $a,b,c$ and its bottom triangle as $a',b',c'$, with subdivision vertex $x$ on the rung $aa'$.
Suppose the branch had at most three occurrences.
At least one of its six original vertices would be uncolored, so both colors must be present inside the branch.
One color appears just once, at a vertex $p$.
Every uncolored original vertex must neighbor $p$.
Since at least three originals are uncolored, $p$ must have three original neighbors, ruling out $x,a,a'$.
By exchanging rows and columns we may take $p=b$.
Its original neighbors are $a,c,b'$, so each of $b,a',c'$ must be colored.
These three vertices consume all three occurrences, leaving $a$ uncolored, its neighbors $c,x$ uncolored, and its neighbor $b$ carrying just one color.
This contradicts the condition at $a$.

The disjoint branches therefore require at least $2+4+4=10$ color occurrences.
A singleton coloring of weight ten colors the two endpoints of the subdivided tetrahedral edge in different colors.
In the first prism color $a,b,c',x$ blue, red, blue, red respectively.
In the second prism color $a,b,c',x$ blue, blue, red, blue respectively.
Every uncolored prism vertex sees both colors, and the hub sees differently colored subdivision vertices.
Thus $\gamma_{r2}(G)=10>9=\nu(G)$ under both conventions.

## Replay

Run from the repository root with Python 3.10 or later.

```sh
python proofs/autographforge-f1c51f7c/verify.py
python -m unittest discover -s proofs/autographforge-f1c51f7c -v
```

The verifier reconstructs the planar branches and checks the degrees and the two explicit certificates.
It independently computes the maximum matching by vertex deletion and both rainbow minima by an exact cover search on the 40 vertex-color requirements.
Each occurrence covers both requirements at its own vertex and the matching color at all of its neighbors.
The singleton search forbids choosing the second color at an already colored vertex.
The [prior-work record](prior-work.md) includes witness-specific searches and the source's treatment of both conventions.
