# A seven-cycle for the Singapore recurrence

The 2023 Singapore H2 Further Mathematics examination, Paper 1, question 2(b), gives as a premise that every positive pair $u_1,u_2$ in the recurrence below has convergent odd and even subsequences.
KHOOS posed the same assertion as a conjecture on February 14, 2024. [Examination question and worked solution, p. 2](https://document.grail.moe/5bf07b41fb944e1d91d7559edc2712c0.pdf#page=2) · [Mathematics Stack Exchange 4862581](https://math.stackexchange.com/q/4862581)

$$
u_{n+2}=\frac{u_{n+1}}{u_n}+\left(\frac{u_n}{u_{n+1}}\right)^2,\qquad n\ge1.
$$

## Witness

There is a unique seven-tuple satisfying the cyclic recurrence in the box $x_i=c_i(1+t_i)$, $|t_i|\le10^{-6}$, with these rational centers in cyclic order.

~~~text
37.033801557   2.377270228   242.747265808   102.111863821
 6.072054055 282.860599950    46.584466392
~~~

Take $u_1=x_0$ and $u_2=x_1$ from this exact tuple.
The first two coordinate intervals are disjoint and strictly positive.
Under the recurrence these initial values repeat with period seven.
Each parity subsequence visits both distinct values infinitely often because adding two permutes the seven residue classes.

## Proof of existence

Use indices modulo seven, set $r=10^{-6}$, and write $y_i=1+t_i$, where $\|t\|_\infty\le r$.
Set $A_i=c_{i+1}/(c_ic_{i+2})$ and $B_i=c_i^2/(c_{i+1}^2c_{i+2})$.
After multiplying through by the positive denominator, the cyclic recurrence is equivalent to $P(t)=0$ for

$$
P_i(t)=y_i y_{i+1}^2 y_{i+2}-A_i y_{i+1}^3-B_i y_i^3.
$$

In row $i$ of the derivative matrix $J=DP(0)$, the entries at $i,i+1,i+2$ are $1-3B_i,\ 2-3A_i,\ 1$ and all others are zero.
Exact rational row reduction gives the following strict upper bounds, in row order, on the absolute row sums of $J^{-1}$.

| Row | 0 | 1 | 2 | 3 | 4 | 5 | 6 |
|---|---|---|---|---|---|---|---|
| Upper bound | 47 | 11 | 73 | 62 | 22 | 80 | 57 |

Direct substitution gives $\|P(0)\|_\infty<2\cdot10^{-10}$.
For a product of $d$ factors of the form $1+t_j$, the sum of the absolute second partial derivatives on the box is at most $d(d-1)(1+r)^{d-2}$, by differentiating ordered pairs of factors.
Consequently, for each component $P_i$ this sum is at most $12(1+r)^2+6(1+r)(A_i+B_i)<19$.
Integration on the line segment from $0$ to $t$ gives $\|DP(t)-J\|_\infty\le19r$ for the maximum absolute row-sum norm.

The map $N(t)=t-J^{-1}P(t)$ has Lipschitz constant at most $80\cdot19r<0.002$ on the closed cube.
It maps the cube into itself because $\|N(t)\|_\infty<80(2\cdot10^{-10})+0.002r<r$.
The contraction mapping theorem gives a unique fixed point there.
Invertibility of $J$ makes this fixed point the unique zero of $P$ in the cube.

## Replay

From the repository root, run the checker and tests with standard Python.

~~~sh
python -B proofs/mse-4862581/verify.py
python -B -m unittest discover -s proofs/mse-4862581
~~~

The checker calculates the inverse, residual and derivative bounds with exact fractions.
The tests independently enclose the two coordinates of $T^7(x,y)-(x,y)$, where $T(x,y)=(y,y/x+(x/y)^2)$.
They subdivide each side of a rectangle centered at $(37.033801557372960,2.377270228177647)$ with half-widths $(58\cdot10^{-6},10^{-6})$ into 1,024 segments and round outward on a $10^{-24}$ grid.
On each lower face the corresponding residual exceeds $3\cdot10^{-7}$, and on each upper face it is below $-3\cdot10^{-7}$.
The two-dimensional intermediate value theorem (Poincaré-Miranda) therefore also gives a nonconstant seven-cycle.
The tests include the fixed point $2$, the rational two-cycle $(9/4,9/2)$, an uncertified positive box and nonpositive initial data. [Paper](paper.pdf) · [LaTeX source](paper.tex)

## Prior-work search

**No prior public disproof found as of December 5, 2026.**
The same-day question and comment records showed zero answers and five comments.
Two comments discuss a necessary relation between possible limits and a possible fixed-point approach.
The final API request was rate-limited, so the pre-publication review used those saved records along with fresh searches for the examination, recurrence and cycle. [Question and public comments](https://math.stackexchange.com/questions/4862581/prove-that-odd-and-even-subsequences-are-convergent)
The examination solution derives $p^3+q^3=p^2q^2$ under the assumed existence of the limits, and gives the constant solution.
The MSE question had no answers; Jonathan Beer recorded the same necessary relation and Bruno B suggested examining the two-step map near its fixed points. [Examination and solution](https://grail.moe/library/26840/2023-a-level-h2-fm-solutions) · [Question and comments](https://math.stackexchange.com/q/4862581)
The contemporary Singapore exam discussion identifies a correction to the complex-number condition in question 8(b) and contains no disproof of the recurrence premise in question 2(b). [Exam discussion](https://www.reddit.com/r/SGExams/comments/17xbd6e/a_levels_964901_further_mathematics_megathread/)

Searches used the examination year, subject 9649/01, question 2(b), examiner corrections, KHOOS, the MSE identifier and title, the reported numerical limits, the ratio-plus-inverse-square and sum-of-cubes forms, and the seven-cycle and its coordinates.
The search covered mathematical literature, Singapore examination discussions, MathOverflow, MathDB, Valency, public conjecture archives and GitHub.
Abdelrahman, Chatzarakis, Li and Moaaz studied a class including degree-zero recurrences and gave conditions on period-two solutions. [Related paper](https://doi.org/10.1186/s13662-018-1880-8)
GitHub returned no exact-title matches in repository readmes, commits or issues and pull requests. [Readmes](https://github.com/search?q=%22Prove+that+odd+and+even+subsequences+are+convergent%22+in%3Areadme&type=repositories) · [Commits](https://github.com/search?q=%22Prove+that+odd+and+even+subsequences+are+convergent%22&type=commits) · [Issues and pull requests](https://github.com/search?q=%22Prove+that+odd+and+even+subsequences+are+convergent%22&type=issues)
