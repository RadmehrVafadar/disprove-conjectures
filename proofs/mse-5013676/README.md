# An interior maximum for Sottocornola's function

Nicola Sottocornola asked whether the following function always attains its maximum on the boundary of $[0,1]^2$ whenever $f\colon[0,1]\to\mathbb R$ is differentiable, non-increasing, and satisfies $f(0)=1$ and $f(1)=0$.
The author clarified that a strictly decreasing example also falls within the question. [Original statement and clarification, December 20, 2024](https://math.stackexchange.com/questions/5013676/max-of-a-2-variable-function-on-a-compact-set)

$$
G(x,y)=(f(x)-xf'(x))(f(y)-yf'(y))-2xy f'(x)f'(y).
$$

## Counterexample

Put $r=1/5$ and take

$$
f(x)=
\begin{cases}
1-\dfrac{25}{9}x^2,&0\le x\le r,\\
\dfrac{10}{9}(1-x),&r\le x\le1.
\end{cases}
$$

The two pieces have the same value $8/9$ and derivative $-10/9$ at $r$.
Each decreases strictly, and $f(0)=1$, $f(1)=0$.
Thus $f$ is continuously differentiable, including the one-sided endpoint derivatives, and meets every hypothesis.

Let $h(x)=-xf'(x)\ge0$ and $A(x)=f(x)+h(x)$.
Then $G(x,y)=A(x)A(y)-2h(x)h(y)$.
On $[0,r]$ we have $A(x)=1+25x^2/9$, and on $[r,1]$ we have $A(x)=10/9$.
On the side $x=0$ this gives $G(0,y)=A(y)\le10/9$, with equality at $y=r$.
On the opposite side $G(1,y)=(10/9)(f(y)-h(y))\le10/9$ because $f(y)\le1$ and $h(y)\ge0$.
Symmetry gives the same bound on the other two sides.

At the interior point $(r,r)$, we have $A(r)=10/9$ and $h(r)=2/9$.
Hence

$$
G(r,r)=\left(\frac{10}{9}\right)^2-2\left(\frac{2}{9}\right)^2
=\frac{92}{81}>\frac{90}{81}=\max_{\partial[0,1]^2}G.
$$

In fact $(r,r)$ is the unique maximizer.
For fixed $y$, the expression is affine in $x^2$ on $[0,r]$ and affine in $x$ on $[r,1]$.
The same holds in the other variable.
On each of the four resulting rectangles, interpolation in the two coordinates expresses every value as a convex combination of the four corner values.
Among the nine distinct corners only $(r,r)$ is interior, and its value exceeds every other corner value. [One-page paper](paper.pdf) · [LaTeX source](paper.tex)

## Replay

From the repository root, run the exact checker and tests.
The [Lean proof](Proof.lean) derives both pieces of the derivative, proves strict decrease on the interval, and bounds every boundary value below the interior witness.

~~~sh
python -B proofs/mse-5013676/verify.py
python -B -m unittest discover -s proofs/mse-5013676
~~~

The checker validates the coefficients, continuity, matching derivatives and all nine corner values with rational arithmetic.
An independent calculation uses an arbitrary breakpoint $0<r<1$.
Matching values and derivatives gives $f(x)=1-x^2/[r(2-r)]$ to the left and $f(x)=2(1-x)/(2-r)$ to the right.
The difference between the interior knot value and the boundary maximum simplifies to $2r(1-4r)/(2-r)^2$.
The tests include $r=1/2$ where the boundary wins, $r=1/4$ where it ties, and discontinuous or nondifferentiable input.

## Prior-work search

**No prior public disproof found as of December 5, 2026.**
The original question showed no answers, and its comments addressed the meaning of decreasing.
Searches used the identifier, exact title, author's name, derivative formula, its tangent-intercept form, the quadratic-to-linear construction, and the specific values $1/5$, $10/9$ and $92/81$.
The search covered the mathematical literature, MathOverflow, MathDB, Valency, Left to Solve and public conjecture archives. [Question and comments](https://math.stackexchange.com/q/5013676)

The curve $1-f$ is a scaled Huber loss with threshold $1/5$.
Huber's earlier publication introduces this shape for robust estimation of location. [Huber (1964)](https://doi.org/10.1214/aoms/1177703732)
GitHub searches combining the full author name with “boundary” returned no repositories, commits, issues or pull requests. [Readmes](https://github.com/search?q=%22Nicola+Sottocornola%22+%22boundary%22+in%3Areadme&type=repositories) · [Commits](https://github.com/search?q=%22Nicola+Sottocornola%22+%22boundary%22&type=commits) · [Issues and pull requests](https://github.com/search?q=%22Nicola+Sottocornola%22+%22boundary%22&type=issues)
