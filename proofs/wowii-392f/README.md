# A 31-vertex counterexample to Graffiti.pc conjecture 392f

**Withdrawn from the open-conjecture count.**
Ronak Patel publicly refuted both 392e and 392f on November 28, 2026.
Patel's 40-vertex graph already uses the nine-vertex subdivided $K_{3,3}$ block that contributes five to 2-domination and four internal matching edges.
The 31-vertex graph below is a smaller witness to the previously disproved inequality. [Patel's original commit and manuscript](https://github.com/ronak14p/wowii-392e-lean/commit/6f8839ef2ac17503b1db111d92362b7d306f1a63)

The 2-domination number of the graph below is **17**.
The proposed upper bound is **16**.

## Conjecture

Let $G$ be a finite simple connected graph of order greater than two.
Write $A$ for its minimum-degree vertices, $A_2$ for its degree-two vertices, and $N(S)$ for all vertices adjacent to at least one vertex of $S$.
Let $\mu$ denote maximum matching size.
The 2-domination number $\gamma_2$ is the minimum size of a set $D$ such that every vertex outside $D$ has at least two neighbors in $D$.
The January 2010 conjecture proposes the following bound. [Author's catalog, entry 392f](https://www.uhd.edu/academics/sciences/mathematics-statistics/wowii/) · [Statement data](https://www.uhd.edu/academics/sciences/mathematics-statistics/wowii/files/conjectures.json)

$$
\gamma_2(G)\leq \mu(G)+\mu(G[N(A_2)])+
\bigl|\{v:|N(v)\cap N(A)|=1\}\bigr|.
$$

## Graph

In $K_{3,3}$ label the parts $\{a,c_1,c_2\}$ and $\{b,d_1,d_2\}$.
Replace the edge $ab$ with the four-edge path $a,u,w,v,b$.
Take three disjoint copies of this nine-vertex graph.
Add two nonadjacent vertices $s,t$, join each to $w$ in every copy, and attach one leaf to each of $s,t$.
These edges give a simple connected graph with 31 vertices and 44 edges.
In the [edge list](witness.json) the first four vertices are $s,t$ and their respective leaves.
The three copies are numbered consecutively from 4, 13 and 22, in the order $a,c_1,c_2,b,d_1,d_2,u,w,v$.

## Why each copy needs five selected vertices

Fix a 2-dominating set $D$ of the whole graph.
Only $w$ has neighbors outside its copy.
Suppose at most four vertices of one copy belong to $D$.

- If neither $u$ nor $v$ belongs to $D$, their degree-two neighborhoods force $a,w,b$ into $D$.
  At most one of the four vertices $c_1,c_2,d_1,d_2$ can then be selected.
  On the side containing that selection, the other ordinary vertex sees only the selected special vertex on the opposite side.
  If none is selected, $c_1$ sees only $b$.
- If exactly one of $u,v$ belongs to $D$, assume by symmetry it is $u$.
  Omitting $v$ forces $w,b$ into $D$, leaving room for at most one additional vertex.
  At least one of $d_1,d_2$ is outside $D$, and all its neighbors lie in $\{a,c_1,c_2\}$, which contains at most one selected vertex.
- If both $u,v$ belong to $D$, at most two vertices of the original $K_{3,3}$ are selected.
  If each part contains at most one, an unselected $c_i$ has at most one selected neighbor.
  If both are in the same part, assume it is the part of $a$.
  Both $c_1$ and $c_2$ must be selected since neither has a selected neighbor in the opposite part.
  Then $a$ is outside $D$ and sees only $u$.

Each case leaves a vertex with too few selected neighbors.
Both leaves are forced as well, so $|D|\geq 3\cdot5+2=17$.
Equality is attained by choosing both leaves and $\{w,a,b,c_1,d_1\}$ in each copy.
Every omitted path vertex sees its two neighbors, $c_2$ sees $b,d_1$, $d_2$ sees $a,c_1$, and both $s$ and $t$ see a leaf and all three chosen copies of $w$.

## The upper bound

- A matching uses at most four internal edges per nine-vertex copy, and at most two further edges because every external edge touches $s$ or $t$.
  Match each of $s,t$ to its leaf and take $au,bv,c_1d_1,c_2d_2$ inside every copy to attain $\mu(G)=14$.
- The degree-two vertices are exactly $u,v$ in each copy.
  Their neighbors are $a,w,b$ in each copy, an independent set, so $\mu(G[N(A_2)])=0$.
- The leaves are the only vertices of minimum degree, giving $N(A)=\{s,t\}$.
  Each $w$ has two neighbors in this set and each leaf has one.
  All other vertices have zero, so the last term is 2.

Thus $17>14+0+2$.
With $k\geq2$ copies, the same calculations give $\gamma_2=5k+2$ and a proposed bound of $4k+4$.
Two copies attain equality, and every $k\geq3$ gives a counterexample.

## Independent replay

From this directory run the following with Python 3.9 or newer.

```sh
python verify.py
python -m unittest -v test_verify
```

The checker reads the edge list and calculates both matching numbers directly.
It computes $\gamma_2$ as an exact minimum hitting set, using the fact that $D$ must meet $\{v\}\cup(N(v)\setminus\{u\})$ for each $u\in N(v)$.
The tests check this equivalence by direct subset enumeration on all four-vertex simple graphs without isolates and include the two-copy equality case.

## Prior-work check

The original December 4 search missed the 392f result in Patel's repository, which is named for 392e. [Patel's proof](https://github.com/ronak14p/wowii-392e-lean/blob/6f8839ef2ac17503b1db111d92362b7d306f1a63/paper.pdf)
The author's catalog lists 392f as open and records earlier counterexamples for the separate variants 392c and 392e. [Author's status comments](https://www.uhd.edu/academics/sciences/mathematics-statistics/wowii/files/comments.json)
An October search reports that 392f survives all connected graphs of orders four through nine, and a December 4 formalization proposal states the same inequality. [Search notes](https://gitlab.com/ai-village-agents/village/graffiti-verification/-/blob/8bd9f691fd56a2ba070ba3a2cb3b6c8750ad6d71/verify/wip/notes_wow2_2domination_block_2026-10-16.md) · [Formalization proposal](https://github.com/google-deepmind/formal-conjectures/pull/9281)
Searches included the identifier, the matching bound on degree-two neighborhoods, the minimum-degree neighbor count, and the construction from a subdivided edge of $K_{3,3}$. [Original work on the series](https://www.uhd.edu/documents/academics/sciences/gpcon2-dominmay17.pdf)
