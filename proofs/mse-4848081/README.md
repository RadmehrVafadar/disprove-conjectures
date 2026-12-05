# Two interior critical points for dawo's objective

On January 20, 2024, dawo conjectured that for $C>0$ the following objective has only one critical point in $[0,1]^n$, with an empty product equal to one.
The author motivates this second conjecture by considering the solutions to the first-order conditions. [Original question, item 2](https://math.stackexchange.com/questions/4848081/sublinear-growth-of-an-optimal-value)

$$
F(p_1,\ldots,p_n)=Cp_1+\sum_{j=1}^n\sqrt{1-p_j}\prod_{l=j+1}^n p_l.
$$

Take $n=2$ and $C=840/2197$.
The two interior points below have zero gradient for $F(p,q)=Cp+q\sqrt{1-p}+\sqrt{1-q}$.

| $p$ | $q$ | $a=\sqrt{1-p}$ | $b=\sqrt{1-q}$ |
| --- | --- | --- | --- |
| $87/256$ | $105/169$ | $13/16$ | $8/13$ |
| $27/196$ | $120/169$ | $13/14$ | $7/13$ |

Indeed, $F_p=C-q/(2a)$ and $F_q=a-1/(2b)$.
Both rows satisfy $q=2Ca$ and $2ab=1$.
The rational coordinates lie strictly between zero and one, and the first coordinates are distinct.

The substitution $(p,q)=(1-a^2,1-b^2)$ independently recovers all stationary points in the open square.
The transformed function is $C(1-a^2)+(1-b^2)a+b$.
Its two first derivatives vanish exactly when $b=1/(2a)$ and $8Ca^3-4a^2+1=0$.
After multiplying the cubic by $2197$, it factors as $(16a-13)(14a-13)(30a+13)$, yielding precisely the two positive roots in the table.

At a stationary point the determinant of the Hessian of $F$ is $(4a^2-3)/(8a^2)$ and $F_{pp}=-q/(4a^3)<0$.
The first point is a saddle and the second is a strict local maximum.
The point $(1,0)$ is a second strict local maximum on the closed square, since $p>3/4$ gives $q\sqrt{1-p}+\sqrt{1-q}\le q\sqrt{1-p}+1-q/2\le1$, with strict inequality if $q>0$.

## Replay

Run from the repository root using Python 3.

```sh
python -B proofs/mse-4848081/verify.py
python -B -m unittest discover -s proofs/mse-4848081 -v
```

The checker evaluates the original gradient with rational arithmetic at each supplied point.
The tests independently multiply the three linear factors, recover both points in the square-root coordinates and check the Hessian signs.
A one-variable control has exactly one critical point, and additional controls cover an invalid constant, invalid coordinates, duplicate points and a three-variable gradient. [Witness](witness.json) · [Paper](paper.pdf) · [LaTeX source](paper.tex)

## Prior-work search

**No prior public disproof found as of December 5, 2026.**
The original thread had zero answers, and its sole public comment asked about the origin of the problem.
The author's subsequent question concerns the asymptotic growth of the scalar recurrence $C_{n+1}=C_n+1/(4C_n)$, whose growth rate appears in a January 2024 answer. [Original question](https://math.stackexchange.com/questions/4848081/sublinear-growth-of-an-optimal-value) · [Subsequent question and answers](https://math.stackexchange.com/questions/4850456/aproximating-difference-equation-by-differential-equation)

Searches used the source identifier, author's name and post title, the square-root product objective, the two-variable stationarity equations, the cubic, the constant $840/2197$ and the rational coordinates in the table.
The search covered mathematical literature, MathOverflow, MathDB, Valency, Qunxing Math and public conjecture repositories.
The exact title returned zero matches in GitHub repository readmes, commits and issues or pull requests. [Readmes](https://github.com/search?q=%22Sublinear+growth+of+an+optimal+value%22+in%3Areadme&type=repositories) · [Commits](https://github.com/search?q=%22Sublinear+growth+of+an+optimal+value%22&type=commits) · [Issues and pull requests](https://github.com/search?q=%22Sublinear+growth+of+an+optimal+value%22&type=issues)
