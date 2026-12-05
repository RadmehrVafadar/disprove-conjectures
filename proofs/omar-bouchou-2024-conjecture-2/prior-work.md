# Prior-work search

The search was last repeated on 2026-12-05.
For the connected formulation in Omar and Bouchou's conclusion, **no prior public disproof found as of this date.**

## Source and scope

Conjecture 2 on page 2 lists minimum degree three, and the conclusion on page 5 explicitly states the conjecture for connected graphs.
For the unrestricted sentence, two disjoint copies of $K_4$ already give weight ten on eight vertices by the complete-graph value in Observation 1 and componentwise additivity.
In the same observation the authors give exact values for $K_p\circ K_1$ and $K_p\circ K_2$, whose minimum degrees are one and two, respectively.
Their proposed sharp connected cubic examples have weight $n+1$. [Omar and Bouchou, 2024](https://moad2024.sciencesconf.org/572492/document)

## Closest published results

- Mojdeh, Samadi, Shao and Yero's Theorem 12 determines the invariant of a corona $G\odot H$ when $\Delta(H)\le |V(H)|-2$.
  Our factor $H=K_3$ has $\Delta(H)=2>1$.
  Furthermore every factor in their theorem has two nonadjacent vertices.
  Label these vertices zero in every copy of $H$, every other vertex of that copy one, and every attachment vertex three.
  Each zero sees a three, each one sees a three, and the total weight equals the order of the corona, so this theorem's entire domain satisfies the proposed bound. [Preprint, Theorem 12](https://arxiv.org/pdf/1909.01775#page=12) · [Journal version](https://doi.org/10.1007/s41980-021-00606-7)
  An overline in the typeset sharpness example for Theorem 10 also matters here.
  Its factor is the edgeless graph $\overline{K_r}$, so every attached vertex has degree one. [Original typeset proof, page 8](https://arxiv.org/pdf/1909.01775#page=8)
- Ahangar, Chellali and Sheikholeslami treat complete graphs, complete bipartite graphs, paths, cycles, trees, general bounds and complexity.
  Their older question asks about $5n/4$.
  The witness here has weight $14<15=5n/4$. [Original article](https://doi.org/10.1016/j.amc.2019.124617)
- The exact outer-independent double Roman number of the torus $C_3\square C_k$ is $3k$, its order.
  Rao et al. treat trees and graphs in which the vertices of degree at least three form an independent set.
  The 2025 unicyclic and bicyclic results include graphs with leaves or degree-two vertices. [Torus theorem](https://doi.org/10.3390/math10183361) · [Rao et al.](https://doi.org/10.3389/fams.2020.559132) · [Unicyclic and bicyclic graphs](https://doi.org/10.61091/ars162-05)
- Further searches covered vertex-deletion stability, algorithms on split and bounded-treewidth graphs, the total variant, clique blocks, rooted products, bridges and cut vertices. [Stability](https://doi.org/10.61091/ars-160-04) · [Algorithmic results](https://doi.org/10.1142/S0129054124500059) · [Total variant](https://arxiv.org/abs/2402.07020)

## Public records

The literature search used the authors' names, title, conjecture number, minimum degree, $n+1$, the invariant name with and without hyphenation, $K_3\circ K_3$, clique coronas, three tetrahedra, and weights 13 and 14.
The search included Crossref, OpenAlex, citations of the original invariant paper, DataCite, indexed MathDB and Valency records, and the Hexagon and Palomar result registries. [Crossref](https://api.crossref.org/works?query.title=outer%20independent%20double%20Roman%20domination) · [OpenAlex citations](https://api.openalex.org/works?filter=cites%3AW2967176398) · [DataCite](https://api.datacite.org/dois?query=%22outer%20independent%20double%20Roman%22) · [MathDB](https://mathdb.com/database) · [Valency](https://hub.valency.io/discover/search) · [Hexagon](https://hexagonmath.org/api/v1/works?q=outer%20independent%20double%20Roman) · [Palomar](https://data.palomar-registry.org/api/v1/results?q=outer%20independent%20double%20Roman)

Native GitHub commit, issue and repository searches used the title, author names, invariant, minimum degree, notation, clique and corona terms, with a final search including the witness.
Among 36,616 SCOPE dated directories, two titles concerned this exact invariant.
One treats half-graphs with leaves.
The other treats bouquets of cliques sharing a single vertex and obtains $n+2-t$ for $t\ge2$ cliques, which satisfies the proposed bound.
The other GitHub issue found for this invariant treats a bound in terms of the number of cycles in a cactus. [SCOPE snapshot](https://github.com/SCOPE-Science/SCOPE2026/tree/213b68b61c092f4355816dd0f2f5120641e70332) · [Half-graph result](https://github.com/SCOPE-Science/SCOPE2026/commit/4f69804c26a6a10a36512f78b448e46f5a03b842) · [Clique-bouquet result](https://github.com/SCOPE-Science/SCOPE2026/commit/88af599888e9aab7ce6e2b9057d318914306714e) · [Cactus issue](https://github.com/the-omega-institute/trureturing/issues/13786) · [GitHub witness search](https://api.github.com/search/issues?q=%22double%20Roman%22%20%22K3%22%20%22corona%22%20in%3Atitle%2Cbody)
