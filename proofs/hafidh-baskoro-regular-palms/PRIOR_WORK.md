# Prior-work search

No prior public disproof of either stated Hafidh-Baskoro regular-palm asymptotic was found as of 2026-12-05.

## Formulations and known constructions

Conjecture 5.1 in *On the locating chromatic number of trees* fixes the common arm length $k\ge4$ and lets the number of arms tend to infinity.
The manuscript version dated November 17, 2020 contains the conjecture, and the 2022 journal article states it on p. 388.
The original 2019 preprint studies olive trees, whose arm lengths increase from one to $n$. [Version 1](https://arxiv.org/pdf/1912.05775v1) · [Version 2, §5](https://arxiv.org/html/1912.05775v2#S5) · [Journal text](https://future-in-tech.net/17.1/R-Baskoro.pdf#page=12)

In the proof of Theorem 5.1 the authors assign a separate palette to every depth, obtaining the correct order of growth.
At depth four this construction with $p$ colors per palette uses $4p+1$ colors for $p^4$ arms.
Their exact Theorems 5.2 and 5.3 cover arm lengths at most three. [Proofs for regular palms](https://arxiv.org/html/1912.05775v2#S5)

Conjecture 1 in *Partition dimension of trees - palm approach* gives the same coefficient for resolving partitions when $k\ge2$.
Its Theorem 3.5 establishes the order of growth, and its sharp logarithmic result uses arm lengths that grow with the number of arms. [Theorems 3.2-3.5 and Conjecture 1](https://ejgta.org/index.php/ejgta/article/download/1785/pdf_305#page=4)

Amrullah et al. treat subdivisions of stars explicitly.
Their 2019 Theorem 3.5 computes the partition dimension for arms of length two.
For arbitrary lengths at least two, Theorem 3.6 gives the upper bound equal to the smallest $q$ with $q(q-1)+1\ge n$, of order $\sqrt n$.
These results agree with the length-two coefficient and leave the fourth-root coefficient at length four unresolved. [Subdivision of stars, Theorems 3.5-3.6](https://doi.org/10.1088/1742-6596/1280/2/022037) · [Amrullah's earlier subdivision thesis](https://digilib.itb.ac.id/gdl/view_data/dimensi-partisi-dari-graf-hasil-operasi-subdivisi)

Baskoro and Primaskun's locating-coloring algorithm bounds the number of colors on a spider by a function of order at least $\sqrt n$.
Hafidh, Primaskun and Baskoro give another square-root bound for these trees in Theorem 4.1 of their article on infinite trees.
The citation lists for the 2020 preprint and 2024 journal article also contain work on generalized Petersen, origami, daisy, Möbius ladder and burger graphs, and the Steiner radial number. [Tree coloring algorithm](https://doi.org/10.1016/j.tcs.2020.12.037) · [Theorem 4.1](https://www.ejgta.org/index.php/ejgta/article/download/2486/pdf_372#page=7) · [Preprint citation index](https://api.openalex.org/works?filter=cites:W3104409308) · [Journal citation index](https://api.openalex.org/works?filter=cites:W4405155292)

## Search terms and public archives

The searches covered the authors, both article titles, arXiv identifier `1912.05775`, DOI `10.5614/ejgta.2024.12.2.7`, and the two conjecture numbers.
Alternate formulations included `regular palm`, `balanced spider`, `starlike tree`, `uniformly subdivided star`, `star subdivision`, `four-edge arms`, `equal-length legs`, `resolving partition`, `metric chromatic number`, and the Indonesian terms `dimensi partisi`, `bilangan kromatik lokasi` and `subdivisi bintang`.
Construction-specific queries included two palettes, consecutive depths, ordered pairs, the fourth root, and the coefficient two.

Indexed MathDB and Valency pages and a 34-repository local research index were searched.
A public proof resolves another conjecture of Hafidh and coauthors about bounded-degree **infinite** trees and a pruning condition.
It uses an infinite subdivided binary tree. [Infinite-tree proof archive](https://github.com/s66lem/conjectures/tree/96d50a9922/results/hafidh-infinite-tree-locating-chromatic) · [MathDB collection](https://probxiv.com/collections/mathdb)

The final construction-specific GitHub check on 2026-12-05 at 06:50 UTC returned zero commits, issues or repositories for `"regular palm" "locating" "four"`, `"subdivided star" "locating" "palette"`, and `"balanced spider" "partition dimension"`.
The repository searches included README text.
The queries for the two publication identifiers also returned zero in all three indexes.
The author-pair README search found the separately referenced infinite-tree result. [Commit index](https://github.com/search?q=%22regular+palm%22+%22locating%22+%22four%22&type=commits) · [Issue index](https://github.com/search?q=%22balanced+spider%22+%22partition+dimension%22&type=issues) · [README index](https://github.com/search?q=Hafidh+Baskoro+in%3Areadme&type=repositories)
