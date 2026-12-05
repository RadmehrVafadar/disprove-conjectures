# Three blocks can destroy total unimodularity

Yiyuan Pan asked whether total unimodularity of the two-block matrix in a planning model forces total unimodularity at every horizon.
The example below satisfies the entry constraints and the two-block premise.
Its three-block matrix has a minor of determinant $-2$. [Original question, April 5, 2026](https://or.stackexchange.com/q/13545) · [Mathematics crosspost](https://math.stackexchange.com/q/5131710)

The one-page paper contains a signed-incidence proof for the two-block matrix and the two nonzero terms of the three-block determinant. [Paper](paper.pdf) · [LaTeX](paper.tex)
The Lean theorem verifies the admissible triples, every two-block square minor, and the specified determinant at three blocks. [Lean proof](Proof.lean)

## Statement and witness

A matrix is totally unimodular (TU) if every square minor has determinant in $\{-1,0,1\}$.
For positive integers $p,c$, take three $p\times c$ matrices $E,P_1,P_2$ such that every entry triple $(E_{ij},(P_1)_{ij},(P_2)_{ij})$ belongs to

$$
\{(0,0,0),(0,1,0),(0,0,1),(1,0,0),(1,0,1),(-1,0,0),(-1,1,0)\}.
$$

The Operations Research question specifies this list explicitly.
Let

$$
F=\begin{bmatrix}
-I_p&-E\\
-I_p&P_1\\
I_p&P_2\\
0&\mathbf{1}_c^\top
\end{bmatrix},\qquad
G=\begin{bmatrix}
I_p&0\\
0&0\\
0&0\\
0&0
\end{bmatrix}.
$$

For each positive integer $T$, the matrix $A_T$ has $T$ copies of $F$ on its block diagonal, $G$ immediately above that diagonal, and zeros elsewhere.
Pan conjectured that $A_2$ TU implies $A_T$ TU for every $T\ge1$. [Entry constraints and conjecture](https://or.stackexchange.com/q/13545)

Set $p=3$, $c=2$ and take

$$
E=\begin{bmatrix}0&1\\0&-1\\1&0\end{bmatrix},
\qquad P_1=P_2=0_{3\times2}.
$$

The only triples used are $(0,0,0)$, $(1,0,0)$ and $(-1,0,0)$, all admissible.

## The two-block matrix

Delete the twelve rows supplied by the second and third row blocks of $F$ in $A_2$.
Each deleted row has one nonzero entry, equal to $1$ or $-1$.
In the remaining eight rows, the first three columns also have only one nonzero entry each and may be deleted.
Deleting a row or column of this kind preserves the TU test, since any minor using it either vanishes or expands to a smaller minor up to sign.

The resulting matrix in the original row and column order is

$$
\begin{bmatrix}
0&-1&1&0&0&0&0\\
0&1&0&1&0&0&0\\
-1&0&0&0&1&0&0\\
1&1&0&0&0&0&0\\
0&0&-1&0&0&0&-1\\
0&0&0&-1&0&0&1\\
0&0&0&0&-1&-1&0\\
0&0&0&0&0&1&1
\end{bmatrix}.
$$

Multiply its seven columns by $(-1,1,1,-1,-1,1,-1)$, respectively.
Every row now has one $1$ and one $-1$.
For a square submatrix, expand along a row with at most one nonzero entry whenever possible.
If every row has both nonzeros, its row sums vanish and its determinant is zero.
Induction proves that every square minor is $0$ or $\pm1$.
Column sign changes preserve absolute determinants, proving $A_2$ is TU.

## The three-block matrix

In $A_3$, select the following one-based indices in increasing order.

| | Indices |
| --- | --- |
| Rows | 2, 3, 10, 11, 12, 13, 21, 23, 30 |
| Columns | 4, 5, 7, 8, 10, 11, 13, 14, 15 |

The resulting minor is

$$
\begin{bmatrix}
0&1&1&0&0&0&0&0&0\\
-1&0&0&1&0&0&0&0&0\\
1&1&0&0&0&0&0&0&0\\
0&0&0&0&-1&1&0&0&0\\
0&0&-1&0&1&0&0&0&0\\
0&0&0&-1&0&0&1&0&0\\
0&0&0&0&0&-1&0&0&-1\\
0&0&0&0&0&0&-1&-1&0\\
0&0&0&0&0&0&0&1&1
\end{bmatrix}.
$$

Choosing either nonzero in the first row forces each subsequent column choice around the single cycle of nonzero positions.
The two possible column permutations are $(2,4,1,5,3,7,6,8,9)$ and $(3,1,2,6,5,4,9,7,8)$.
Both permutations are odd and both products of selected entries equal $1$.
The determinant is therefore $-2$, which disproves the conjecture.

## Exact replay

Run the following commands from the repository root.

```text
python proofs/mse-5131710/verify.py proofs/mse-5131710/witness.json
python -m unittest discover -s proofs/mse-5131710 -v
ruff check proofs/mse-5131710
ruff format --check proofs/mse-5131710
```

The checker constructs both matrices from the entries, verifies all 6,434 nonempty square minors of the reduced two-block matrix with fraction-free integer elimination, and computes the specified three-block determinant.
The tests independently compute the latter determinant by the permutation formula.
An independent cofactor enumeration retained all ten columns after deleting the twelve unit rows.
Its 43,758 square minors, including the empty minor, comprised 38,713 zeros, 2,523 ones, and 2,522 negative ones.
They also cover an instance with $p=c=1$ and all three input matrices zero, where every horizon consists of path-incidence columns and unit rows and columns.
The remaining controls cover a forbidden entry triple, a failed two-block premise, and invalid indices.

## Prior work

No prior public disproof found as of 2026-12-05.

- The author's April 5 methodological question gives an abstract block form and identifies robot planning as its source.
  The two subsequent posts give the conjecture and the seven entry types.
  The three threads showed zero answers, with four comments on the methodological question and one crossposting comment on each formulation. [Earlier question](https://math.stackexchange.com/q/5131608) · [Operations Research revisions](https://or.stackexchange.com/posts/13545/revisions) · [Mathematics revisions](https://math.stackexchange.com/posts/5131710/revisions)
- Sabrina Bruckmeier studies a related persistence question for matrices of time-expanded flow graphs in her 2025 thesis, Section 4.2.
  Her proof uses graph incidence matrices up to row and column sign changes and a model-dependent horizon bound.
  The second action column of the witness here has three nonzero entries per diagonal block.
  The thesis section gives no instance of Pan's constrained two-block implication failing. [Thesis, Section 4.2](https://doi.org/10.3929/ethz-c-000791344)
- Rafael Colares's 2019 determinant obstruction concerns consecutive-ones diagonal blocks coupled by a single global block row of identities.
  Pan couples each pair of consecutive stages with the prescribed superdiagonal block. [Colares's matrix and minor](https://math.stackexchange.com/questions/2823859/is-this-block-matrix-totally-unimodular)
- Searches covered the three post identifiers, Pan's name, “block upper bidiagonal”, “two-block total unimodularity”, the three-block determinant obstruction with $p=3,c=2$, and related time-expanded networks, multistage integer programming, robot planning and signed graph incidence formulations.
  They included GitHub issues, commits and repository READMEs, 34 indexed public mathematics archives, Hexagon, Palomar, Valency and web-indexed MathDB results. [GitHub issue search](https://github.com/search?q=%22block+upper+bidiagonal%22+%22unimodular%22&type=issues) · [Hexagon](https://hexagonmath.org/api/v1/works?q=block%20upper%20bidiagonal) · [Palomar](https://data.palomar-registry.org/api/v1/results?q=Yiyuan%20Pan) · [Valency via DataCite](https://api.datacite.org/dois?prefix=10.83295&query=5131710)
