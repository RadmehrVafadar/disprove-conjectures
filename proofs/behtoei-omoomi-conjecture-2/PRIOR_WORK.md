# Prior public disproof search

**No prior public disproof found as of 2026-12-05.**
The search covered both directions of the proposed equality and all admissible dimensions, as well as the 5 by 5 witness with seven colors.

## Closest mathematical results

- The published conjecture and the December 2012 preprint give the same strict threshold.
  Their proven complete-product cases and the additional range discussed immediately above Conjecture 2 stop at or before the threshold. [Published problem, p. 234](https://combinatorialpress.com/article/ars/Volume%20126/volume-126-paper-19.pdf#page=14) · [Preprint, section 4](https://arxiv.org/pdf/1106.3453#page=11)
- Mariza Wenni's Theorem 2.6 (2013) proves formulas for $m\le m_0-1$ and $m_0+1\le m\le n/2$, where $m_0$ is the largest integer with $m_0(m_0-1)\le n+1$.
  The explicit two-, three- and four-row examples lie outside the conjecture.
  The cyclic construction in that article also fails if extended into the conjectured range, as detailed below. [Wenni, pp. 19–22](https://jmua.fmipa.unand.ac.id/index.php/jmua/article/download/38/35/74#page=6)
- On a diameter-two graph, the own color and the colors absent from the open neighborhood determine the distance code.
  Hernando et al.'s neighbor-locating product bound in Theorem 4.6 gives $m+n-1$, which exceeds $n+3$ throughout the range $m\ge5$.
  Later product results give constructions with a path or cycle factor. [Neighbor-locating product bound](https://web.mat.upc.edu/ignacio.m.pelayo/research/DMD2018_paper_28.pdf#page=5) · [Three graph products](https://combinatorialpress.com/jcmcc-articles/volume-122/neighbor-locating-coloring-on-graphs-three-products/)
- The rook graph is the line graph of $K_{m,n}$, so locating its vertices is equivalent to resolving the **edges** of $K_{m,n}$ using a proper edge coloring.
  The 2003 and 2005 papers on this invariant give general bounds, results for trees, and bounds for complete graphs. [Saenpholphat and Zhang](https://doi.org/10.1155/S0161171203211492) · [Chartrand, Saenpholphat and Zhang](https://combinatorialpress.com/article/ars/Volume%20074/volume-74-paper-3.pdf)
- Sabeghi et al. (2026, Theorem 2) claim $m+n-1$ for this equivalent edge invariant, which would predict nine on the present graph.
  Their construction treats a coloring of $K_{m,n}-u_1$ and adds fresh colors to edges at $u_1$.
  The lower-bound argument assumes the previous palette and infers a repeated color from using fewer fresh colors, although an edge at $u_1$ can reuse an available old color.
  It therefore does not establish a lower bound on arbitrary colorings.
  The seven-color matrix in this dossier directly contradicts their stated formula as well.
  Their computed complete-bipartite example in Table 2 is $K_{4,5}$, outside Conjecture 2. [Theorem 2 and Table 2](https://onlinelibrary.wiley.com/doi/10.1155/ijmm/8290780)
- Korivand, Mojdeh, Baskoro and Erfanian (2024) distinguish the **vertices** of a bipartite graph by a partition of its edges into matchings.
  Their balanced construction does not distinguish edges of the same color in different rows and columns of the rook graph.
  In their square matrix, with rows and columns numbered from zero and after a global color translation, cells $(0,3)$ and $(3,0)$ have the same color and both see every color for $n\ge5$.
  Their rectangle with unequal sides uses $n+1$ colors, whereas the original paper proves that a locating coloring with that palette requires $m(m-1)\le n+1$, impossible in Conjecture 2's range. [Korivand et al., Theorem 2.2](https://www.ejgta.org/index.php/ejgta/article/download/2011/pdf_300#page=4) · [Authors' preprint, section 3](https://arxiv.org/pdf/1106.3453)

## Checking Wenni's cyclic construction outside its proven range

Up to indexing, the formula is $a_{ij}=j-2i\pmod q$ with $q=n+2$, $0\le i<m$, and $0\le j<n$.
If $n$ is even, rows repeat every $q/2$, violating propriety in every conjectured dimension.
If $n$ is odd, write $q=2s+1$ and take the first $m=s+2$ rows, the smallest admissible height.
Row $i$ omits the pair $-2i-2,-2i-1$ modulo $q$.
These $2m=q+3$ omissions give three colors multiplicity $d_a=2$ and each other color multiplicity one.
For colors $x,y$ omitted by a given row, at least $2m-d_x-d_y-n$ columns contain both, by inclusion-exclusion.
Each corresponding cell sees every color in its row or column.
Summing over rows gives at least $m(2m-n)-\sum_a d_a^2=3s>q$ such cells, so two have identical codes.
Adding more rows preserves this collision.

## Public indexes and witness-specific searches

Searched the authors, article title, arXiv identifier `1106.3453`, and combinations of `Conjecture 2`, `rook graph`, `two complete graphs`, `Hamming graph`, `Latin rectangle`, `locating coloring`, `neighbor-locating`, `resolving edge coloring`, `complete bipartite`, `5 by 5`, `seven colors`, `K5 square K5`, `n+3`, and `bilangan kromatik lokasi`.
Searches included mathematical literature indexes, MathDB and ProbXiv indexing, solved-conjecture archives, and GitHub's public commits, issues and repository indexes. [Original preprint metadata](https://arxiv.org/abs/1106.3453) · [Public MathDB collection](https://probxiv.com/collections/mathdb) · [GitHub commit search](https://github.com/search?q=%22Behtoei%22+%22Omoomi%22&type=commits)

The exact author-pair GitHub search returned one mathematical commit, which proves Conjecture 3 of the same paper about a complete graph times a cycle or path.
The adjoining submission directory contains no other locating-chromatic result.
Direct MathDB problem-page requests returned HTTP 403, so the search also used indexed pages and the public submission archive. [Conjecture 3 submission](https://github.com/mjkang-estrella/math/commit/1c2ceb877c88b6c054b5dcf80a9f3090e238889f)

The SCOPE archive's rook-graph result concerns open-independent locating **codes**, a set of selected vertices distinguished by open neighborhoods.
The archived proof titles and a full-text search of other public proof repositories yielded no disproof of the locating-chromatic equality. [SCOPE research archive](https://github.com/SCOPE-Science/SCOPE2026) · [Public solved-conjecture history](https://itsdavis.com/solved-conjectures/history/)

The final search on 2026-12-05 at 06:26 UTC repeated the seven-color, 5 by 5, rook-graph and complete-bipartite queries.
GitHub returned zero commits for `"rook graph" "seven colors"`, zero issues for `Behtoei Omoomi in:title,body` and `"rook graph" "locating chromatic" in:title,body`, and zero repositories for `"Behtoei" "Omoomi" in:readme`.
