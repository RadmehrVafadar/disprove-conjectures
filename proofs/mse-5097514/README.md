# A bipartite graph with 100 good edges

Racunity conjectured on Mathematics Stack Exchange on September 21, 2025, that the largest possible number of good edges is 84.
The hypotheses are a simple bipartite graph with parts $U,V$ of sizes 25 and 26, exactly 105 edges and no isolated vertices.
An edge $uv$, with $u\in U$ and $v\in V$, is good when $d(u)>d(v)$.
The exact maximum is 100. [Original statement](https://math.stackexchange.com/questions/5097514/maximum-number-of-edges-u-v-in-a-bipartite-graph-with-degu-degv)

## Counterexample

Take five disjoint copies of $K_{4,5}$, each with four vertices in $U$, and one disjoint copy of $K_{5,1}$ with five vertices in $U$.
The resulting simple bipartite graph has $5\cdot4+5=25$ left vertices, $5\cdot5+1=26$ right vertices and $5\cdot20+5=105$ edges.
Every vertex has positive degree.
Each of the 100 edges in the first five components joins a left vertex of degree 5 to a right vertex of degree 4.
Each of the five remaining edges joins a left vertex of degree 1 to a right vertex of degree 5.
There are exactly 100 good edges, exceeding 84. [Adjacency lists](witness.json)

## Upper bound

For each edge $uv$ define $w(uv)=1/d(v)-1/d(u)$.
Summing the first term over all edges counts every right vertex once, and summing the second counts every left vertex once.
Consequently $\sum_{uv\in E}w(uv)=26-25=1$.

Suppose that at most four edges are bad.
At least 21 left vertices are incident only with good edges, since each bad edge has just one left endpoint.
Choose 21 such vertices and call the set $S$.
For each $u\in S$, put $d=d(u)$.
Every neighbor of $u$ has degree between 1 and $d-1$, so $d\ge2$ and every edge out of $u$ has weight at least $1/(d-1)-1/d$.
The sum of the weights at $u$ is therefore at least $1/(d-1)$.

The other four left vertices each use at least one edge, which gives $\sum_{u\in S}(d(u)-1)\le 105-4-21=80$.
Cauchy-Schwarz gives

$$
\sum_{u\in S}\frac{1}{d(u)-1}
\ \ge\ \frac{21^2}{\sum_{u\in S}(d(u)-1)}
\ \ge\ \frac{441}{80}.
$$

Every good edge outside $S$ has positive weight, and each bad edge has weight greater than $-1$.
Thus the sum of all edge weights is at least $441/80-4=121/80>1$, a contradiction.
Every admissible graph has at least five bad edges, so the example attains the maximum.

## Replay

Run these commands in this directory using Python 3.9 or later.

```sh
python verify.py
python -m unittest -v test_verify
```

The checker accepts a JSON array giving each left vertex's right neighbors, numbered 0 through 25.
It enforces the part sizes, simplicity, the edge count and the absence of isolated vertices before comparing degrees.
The tests independently count the witness by transposing its incidence matrix, check an admissible 16-good-edge graph, and exercise missing edges, isolates and parallel edges.

The [Lean proof](Proof.lean) checks the original hypotheses and the witness's 100 good edges by kernel reduction with Lean 4.26.0.
The [paper](paper.pdf) gives the construction and the proof of the upper bound. [LaTeX source](paper.tex)

## Prior-work search

No prior public disproof found as of 2026-12-05 UTC.
Both revisions of the original post, the public answers and comments, linked questions, and the author's public questions were checked.
The original post had no public answers or comments at the time of the check. [Post timeline](https://math.stackexchange.com/posts/5097514/timeline) · [Author's questions](https://math.stackexchange.com/users/1425056/racunity?tab=questions)

Searches used the post identifier, author, exact title, the four numbers 25, 26, 105 and 84, the 100-good-edge conclusion, and the five complete bipartite components with a star.
They covered graph and marked-grid formulations in web, MathOverflow, olympiad, MathDB-indexed and public GitHub searches, including commits, issues and repository READMEs.
Additional public proof archives were searched by post number, author, and the phrases “good edges” and “105 indistinguishable”. [GitHub commit search](https://github.com/search?q=%22Racunity%22+%22good+edges%22&type=commits) · [GitHub repository search](https://github.com/search?q=%22Racunity%22+%22good+edges%22+in%3Areadme&type=repositories)

An earlier 2025 post uses the same reciprocal-degree counting identity to compare part sizes when every edge satisfies a weak degree inequality.
Its conclusion concerns part sizes and supplies no graph addressing the proposed 84-edge bound. [Behrad’s double-counting argument](https://math.stackexchange.com/questions/5036352/in-a-bipartite-graph-g-a-b-such-that-there-is-no-trivial-vertex-in-a-i-in)
