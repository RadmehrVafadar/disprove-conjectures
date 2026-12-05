# The Mycielski construction can preserve the neighbor-locating chromatic number

Alcón, Gutierrez, Hernando, Mora and Pelayo conjectured that every finite simple undirected graph $G$ satisfies $\chi_{NL}(\mu(G))=\chi_{NL}(G)+1$.
The connected seven-vertex graph below has $\chi_{NL}(G)=5$, and its Mycielskian has a neighbor-locating coloring with five colors. [Conjecture 3, §7](https://arxiv.org/pdf/1806.11465#page=17) · [Journal version](https://doi.org/10.1016/j.tcs.2019.01.039)

For a vertex coloring $c$, write $S(x)=\{c(y):xy\in E\}$ for the colors in the open neighborhood of $x$.
A neighbor-locating coloring is a proper coloring in which vertices of the same color have different sets $S(x)$.
The fewest colors in such a coloring is $\chi_{NL}$.

## The seven-vertex graph requires five colors

Take the complete bipartite graph with parts $\{v_0,v_1,v_2\}$ and $\{v_3,v_4\}$, then add a triangle on $v_2,v_5,v_6$.
The two connected subgraphs meet at $v_2$, giving a connected simple undirected graph with seven vertices and nine edges.

The vertices $v_0,v_1$ have identical open neighborhoods, so they must have distinct colors $A,B$.
The same argument gives distinct colors $C,D$ for $v_3,v_4$.
Every vertex of the first pair is adjacent to both vertices of the second, so all four colors are distinct.

Suppose these four colors suffice.
Vertex $v_2$ is adjacent to $v_3,v_4$, so by interchanging $v_0,v_1$ we may give $v_2$ color $A$.
Since $S(v_0)=\{C,D\}$, one of $v_5,v_6$ must have color $B$ to distinguish $v_2$ from $v_0$.
Interchange $v_5,v_6$ to give $v_5$ color $B$.
Vertex $v_6$ now has color $C$ or $D$, say $C$ after interchanging $v_3,v_4$.
But $v_6$ and $v_3$ now have color $C$ and the same neighbor colors $\{A,B\}$.
This contradiction proves $\chi_{NL}(G)\ge5$.

In vertex order $v_0,\ldots,v_6$, the coloring $(0,1,1,2,3,4,2)$ attains five.
Its two color-1 vertices have neighbor sets of colors $\{2,3\}$ and $\{2,3,4\}$, and its two color-2 vertices have $\{0,1\}$ and $\{1,4\}$.
Every edge joins different colors, and each remaining color appears once.

## Five colors for the Mycielskian

The graph $\mu(G)$ retains the original edges, adds a shadow $u_i$ adjacent to every original neighbor of $v_i$, and joins an apex $w$ to all seven shadows.
These rules give 15 vertices and $3\cdot9+7=34$ edges.
Give the original vertices the five-color assignment above, the shadows $u_0,\ldots,u_6$ the colors $(4,0,0,3,4,3,0)$, and the apex color 1.
The table groups vertices by color and lists their neighbor-color sets in the same order.

| Color | Vertices | Neighbor-color sets |
| --- | --- | --- |
| 0 | $v_0,u_1,u_2,u_6$ | $\{2,3,4\}$, $\{1,2,3\}$, $\{1,2,3,4\}$, $\{1,4\}$ |
| 1 | $v_1,v_2,w$ | $\{2,3,4\}$, $\{0,2,3,4\}$, $\{0,3,4\}$ |
| 2 | $v_3,v_6$ | $\{0,1,4\}$, $\{0,1,3,4\}$ |
| 3 | $v_4,u_3,u_5$ | $\{0,1,4\}$, $\{0,1\}$, $\{1,2\}$ |
| 4 | $v_5,u_0,u_4$ | $\{0,1,2\}$, $\{1,2,3\}$, $\{0,1\}$ |

Every set omits the color of its row, and the sets within each row are distinct.
Thus $\chi_{NL}(\mu(G))\le5<6=\chi_{NL}(G)+1$.

## Replay

Run from the repository root with Python 3.10 or newer.

```sh
python proofs/alcon-et-al-mycielski-conjecture-3/check.py proofs/alcon-et-al-mycielski-conjecture-3/witness.json
python -m unittest discover -s proofs/alcon-et-al-mycielski-conjecture-3 -v
```

The checker validates both colorings and rules out every smaller proper partition, giving the exact values 5 and 5.
It enumerates partitions by naming each new color at its first occurrence in a fixed vertex order.
The tests independently enumerate all $4^7$ assignments on $G$, build the 34 lifted edges, and compute neighbor-color masks directly from those edges.
They also check the equality on $K_2$ and reject a graph with a loop. [Witness](witness.json) · [Prior-work search](PRIOR_WORK.md)

The [Lean proof](Proof.lean) verifies the graph hypotheses, the minimum of five for the base graph and all fifteen vertex signatures in the lifted coloring.
The [one-page paper](paper.pdf) includes the hand proof excluding four colors. [LaTeX source](paper.tex)
