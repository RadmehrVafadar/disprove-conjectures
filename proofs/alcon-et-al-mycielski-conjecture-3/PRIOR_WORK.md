# Prior-work search

No prior public disproof of Alcón, Gutierrez, Hernando, Mora and Pelayo's Mycielski Conjecture 3 was found as of 2026-12-05.

## Original statement and follow-up papers

The authors prove the universal upper bound $\chi_{NL}(\mu(G))\le\chi_{NL}(G)+1$ and equality for complete multipartite graphs.
Conjecture 3 proposes equality for every graph. [Original paper, §§6-7](https://arxiv.org/pdf/1806.11465#page=15) · [Published article](https://doi.org/10.1016/j.tcs.2019.01.039)

Mojdeh's 2022 follow-up treats the three conjectures individually, disproving Conjecture 2 about Cartesian products and proving Conjecture 3 for additional families.
Supraja's 2024 CALDAM abstract explicitly lists complete multipartite graphs, paths, cycles, fans, wheels and combs as established cases and describes the general Mycielski problem as open. [Mojdeh](https://doi.org/10.1016/j.tcs.2022.04.031) · [Supraja, abstract p. 13](https://events.iitbhilai.ac.in/caldam2024/pre-conf/yrfAbstract.pdf#page=18)

The citing literature includes sparse-graph extremal results, colorings of product graphs, and a 2025 disproof of a diameter bound from a different paper by Alcón et al.
The latter article states the diameter conjecture and its companion tree-degree conjecture on page 2.
Korivand et al. color edges and distinguish vertices by their distances to the resulting matchings. [Sparse graph results](https://arxiv.org/abs/2301.13557) · [Three products](https://doi.org/10.61091/jcmcc122-06) · [Diameter and tree-degree conjectures](https://doi.org/10.7151/dmgt.2572) · [Edge-locating colorings](https://doi.org/10.5614/ejgta.2024.12.1.6)

An earlier name for the same invariant is the *adjacency locating chromatic number* $\chi_{L2}$.
The locating chromatic number of the join with $K_1$ is also an equivalent formulation after adding one color.
Saputro's 2018 talk computes bounds for the metric locating chromatic number of Mycielskians, using full distances to color classes.
Both graphs in this witness have diameter three, beyond the diameter-two equivalence of metric locating and neighbor-locating colorings.
The public record of Susanti's 2017 thesis concerns that same metric invariant, and the university restricts access to the thesis chapters. [Adjacency locating colorings and joins](https://citeseerx.ist.psu.edu/document?doi=a0a73eb87c2edae4d8571f3308b63fcef3a66938&repid=rep1&type=pdf) · [Saputro's abstract](https://www.d.umn.edu/~dfroncek/MCCCC_2018/abstracts/Saputro.pdf) · [Susanti's thesis record](https://digilib.itb.ac.id/gdl/view_data/bilangan-kromatik-lokasi-graf-mycielski)

The 2013 paper *Neighborhood distinguishing coloring in graphs* also states a Mycielski equality.
Its Definition 2.1 distinguishes vertices by the **numbers** of neighbors in the individual color classes, whereas a neighbor-locating coloring compares which colors occur at least once for vertices of the same color. [Definitions 2.1-2.2 and Theorem 2.10](https://msp.org/iig/2013/13-1/iig-v13-n1-p07-s.pdf)

## Construction and archive searches

The literature searches used the authors, title, DOI, arXiv identifier `1806.11465`, `Conjecture 3`, `Mycielski`, `Mycielskian`, `shadow`, `neighbor-locating`, `neighbour locating`, `adjacency locating`, `L2-coloring`, and `locating chromatic number of the join`.
Witness-specific searches combined these with `seven vertices`, `five colors`, `triangle`, `K2,3`, `complete bipartite`, `one-vertex union`, and disjoint triangles.
The direct citation lists for the original paper and Mojdeh's follow-up were also checked. [Original citation index](https://api.openalex.org/works?filter=cites:W2810525732) · [Follow-up citation index](https://api.openalex.org/works?filter=cites:W4224992181)

Searches also covered indexed MathDB, ProbXiv and Valency pages and a local index of 34 public research repositories.
The SCOPE result on neighbor-locating colorings concerns crown graphs.
An archived Mycielski disproof concerns dominator colorings, with iterated complete graphs, paths and edgeless graphs as examples. [SCOPE crown-graph result](https://github.com/SCOPE-Science/SCOPE2026/tree/main/2026/11/22/optimal-neighbor-locating-and-locating-colorings-of-crown-graphs--b495bd2cf253) · [Lyu-Wang-Wang dominator-coloring disproof](https://github.com/s66lem/conjectures/tree/96d50a9922/results/lyu-wang-mycielskian-dominator) · [Public MathDB collection](https://probxiv.com/collections/mathdb)

At 06:39 UTC on 2026-12-05, GitHub's public commit, issue and repository searches each returned zero results for the full journal DOI, `"adjacency locating" Mycielski`, `Mycielski "neighbour locating"`, and `"Mycielski" "neighbor-locating" "triangle"`.
The repository searches included README text.
Broader searches for the arXiv identifier and Mojdeh's name yielded unrelated commits and bibliographic feeds. [GitHub commit search](https://github.com/search?q=%22neighbor-locating%22+Mycielski&type=commits) · [Issue search](https://github.com/search?q=%22adjacency+locating%22+Mycielski&type=issues) · [Repository README search](https://github.com/search?q=%22neighbor-locating%22+Mycielski+in%3Areadme&type=repositories)
