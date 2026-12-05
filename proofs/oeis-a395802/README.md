# A 23-cell shell around a 31-cell hole

Peter Exley's conjecture for OEIS A395802 gives an upper bound of 29 cells for a hole enclosed by a 23-cell shell in the trihexagonal tiling.
The shell below encloses 31 cells.

## Statement

Two tiles are adjacent when they share an edge.
A hole $H$ is a nonempty finite connected set of tiles.
Its shell $S$ must be connected, be disjoint from $H$, contain every neighbor of $H$ outside $H$, and leave the complement of $H\cup S$ connected.
Write $a(n)$ for the minimum shell size over holes of $n$ tiles.
Exley's June 6, 2026 conjecture says that the maximum hole size for a shell of $s$ tiles is $\lfloor(s^2+6)/18\rfloor$ for the proposed attainable sizes, which include every odd $s\ge15$. [OEIS A395802](https://oeis.org/A395802) · [Dated source](https://github.com/oeis/oeisdata/blob/69300b2bf22e51f574b763b527edd1b8f7a8fde7/seq/A395/A395802.seq)

## Construction and proof

Place a hexagonal tile at each vertex of a triangular lattice and a triangular tile in each elementary face.
A face tile shares an edge with the three hexagonal tiles at its vertices.
These are exactly the incidences of the trihexagonal tiling.

Draw a regular hexagon of side $r$ lattice edges, where $r\ge1$.
Take as $H$ all face tiles inside the hexagon and all hexagonal tiles at strictly interior vertices.
Take as $S$ all hexagonal tiles on the boundary, together with the exterior face tile on each boundary edge except one.

The interior vertices form a connected triangular-lattice patch, and adjacent interior vertices connect through an interior face tile.
Every interior face has an interior vertex because the boundary vertices induce a cycle of length $6r$ with no triangular face.
Thus $H$ is connected.
The only neighbors of $H$ outside it are boundary hexagonal tiles, all in $S$.
The $6r-1$ exterior faces link the $6r$ boundary vertices into a path, so $S$ is disjoint from $H$ and connected.

The lattice vertices strictly outside the hexagon form connected concentric rings joined by radial edges.
Every selected exterior face has just one exterior vertex, so two adjacent exterior vertices can still be joined through a free face tile.
Every free triangular tile touches an exterior vertex.
This proves the entire exterior is connected.

The hexagon contains $6r^2$ elementary faces, and its strictly interior vertices number $1+6(1+\cdots+(r-1))=3r(r-1)+1$.
Consequently $|H|=9r^2-3r+1$ and $|S|=12r-1$.
At $r=2$, this gives $|H|=31$ and $|S|=23$, while $\lfloor(23^2+6)/18\rfloor=29$.
The same family has $|S|/\sqrt{|H|}\to4$, excluding the proposed asymptotic equivalence $a(n)\sim\sqrt{18n}$ as well.

## Exact replay

In the explicit witness, `H` denotes a hexagonal tile at lattice coordinates $(i,j)$.
The triangular tile `U` at $(i,j)$ touches vertices $(i,j),(i+1,j),(i,j+1)$, and `D` touches $(i+1,j+1),(i+1,j),(i,j+1)$.
The checker reads the explicit cells and traverses their incidence graph independently of the counting proof. [Witness coordinates](witness.json) · [Checker](verify.py)

For the infinite-exterior check it encloses the witness strictly inside a rectangular lattice patch with an empty collar and verifies that all free tiles of the patch are connected.
Any outside lattice vertex reaches the collar by horizontal or vertical lattice edges through unoccupied faces, and each face outside the patch touches an outside vertex.

```sh
python proofs/oeis-a395802/verify.py
python -m unittest discover -s proofs/oeis-a395802 -v
ruff check proofs/oeis-a395802
ruff format --check proofs/oeis-a395802
```

## Prior-work check

On 2026-12-04, searches covered `A395802`, Peter Exley, the floor formula, trihexagonal and kagome shells, the triangular vertex-face incidence graph, and the terms `31-cell hole`, `23-cell shell`, `9r^2-3r+1` and `12r-1`.
Targeted searches also covered MathDB, Left to Solve, arXiv and MathOverflow.
The OEIS entry still presents the formula as a conjecture and tabulates holes through size 22.
The author's linked supporting repository returned HTTP 404, which limits the search of that source. [OEIS entry](https://oeis.org/A395802/internal) · [Author's linked repository](https://github.com/pexley-math/oeis-A395802)

Related polyform perimeter work treats triangular, square and hexagonal grids. [Vainsencher and Bruckstein, *On isoperimetrically optimal polyforms*](https://freddy.cs.technion.ac.il/wp-content/uploads/2017/12/On-isoperimetrically-optimal-polyforms.pdf)

No prior public disproof found as of 2026-12-04.
