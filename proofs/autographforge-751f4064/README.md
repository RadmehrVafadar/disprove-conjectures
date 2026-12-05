# An 18-vertex counterexample to AutoGraphForge 751f4064

**Withdrawn from the hunt's count of new disproofs.**
On December 2, 2026, Adam Vajda published a bridgeless 18-vertex counterexample to the exact inequality, indexed by normalized row 1151.
The graph below has two bridges and the same two invariant values.
Vajda also constructed a family with an unbounded gap. [Original disproof](https://github.com/vjdad4m/maths/commit/8dc5a722cbc27e7a838f6af83b71c742abf9f58b) · [Family](https://github.com/vjdad4m/maths/commit/9676739a1549c50f26c1be4a35677da8b3f79f32)

AutoGraphForge proposes $\mu^*(G)\leq\gamma_t(G)$ for every nontrivial finite simple cubic planar graph $G$.
Here $\mu^*$ is the smallest size of a maximal matching, and $\gamma_t$ is the smallest size of a set whose open neighborhoods cover every vertex, including the vertices in the set.
The graph below has $\mu^*(G)=7$ and $\gamma_t(G)=6$. [Published conjecture, normalized line 1151](https://github.com/JanPastorek/AutoGraphForge/blob/4d1a8afc99447cacd2328cca20e47b6493e8dbc5/results/survivors_by_touch_normalised.txt#L1151) · [Release paper](https://arxiv.org/abs/2609.03478)

## Graph and hypotheses

Join the following three graphs by bridges $4\mathbin{-}15$ and $1\mathbin{-}8$.

- In $A$, start with the complete graph on $5,14,16,17$ and subdivide $5\mathbin{-}14$ with vertex $4$.
- In $B$, start with $K_{3,3}$ on parts $\{0,9,15\}$ and $\{1,6,7\}$ and remove $15\mathbin{-}1$.
- In $C$, take the triangular prism with triangles $(2,10,11)$ and $(3,12,13)$ and rungs $2\mathbin{-}3$, $10\mathbin{-}12$, $11\mathbin{-}13$.
  Subdivide $12\mathbin{-}13$ with vertex $8$.

The bridges raise each of the four degree-two vertices to degree three, so the resulting graph is simple, connected and cubic on $5+6+7=18$ vertices.
Both end graphs are subdivisions of planar graphs.
To draw $B$, draw the three internally disjoint paths from $6$ to $7$ through $0,9,15$, then put $1$ in the face between the paths through $0$ and $9$ and join it to both.
Attaching the two remaining components by bridges preserves planarity.
The cyclic neighbor orders in [witness.json](witness.json) also certify an embedding with 11 faces.

## Total domination

The open neighborhoods of $0,1,2,3,4,5$ are, in that order,

$$
\{1,6,7\},\quad \{0,8,9\},\quad \{3,10,11\},\quad
\{2,12,13\},\quad \{5,14,15\},\quad \{4,16,17\}.
$$

They partition all 18 vertices, and each open neighborhood has size three, so $\gamma_t(G)=6$.

## Minimum maximal matching

Let $M$ be any maximal matching.
Every edge of the graph shares an endpoint with some edge of $M$, counting a matching edge itself.

The edges between $\{0,9\}$ and $\{6,7\}$ form a $K_{2,2}$ in $B$.
The two bridges miss these four vertices.
One internal matching edge covers at most one vertex in each part, leaving an edge of this $K_{2,2}$ uncovered.
Thus $M$ has at least two edges inside $B$.

The edges in $A$ together with its incident bridge contribute at least two edges of $M$.
If the bridge is unused, all seven internal edges must be covered internally, and a single edge in a cubic graph covers at most five edges.
If the bridge is used, the edge $16\mathbin{-}17$ still needs an internal matching edge to cover it.

The edges in $C$ together with its incident bridge contribute at least three edges of $M$.
When the bridge is used, the eight edges of $C-8$ all need internal coverage, requiring at least two more edges.
When the bridge is unused, two internal edges could cover all ten edges of $C$ only if each covered five and their covered edges were disjoint.
Both would then avoid the degree-two subdivision vertex $8$, and there could be no edge joining their endpoints.
In $C-8$, the top row is a triangle, the bottom row a path, and the three rungs join corresponding vertices.
Two disjoint edges touching the top row are joined in the triangle, and any two bottom edges intersect.
A top edge and a bottom edge share a column and hence have a rung joining their endpoints.
A bottom edge and a disjoint rung are joined through the middle vertex of the bottom path.
This exhausts the pairs of disjoint edges in $C-8$.

The three counts use disjoint edge sets, so every maximal matching has size at least $2+2+3=7$.
Equality is attained by the matching below, whose unmatched vertices $5,6,8,14$ are independent.

$$
\{0\mathbin{-}1,\ 7\mathbin{-}9,\ 4\mathbin{-}15,\ 16\mathbin{-}17,\ 10\mathbin{-}12,\ 3\mathbin{-}13,\ 2\mathbin{-}11\}.
$$

## Replay

From the repository root, run the following commands with Python 3.9 or later.

```sh
python proofs/autographforge-751f4064/verify.py
python -m unittest discover -s proofs/autographforge-751f4064 -v
```

The checker enumerates maximal matchings independently of the three-part proof and counts 458 of size seven, 806 of size eight and 12 of size nine.
It also checks total domination by exhaustive subset enumeration, verifies a spherical rotation system and checks both supplied certificates.
See the [dated prior-work search](prior-work.md).
