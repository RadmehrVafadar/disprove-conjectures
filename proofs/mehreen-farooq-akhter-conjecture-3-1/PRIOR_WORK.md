# Prior-work check

The final native GitHub checks ran on 2026-12-05 at 13:16 UTC.
**No prior public disproof found as of this date.**

## Original statement and related literature

- Mehreen, Farooq and Akhter state Conjecture 3.1 on p. 349 of their 2018 paper.
  Their Lemma 3.1 supplies a four-part partition.
  Their exact three-part results concern other families whose faces have sizes four and six. [Original study](https://doi.org/10.3934/Math.2018.3.343)
- The 2019 paper of Akhter and Farooq proves ordinary metric dimension three using three individual landmarks.
  Those landmarks and their complement give four partition classes. [Metric dimension of fullerene graphs](https://www.ejgta.org/index.php/ejgta/article/download/420/pdf_97)
- OpenAlex listed 47 works citing the primary paper.
  Their titles and indexed abstracts were screened.
  The 2023 paper on generalized convex polytopes describes the two claims about (3,6)-fullerenes as conjectures, and treats other polytope families. [Citation index](https://api.openalex.org/works?filter=cites:W2883204534&per_page=100) · [Generalized convex polytopes](https://doi.org/10.1155/2023/4412591)
- The 2021 work on cycle-related graphs attributes a dimension-three result to Mehreen et al.
  The original result it cites treats the two (4,6)-fullerene families.
  Its own theorems concern kayak paddles, chorded cycles and chains of cycles. [Cycle-related graphs](https://doi.org/10.1155/2021/4046909)
- The 2019 paper on fibonacenes treats connected systems of hexagons.
  The 2024 paper giving three-part partitions for subgraphs of layered cycles requires successively longer cycles.
  In its Theorem 2.2 any cubic example would need a different edge into the penultimate cycle from each vertex of the larger final cycle, which the smaller penultimate cycle cannot provide.
  In Theorem 2.3 the vertex indexed (1,1) keeps two cycle edges and both edges to the next cycle. [Fibonacene graphs](https://download.garuda.kemdikbud.go.id/article.php?article=1644118&title=The+locating-chromatic+number+and+partition+dimension+of+fibonacene+graphs&val=14694) · [Layered cycle constructions](https://www.ijc.or.id/index.php/ijc/article/viewFile/216/164)
- Fault-tolerant resolving partitions require each vertex pair to differ in two coordinates.
  With three classes and graph diameter d, each class then has at most d vertices because a single other coordinate must distinguish every pair in that class.
  This witness has 48 vertices and diameter seven, above that total capacity of 21. [Fault-tolerant partition resolvability](https://doi.org/10.1080/10406638.2022.2156559)

## Witness and equivalent-formulation searches

Searches covered the title, DOI, the authors and both numbered conjectures, along with the terms `three-part resolving partition`, `partition dimension three`, `trihex`, `TH-fullerene`, `tetrahedral (3,6)-cage`, and `Goldberg tetrahedron`.
They included F₃[5], its order, its four triangular faces, and the corresponding counts of hexagons, along with the other sizes named in the conjecture.
Web searches included scholarly publications, MathDB, Hexagon, Valency and TheoremDB.
The cage literature supplied related graph constructions and chemical properties. [Tetrahedral cages](https://doi.org/10.1103/PhysRevB.65.115412) · [(3,6)-fullerene enumeration](https://combinatorialpress.com/ars-articles/volume-167/enumeration-formulas-for-3-6-fullerenes/)

The local public-archive index contained 254,157 records from 34 repositories at the time of the check.
Full texts and indexed paths were searched for the authors, graph family, and parameter names.
Native GitHub searches covered commits, issues and repositories, with `in:readme` on repositories.
Queries included the DOI, `"Mehreen" "fullerene"`, `"partition dimension" "fullerene"`, `"resolving partition" "fullerene"`, `"trihex" "resolving partition"`, and `"F3[5]" "fullerene"`.
The inspected fullerene matches in issue comments concerned the absence of a 22-vertex pentagon-hexagon fullerene and vibrational data, respectively. [Native commit search](https://github.com/search?q=%22partition+dimension%22+%22fullerene%22&type=commits) · [First matching comment](https://github.com/the-omega-institute/trureturing-requests/issues/1120#issuecomment-7409249616) · [Second matching comment](https://github.com/stream-project/WP4R/issues/36#issuecomment-1026825642)
