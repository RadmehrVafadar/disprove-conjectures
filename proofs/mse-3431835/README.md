# A correlation ellipsoid that exceeds the sphere in every orthant

In dimension four, one positive definite matrix with unit diagonal gives a counterexample in each of the 16 orthants, even when every coordinate must have absolute value at least one.
Dimension four is the first failure with that coordinate requirement. [Original conjecture, November 12, 2019](https://math.stackexchange.com/q/3431835)

## Statement

The conjecture asks whether every real positive definite $n\times n$ matrix $A$ with diagonal entries 1 admits an orthant $Q$ such that $x^{\mathsf T}Ax=n^2$ implies $\lVert x\rVert_2^2\le n^2$ for the indicated points in $Q$.
The post first writes $x\in Q\setminus(-1,1)^n$ and then specifies $|x_i|\ge1$ for every coordinate.
The four-dimensional construction below produces $|x_i|>1$ for every coordinate and so meets both descriptions.
The minimality argument uses the every-coordinate formulation. [Source and revision history](https://math.stackexchange.com/posts/3431835/revisions)

## Counterexample

Take

$$
A=\frac13
\begin{bmatrix}
3&-1&-1&0\\
-1&3&-1&0\\
-1&-1&3&0\\
0&0&0&3
\end{bmatrix}.
$$

The leading $3\times3$ block of $3A$ equals $4I_3-J_3$, where $J_3$ is the all-ones matrix.
Its eigenvalues are $1,4,4$, so $A$ is positive definite and has unit diagonal.

Fix any of the 16 orthants.
Two of its first three signs agree.
Give those two coordinates magnitudes 3 and 2, and give each remaining coordinate magnitude 1, preserving all four signs.
The resulting integer vector $v$ satisfies $\lVert v\rVert_2^2=15$ and

$$
v_1v_2+v_1v_3+v_2v_3\ge 6-3-2=1.
$$

Thus

$$
0<v^{\mathsf T}Av
=15-\frac23(v_1v_2+v_1v_3+v_2v_3)
\le\frac{43}{3}<15<16.
$$

Set $x=4v/\sqrt{v^{\mathsf T}Av}$.
It has $x^{\mathsf T}Ax=16$, lies strictly inside the chosen orthant, and satisfies $|x_i|>1$ for all $i$.
But $\lVert x\rVert_2^2=16\cdot15/(v^{\mathsf T}Av)>16$.

There are also rational points in all 16 orthants.
Keeping the prescribed signs, give the agreeing pair and the third coordinate magnitudes $72/23$, $48/23$, and $24/23$, respectively.
Set the fourth magnitude to $68/23$ when all three signs agree and $28/23$ otherwise.
For the two cases, $23^2 x^{\mathsf T}Ax=8464=16\cdot23^2$, while $23^2\lVert x\rVert^2$ is respectively $12688$ or $8848$.
The least coordinate magnitude is $24/23$.

The construction also works in every dimension $n>4$ by adjoining an identity block to $A$ and using magnitude 1 in each additional coordinate.
Then $\lVert v\rVert^2=n+11<n^2$ and $0<v^{\mathsf T}Av<\lVert v\rVert^2$.
Scaling by $n/\sqrt{v^{\mathsf T}Av}$ has the same effect.

## Why four is minimal with every coordinate constrained

In dimensions one and two, choose coordinate signs that make every off-diagonal term in the quadratic form nonnegative.
The same argument works in dimension three whenever the three off-diagonal entries can all be made nonnegative by sign changes.
This includes any case with a zero off-diagonal entry.

Otherwise all three entries are nonzero and their product is negative.
Choose signs making the two entries of larger absolute value positive.
The remaining entry has value $-m$ with $0<m<1$, since the corresponding two-by-two principal minor is positive.
Write $a,b$ for the absolute coordinates at the ends of the negative entry and $c$ for the third, with $a,b,c\ge1$.
In this orthant put $d=c(a+b)-ab$.
Then

$$
x^{\mathsf T}Ax\ge a^2+b^2+c^2+2m d.
$$

If $d\ge0$, the quadratic form is at least $\lVert x\rVert^2$.
If $d<0$, then $(a+b)^2\ge 4ab>4c(a+b)$, so $a+b>4c$.
Using $m<1$ gives

$$
x^{\mathsf T}Ax>
a^2+b^2+c^2+2d=(a-b)^2+c^2+2c(a+b)>9c^2\ge9.
$$

Only the first case can occur on the specified ellipsoid $x^{\mathsf T}Ax=9$.
This proves the claimed minimality.

## Exact replay

From the repository root, run

```text
python proofs/mse-3431835/verify.py proofs/mse-3431835/witness.json
python -m unittest discover -s proofs/mse-3431835 -v
ruff check proofs/mse-3431835
ruff format --check proofs/mse-3431835
```

The verifier checks symmetry, unit diagonal and positive definiteness by exact rational Schur complements.
It then checks the squared inequalities using integer arithmetic on permuted ray magnitudes for every sign pattern.
The independent test uses $3A=(4I_3-J_3)\oplus(3)$ and finds exactly the values $23$ and $43$ for $3v^{\mathsf T}Av$ in the proof's 16 choices.
The controls include the identity matrix, an indefinite matrix, and a matrix with a non-unit diagonal.

## Prior work

The [Lean proof](Proof.lean) verifies positive definiteness and the point in every orthant over any linearly ordered field.
The [paper](paper.pdf) also proves minimality of the dimension under the every-coordinate interpretation. [LaTeX source](paper.tex)

### Literature and archive searches

No prior public disproof found as of 2026-12-05 for the conjecture with the every-coordinate requirement.

- The post, two original comments, revision history, answers and linked questions were checked.
  The author is displayed as `user247435`.
  One comment names Leung, Li and Rakesh's 2008 paper as motivation.
  The question had zero answers and zero linked questions. [Comments](https://api.stackexchange.com/2.3/questions/3431835/comments?site=math&filter=withbody) · [Answers](https://api.stackexchange.com/2.3/questions/3431835/answers?site=math) · [Linked questions](https://api.stackexchange.com/2.3/questions/3431835/linked?site=math)
- Conjecture 4 of the cited paper concerns the product of the squared coordinates of a solution to $Ay=y^{-1}$, with coordinatewise inversion.
  Its Proposition 3 characterizes such solutions in orthants by a product optimization on a normalized ellipsoid.
  The present result concerns the separate Euclidean-norm conjecture posed in 2019. [Leung, Li and Rakesh](https://doi.org/10.1016/j.jfa.2008.06.011)
- Signed-graph balance describes the sign-switching obstruction from a triangle of negative entries.
  The bounds on coordinate magnitudes and the ellipsoid normalization also enter the proof above.
  Related polarization counterexamples by Matolcsi and Muñoz and by Pinasco concern products of projections along normalized signed sums. [Zaslavsky on signed matrices](https://people.math.binghamton.edu/zaslav/Tpapers/mtso.pdf) · [Matolcsi and Muñoz](https://arxiv.org/abs/math/0612017) · [Pinasco](https://arxiv.org/abs/2608.31101)
- Ambrus's results on Euclidean norm and coordinate products concern inverse eigenvectors, which obey additional coordinatewise equations.
  The post asks for an upper bound at every eligible point of an entire orthant of the ellipsoid. [Ambrus, 2026](https://arxiv.org/abs/2607.26048)
- Searches used the question identifier, title, author handle, alternative descriptions using correlation matrices, copositivity, ellipsoid containment, signed triangles and inverse eigenvectors, and the four-dimensional block and ray magnitudes $(3,2,1,1)$.
  They included GitHub issues, commits and repository READMEs, a full-text and path index of 34 public mathematics archives, Hexagon, Palomar, Valency and web-indexed MathDB records. [GitHub issue search](https://github.com/search?q=%22conjecture+on+a+family+of+ellipsoids%22&type=issues) · [Hexagon](https://hexagonmath.org/api/v1/works?q=ellipsoid%20orthant) · [Palomar](https://data.palomar-registry.org/api/v1/results?q=ellipsoid%20orthant) · [Valency via DataCite](https://api.datacite.org/dois?prefix=10.83295&query=3431835)
