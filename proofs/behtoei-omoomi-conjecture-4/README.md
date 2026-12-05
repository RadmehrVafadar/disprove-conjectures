# A Cartesian product that needs more than three extra locating colors

Conjecture 4 of Behtoei and Omoomi asserts that connected graphs $G,H$ satisfy $\chi_L(G\square H)\le\max\{\chi_L(G),\chi_L(H)\}+3$.
The number $\chi_L$ is the minimum size of a proper vertex coloring for which every two distinct vertices have different vectors of shortest distances to the nonempty color classes. [Published statement, p. 234](https://combinatorialpress.com/article/ars/Volume%20126/volume-126-paper-19.pdf#page=14) · [Authors' preprint, Section 4](https://arxiv.org/pdf/1106.3453#page=11)

## Witness

Take $G=H=K_{64}$, the simple complete graph on 64 vertices.
Each factor is connected and has locating chromatic number exactly 64, since adjacent vertices require distinct colors and singleton classes distinguish all 64 vertices.
Their Cartesian product consists of 4,096 squares, adjacent when they share a row or a column and are distinct.
It is connected because any two squares can be joined through a cross-corner.
The conjecture predicts that 67 colors suffice. [Witness](witness.json)

## Proof

Suppose the product has a locating coloring with at most 67 colors.
Embed its palette in a set of 67 names, allowing unused names.
The 64 cells in every line have distinct colors, so exactly three names are absent from each line.
Let $R_i$ be the three names missing from row $i$, let $C_j$ be the three names missing from column $j$, and put $P_{ij}=R_i\cap C_j$.

The pair consisting of a cell's own color and $P_{ij}$ determines its distance code.
The own color is at distance zero, an occurring color in $P_{ij}$ is at distance two, and every other occurring color is at distance one.
All unused names are missing everywhere and contribute no coordinate to the original code.
Consequently, at most 67 cells can have any specified $P_{ij}$, including the empty set.

For each nonempty set $P$ of names, let $a_P$ count rows with $P\subseteq R_i$ and let $b_P$ count columns with $P\subseteq C_j$.
The number of cells with $P_{ij}=P$ is at most $\min(67,a_Pb_P)$.
For arbitrary nonnegative integers $a,b$,

$$
\min(67,ab)\le4(a+b).
$$

Indeed, if $a+b\ge17$ the right side is at least 68.
If $a+b\le16$, then $4ab\le(a+b)^2\le16(a+b)$.
There are seven nonempty subsets of each line's three missing names, so

$$
\sum_{P\ne\varnothing}a_P=\sum_{P\ne\varnothing}b_P=64\cdot7.
$$

Counting all cells now gives $4096\le67+4(64\cdot7+64\cdot7)=3651$, a contradiction.
Thus $\chi_L(K_{64}\square K_{64})\ge68$.

## Replay

Run these commands from the repository root.

~~~sh
python proofs/behtoei-omoomi-conjecture-4/check.py
python -m unittest discover -s proofs/behtoei-omoomi-conjecture-4 -v
ruff check proofs/behtoei-omoomi-conjecture-4
~~~

The checker exhausts all 4,225 pairs $(a,b)$ of admissible row and column counts and computes the final bound with integers.
An independent check maximizes the product at each fixed sum.
The controls include the connected product $K_2\square K_2$, an invalid factor order, and a false counting certificate.
The [Lean proof](Proof.lean) counts the cells for an arbitrary proper locating coloring on the full board. [Paper](paper.pdf) · [LaTeX source](paper.tex)

## Prior work

No prior public disproof found as of 2026-12-05.

- The authors' main complete-product theorem, and Wenni's Theorem 2.6, give exact results for shorter rectangles and lower bounds that allow 67 colors on the $64\times64$ board.
  Inayah, Aribowo and Yahya's book graphs have factors $P_2$ and a star. [Behtoei and Omoomi](https://arxiv.org/pdf/1106.3453) · [Wenni, Theorem 2.6](https://jmua.fmipa.unand.ac.id/index.php/jmua/article/download/38/35/74#page=6) · [Book graphs](https://doi.org/10.1155/2021/3716361)
- The rook graph is the line graph of $K_{64,64}$.
  Sabeghi et al. claim the resolving edge chromatic number of $K_{m,n}$ equals $m+n-1$.
  Their upper bound constructs a coloring by assigning fresh colors to the edges of one vertex.
  The argument for their lower bound considers replacements in that construction and leaves arbitrary colorings untreated.
  In particular the seven-color $5\times5$ example contradicts their claimed value nine.
  Their computational table includes $K_{4,5}$, outside the sizes where their formula would violate the proposed product bound. [Sabeghi et al., Theorem 2 and Table 2](https://doi.org/10.1155/ijmm/8290780) · [Seven-color witness](../behtoei-omoomi-conjecture-2/)
- The literature on neighbor-locating colorings gives product bounds and several path and cycle cases.
  For these colorings, vertices of the same color must have different sets of neighbor colors.
  This agrees with the distance-code condition when the diameter is two.
  For larger diameters a lower bound for the neighbor-locating number need not carry over to the locating number. [Alcón et al., Proposition 3](https://arxiv.org/abs/1806.11465) · [Neighbor-locating product results](https://doi.org/10.61091/jcmcc122-06)
- The ordinary code-counting bound is $|V|\le(d+1)^q$ for diameter $d$ and $q$ colors.
  Applied to hypercubes it gives a second way to see the obstruction to a universal product bound: iterated squaring of $K_2$ would give at most $2+3s$ colors in dimension $2^s$, while the code-counting bound requires at least $2^s/\log_2(2^s+1)$.
  The 2002 bound is due to Chartrand, Erwin, Henning, Slater and Zhang.
  The concrete $64\times64$ witness above uses a stronger count specific to rook graphs. [Bibliographic reference and statement of the bound](https://www.tandfonline.com/doi/pdf/10.1080/09728600.2013.12088749#page=2)
- Korivand et al.'s edge-locating coloring distinguishes vertices of the original graph by their distances to matchings.
  The line-graph formulation here distinguishes the edges of that same graph. [Korivand et al., definition](https://www.ejgta.org/index.php/ejgta/article/view/2011)
- Searches covered the authors, conjecture number, complete products, Latin squares, resolving edge colorings of complete bipartite graphs, missing row and column colors, Cartesian powers, hypercubes and high-dimensional grids.
  The indexed citing papers and native GitHub searches were checked along with 34 public proof repositories.
  The public MathDB submission located in the search concerns the separate complete-graph times cycle conjecture.
  Direct requests for the neighboring MathDB records returned HTTP 403. [Citing papers](https://api.openalex.org/works?filter=cites:W1581171167) · [Conjecture 3 submission](https://github.com/mjkang-estrella/math/commit/1c2ceb877c88b6c054b5dcf80a9f3090e238889f)
