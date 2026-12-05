# Prior-work search for f1c51f7c

No prior public disproof found as of 2026-12-04 (New York).

Pastorek's release marks `f1c51f7c` as `proposed`, with normalized physical line 887 and raw physical line 936.
Excluding headers, its one-based positions are 870 and 930 and its zero-based positions are 869 and 929.
The release has no Lean statement or proof for this entry.
The catalog's GraphCalc implementation has singleton labels, while the standard two-rainbow domination definition permits multiple colors at a vertex. [Normalized statement](https://github.com/JanPastorek/AutoGraphForge/blob/4d1a8afc99447cacd2328cca20e47b6493e8dbc5/results/survivors_by_touch_normalised.txt#L887) · [Raw statement](https://github.com/JanPastorek/AutoGraphForge/blob/4d1a8afc99447cacd2328cca20e47b6493e8dbc5/results/survivors_by_touch.txt#L936) · [Source records](https://github.com/JanPastorek/AutoGraphForge/blob/4d1a8afc99447cacd2328cca20e47b6493e8dbc5/results/cegis_results.json) · [GraphCalc source](https://graphcalc.readthedocs.io/en/stable/_modules/graphcalc/graphs/invariants/domination.html#minimum_rainbow_dominating_function)

The author's 13 issues, pull requests, public issue comments and cross-shard refutations were checked with the ID, row numbers and invariant names.
Aarush Bathula's table of 1,081 refuted rows, the AIAYN candidate archive, the `vjdad4m/maths` problem index and proof trails, and the Axiom, advayc and Ragusa archives were also checked.
All six cubic planar graphs among the 288 distinct upstream graph encodings and all 24 cubic planar graphs among 617 distinct original or reduced Bathula graphs admitted a singleton coloring of weight at most the matching number. [Author’s issues](https://github.com/JanPastorek/AutoGraphForge/issues?q=is%3Aissue) · [Author’s archived witnesses](https://github.com/JanPastorek/AutoGraphForge/blob/4d1a8afc99447cacd2328cca20e47b6493e8dbc5/results/cegis_refuted.json) · [Bathula's screen](https://github.com/aarushbathula/graph-refutations/blob/main/RESULTS.md) · [AIAYN](https://github.com/AIAYN-creator/graffiti-counterexamples/tree/d289c1ba9e121b6e39362b200afaf942077fc9e8) · [Problem index](https://github.com/vjdad4m/maths/blob/ae9176f33ce495d45ce12312c7a3d6e54163d239/README.md) · [Axiom](https://github.com/SaridakisStamatisChristos/Axiom/tree/3d2a21e77bc9c8f24c03a043b861d919291c4dbf/research/autographforge) · [advayc](https://github.com/advayc/autographforge-counterexamples) · [Ragusa](https://github.com/carlok/ragusa/tree/706ec33e2676aefe59aec598318bedfa9a25df1e)

Global GitHub commit search returned four unrelated SHA-prefix matches for the hex ID, and issue and repository searches returned zero.
All 211 AutoGraphForge commit messages and 15 issues or pull requests returned by publisher-name searches were screened for the ID, its numbering conventions and both parameters.
Queries also used two-rainbow domination, singleton rainbow domination, maximum matching, cubic planar graphs, three odd branches, a subdivided tetrahedron, the pair of triangular prisms, and the values 20, 10 and 9.
Related hits concerned rainbow *total* domination with at least five colors or ordinary rainbow domination on generalized Petersen graphs. [Global commits](https://api.github.com/search/commits?q=f1c51f7c) · [Global issues](https://api.github.com/search/issues?q=f1c51f7c) · [Rainbow total domination result](https://github.com/FlareZ123/sniper/tree/711ee8f964d64e48db2dcf06d922d44e61c57c29/problems/rainbow-total-domination-ratio) · [Generalized Petersen results](https://github.com/LuminaBench/solved-conjectures/tree/52e56c6fde5206662ca7da1ffa610417be5c1fc1/solves/twisted-petersen-rainbow)

The literature search covered rainbow domination of generalized Petersen graphs, prism graphs, cylindrical graphs and edge subdivisions, including both coloring conventions.
The paper on $P(n,k)$ gives an upper bound of $n$ for ordinary two-rainbow domination, and its family has a perfect matching of size $n$ given by the rungs.
Witness-specific web searches included MathDB and Valency, and the public DataCite, Hexagon and Palomar registries returned no exact-ID record. [Prisms and generalized Petersen graphs](https://www.mdpi.com/2073-8994/13/5/809) · [Singleton rainbow domination of cylindrical graphs](https://doi.org/10.1007/s40314-025-03201-2) · [Rainbow domination subdivision numbers](https://www.vesnik.matf.bg.ac.rs/vol/mv15203.pdf) · [MathDB](https://mathdb.com/database) · [Valency](https://hub.valency.io/discover/search) · [DataCite](https://api.datacite.org/dois?query=f1c51f7c) · [Hexagon](https://hexagonmath.org/api/v1/works?q=f1c51f7c) · [Palomar](https://data.palomar-registry.org/api/v1/results?q=f1c51f7c)

The final prepublication check also covered two weaker catalog rows, `f1274ae7` and `76e308bf`, since the annihilation number and harmonic index both equal half the order in a cubic graph and a matching has size at most half the order.
GitHub searches for those identifiers, the alternative row numbers, and the two invariant names returned unrelated SHA prefixes and a dependency pull request.
An earlier 22-vertex hub construction uses three subdivisions of $K_{3,3}$ and is nonplanar.
The papers on regular graphs and generalized Petersen graphs cover other numbers of colors or graph families, and the known functigraph results concern graphs formed from two copies of a base graph. [Earlier hub construction](https://github.com/vjdad4m/maths/tree/ae9176f33ce495d45ce12312c7a3d6e54163d239/autographforge-cubic-odd-blocks) · [Regular graphs](https://arxiv.org/abs/1907.08430) · [Generalized Petersen graphs](https://arxiv.org/abs/2403.07538) · [Functigraphs](https://www.opuscula.agh.edu.pl/vol40/5/art/opuscula_math_4034.pdf)

## Expanded archive check on December 4, 2026

After finding a prior disproof of a different cubic inequality indexed solely by its row number, we repeated the check for this result.
The complete public snapshot of Adam Vajda's repository contained 19,070 paths.
We searched file names, Lean sources, research notes, data and scripts for the three rainbow identifiers, the raw and normalized row numbers, their header offsets, intervals containing those numbers, both invariants and the prism construction.
The 53 files mentioning two-rainbow domination included a 24-vertex lower-bound example containing an induced $K_{3,3}$, and a 22-vertex graph for a triameter inequality with a feasible two-color labeling of weight 10.
The earlier bridgeless 18-vertex graph for row 1151 admits a singleton labeling of weight at most its matching number 9.
The three-rainbow graph from row 791 is nonplanar. [Full snapshot](https://github.com/vjdad4m/maths/tree/ae9176f33ce495d45ce12312c7a3d6e54163d239) · [Rainbow bounds by order](https://github.com/vjdad4m/maths/blob/ae9176f33ce495d45ce12312c7a3d6e54163d239/autographforge-matching-min-degree/README-order-and-outer.md) · [Triameter example](https://github.com/vjdad4m/maths/tree/ae9176f33ce495d45ce12312c7a3d6e54163d239/autographforge-1782-1783) · [Row 1151](https://github.com/vjdad4m/maths/tree/ae9176f33ce495d45ce12312c7a3d6e54163d239/autographforge-1151) · [Row 791](https://github.com/vjdad4m/maths/tree/ae9176f33ce495d45ce12312c7a3d6e54163d239/autographforge-791)

We also searched a local index of 150,703 public archive records from 30 snapshots, including 34,043 files with indexed contents.
Fourteen additional repositories came from a live GitHub search across names, descriptions and READMEs for AutoGraphForge.
Two large repository listings in the wider index were truncated upstream.
These searches found no earlier public disproof. [Repository search](https://api.github.com/search/repositories?q=AutoGraphForge+in%3Aname%2Cdescription%2Creadme) · [Vexpaer archive](https://github.com/vexpaer/justsomepaper/tree/55453560e778c6568960acef784556c84131bf48) · [ProofRush archive](https://github.com/yoshi0703/ProofRush/tree/641ea49218eeb0ec865b9b8519f0a0d129d40c2a)
