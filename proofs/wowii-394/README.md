# A 16-vertex counterexample to Graffiti.pc conjecture 394

**Withdrawn from the open-conjecture count.**
A 15-vertex counterexample was publicly committed on November 25, 2026, before this 16-vertex construction was submitted on December 4.
The linked Lean file formalizes the earlier disproof. [Earlier proof, commit 683931b](https://github.com/vjdad4m/maths/commit/683931b0003f1aa99c4b27e70896e6e514998fb9)

The graph below has 2-domination number **9**, while the conjectured upper bound is **8**.

## The conjecture

In January 2010, Graffiti.pc proposed the following inequality for every connected graph $G$ with more than two vertices. [Written on the Wall II, entry 394](https://www.uhd.edu/academics/sciences/mathematics-statistics/wowii/) · [Author's statement data](https://www.uhd.edu/academics/sciences/mathematics-statistics/wowii/files/conjectures.json)

$$
\gamma_2(G) \leq \mu(G) + |E(G[A_2])| + |M|.
$$

A set $D$ is 2-dominating if every vertex outside $D$ has at least two neighbors in $D$, and $\gamma_2$ is the smallest size of such a set.
Here $\mu$ is the maximum matching size, $A_2$ consists of all degree-two vertices, and $M$ consists of the vertices minimizing $\alpha(G[N(v)])$, the independence number of the graph induced by the open neighborhood of $v$. [Author's definitions](https://www.uhd.edu/academics/sciences/mathematics-statistics/wowii/files/definitions.json)

## Construction

Start with a triangle $y_1y_2y_3$ and a vertex $x$.
For each $i\in\{1,2,3\}$, join $x$ to $y_i$ by a two-edge path $x z_i y_i$ through a distinct new vertex.
This seven-vertex graph is $K_4$ with its three edges incident to $x$ subdivided once.

Take two disjoint copies of this graph.
Add a vertex $h$ adjacent to $y_3$ in each copy and a leaf $p$ adjacent to $h$.
These are all the edges, giving a connected simple graph on 16 vertices.
In the [edge list](witness.json), $h=0$, $p=1$, and each copy lists $x,y_1,y_2,y_3,z_1,z_2,z_3$ in that order, starting at 2 and 9 respectively.

## Proof

**Every 2-dominating set has at least nine vertices.**
The leaf $p$ must belong to every such set $D$.
In each copy, at least one of $y_i,z_i$ belongs to $D$ for each $i$, since omitting $z_i$ requires both of its neighbors $x,y_i$.
If a copy contained only three members of $D$, there would be exactly one per pair and $x$ would be outside $D$.
This forces all three $z_i$ into $D$, leaving $y_1$ with just one selected neighbor, $z_1$.
Thus each copy contributes at least four vertices.
Equality is attained by taking $p$ and the four vertices $x,y_1,y_2,y_3$ in each copy.
Each omitted $z_i$ sees $x$ and $y_i$, and $h$ sees $p$ and both copies of $y_3$.

**The maximum matching has size seven.**
At most one matching edge uses $h$, and each seven-vertex copy supplies at most three internal edges.
The edge $hp$ and the three disjoint edges $y_i z_i$ in each copy attain seven.

**The two correction terms are zero and one.**
The six $z_i$ are precisely the degree-two vertices, and they form an independent set.
The leaf has local independence one.
For $h$, the leaf and a triangle vertex are nonadjacent neighbors, and for $x$ any two subdivision vertices suffice.
For $y_i$ take $z_i$ and another triangle vertex, and for $z_i$ take $x$ and $y_i$.
Consequently $M=\{p\}$.

The conjecture would require $9\leq 7+0+1=8$.
The same proof with $k\geq2$ copies gives $\gamma_2=4k+1$ against a bound of $3k+2$, so the gap grows with $k$.

## Independent replay

From this directory, run the following commands with Python 3.9 or newer.
The checker reads the edge list, enumerates candidate 2-dominating sets and independent subsets of each neighborhood, and calculates maximum matching by considering all ways to leave a vertex unmatched or pair it.

```sh
python verify.py
python -m unittest -v test_verify
```

The expected comparison is `Counterexample: 9 > 8`.
The controls include a one-copy graph attaining equality, a cycle with adjacent degree-two vertices, and inputs outside the hypotheses.

## Prior-work check

The original December 4 search missed the November 25 disproof in the public proof index.
This construction is retained as an alternative witness. [November 25 formalization](https://github.com/vjdad4m/maths/blob/683931b0003f1aa99c4b27e70896e6e514998fb9/graffiti-394/Counterexample394.lean)
The author's catalog lists 394 as open, and a same-date formalization proposal reports testing it through order nine. [Catalog](https://www.uhd.edu/academics/sciences/mathematics-statistics/wowii/) · [Formalization proposal 9281](https://github.com/google-deepmind/formal-conjectures/pull/9281)
An earlier exhaustive search specifically reports that 394 survives every connected graph of orders four through nine. [October 2026 search notes](https://gitlab.com/ai-village-agents/village/graffiti-verification/-/blob/8bd9f691fd56a2ba070ba3a2cb3b6c8750ad6d71/verify/wip/notes_wow2_2domination_block_2026-10-16.md)
Searches used the conjecture number, its 2-domination and matching bound, minimum local independence, and the construction from copies of a subdivided $K_4$. [Original work on the 2-domination series](https://www.uhd.edu/documents/academics/sciences/gpcon2-dominmay17.pdf)
