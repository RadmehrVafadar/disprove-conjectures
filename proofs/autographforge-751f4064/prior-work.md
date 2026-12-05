# Prior-work search for 751f4064

**Earlier public disproof found on 2026-12-04.**
Adam Vajda published an 18-vertex cubic planar graph refuting normalized row 1151 on December 2, 2026.
The earlier repository indexes the proof in the directory `autographforge-1151` and identifies the inequality by its row number.
The original search missed this directory in the cited archive.
A replay of Vajda's edge list gives total domination number 6 and a maximal-matching histogram of 488 at size 7, 766 at size 8 and 24 at size 9.
Vajda's graph is bridgeless, while this repository's independently generated graph has two bridges.
His subsequent construction yields an unbounded gap. [December 2 disproof](https://github.com/vjdad4m/maths/commit/8dc5a722cbc27e7a838f6af83b71c742abf9f58b) · [Earlier certificate](https://github.com/vjdad4m/maths/blob/8dc5a722cbc27e7a838f6af83b71c742abf9f58b/autographforge-1151/certificate.json) · [Unbounded family](https://github.com/vjdad4m/maths/commit/9676739a1549c50f26c1be4a35677da8b3f79f32)

## Initial search record

Ján Pastorek's release lists `751f4064` as `proposed`, with `min_maximal_matching_number` on the left and `total_domination_number` on the right.
The statement is on physical line 1151 of the normalized list and 1206 of the raw list.
The author’s issues, pull requests, issue comments and cross-shard refutations were checked for the ID, both row numbers and equivalent notation. [Pinned normalized list](https://github.com/JanPastorek/AutoGraphForge/blob/4d1a8afc99447cacd2328cca20e47b6493e8dbc5/results/survivors_by_touch_normalised.txt#L1151) · [Release records](https://github.com/JanPastorek/AutoGraphForge/blob/4d1a8afc99447cacd2328cca20e47b6493e8dbc5/results/cegis_results.json) · [Refuted records](https://github.com/JanPastorek/AutoGraphForge/blob/4d1a8afc99447cacd2328cca20e47b6493e8dbc5/results/cegis_refuted.json) · [Issues](https://github.com/JanPastorek/AutoGraphForge/issues?q=is%3Aissue) · [Pull requests](https://github.com/JanPastorek/AutoGraphForge/pulls?q=is%3Apr)

The AIAYN candidate archive, Aarush Bathula’s 1,081 refuted statements, and the `vjdad4m/maths` index and proof trails were checked.
Of 288 distinct upstream archived witness encodings and 617 distinct original or reduced Bathula graphs, respectively six and 24 were cubic and planar.
Every one of these 30 entries satisfies the proposed inequality. [AIAYN archive](https://github.com/AIAYN-creator/graffiti-counterexamples/tree/d289c1ba9e121b6e39362b200afaf942077fc9e8) · [Bathula's results](https://github.com/aarushbathula/graph-refutations/blob/main/RESULTS.md) · [Problem index](https://github.com/vjdad4m/maths/blob/ae9176f33ce495d45ce12312c7a3d6e54163d239/README.md) · [Proof trails](https://github.com/vjdad4m/maths/blob/ae9176f33ce495d45ce12312c7a3d6e54163d239/PROOF-TRAILS.md)

Searches used *minimum maximal matching*, *edge domination*, *saturation number*, *total domination* and *efficient open domination* with *cubic planar*.
Bahadır proves upper bounds on total domination in terms of the minimum maximal matching.
Cames van Batenburg proves an upper bound on the minimum maximal matching as a function of order.
Baste and coauthors study ordinary domination versus edge domination. [Bahadır](https://arxiv.org/abs/1907.11590) · [Cames van Batenburg](https://doi.org/10.37236/9963) · [Baste and coauthors](https://arxiv.org/abs/1906.10420)

Witness-specific searches used “18 vertices”, “total domination 6”, “minimum maximal matching 7”, the two bridges, $K_{3,3}$ minus an edge, a subdivided $K_4$, and a subdivided triangular prism.
The ID and terminology were also searched in web-indexed MathDB, Valency and GitHub records.
The DataCite, Hexagon and Palomar public searches returned no exact-ID records. [MathDB](https://mathdb.com/database) · [Valency Hub](https://hub.valency.io/discover/search) · [DataCite](https://api.datacite.org/dois?query=751f4064) · [Hexagon](https://hexagonmath.org/api/v1/works?q=751f4064) · [Palomar](https://data.palomar-registry.org/api/v1/results?q=751f4064)

GitHub's global REST searches returned two unrelated commit-hash prefixes, one unrelated pull request and zero repositories for `751f4064`.
All 211 returned AutoGraphForge commit messages and all 15 publisher-name issues or pull requests were searched for the ID, physical lines 1151 and 1206, one-based data rows 1134 and 1200, zero-based indices 1133 and 1199, and both graph parameters.
Searches by the invariant names and the subdivided-prism construction also uncovered software APIs and a Wormald linear-forest problem.
The complete public Axiom, advayc and Ragusa archive snapshots were checked for the ID, row references and the proposed comparison. [Global commits](https://api.github.com/search/commits?q=AutoGraphForge) · [Global issues](https://api.github.com/search/issues?q=AutoGraphForge+in%3Atitle%2Cbody) · [Axiom archive](https://github.com/SaridakisStamatisChristos/Axiom/tree/3d2a21e77bc9c8f24c03a043b861d919291c4dbf/research/autographforge) · [advayc](https://github.com/advayc/autographforge-counterexamples) · [Ragusa](https://github.com/carlok/ragusa/tree/706ec33e2676aefe59aec598318bedfa9a25df1e) · [Wormald issue](https://github.com/FlareZ123/sniper/issues/15)
