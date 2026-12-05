# An interior value below both endpoints in a reciprocal recurrence

Ewan Delanoy conjectured that the minimum of each function in a recursively defined family occurs at an endpoint of $[7/6,3/2]$.
At index $183$, the interior point $5/4$ gives a strictly smaller value than either endpoint. [Original question, August 21, 2016](https://math.stackexchange.com/q/1899162)

## Statement

Let $f_1(x)=2$, $f_2(x)=x$ and $f_n(x)=1/f_{n-1}(x)+1/f_{n-2}(x)$ for $n\ge3$.
Delanoy asked whether, for every $n\ge2$ and every $x\in[7/6,3/2]$, one has $f_n(x)\ge\min(f_n(7/6),f_n(3/2))$.
The author reported endpoint minima at indices 2 through 15.

## Proof

The starting values are positive and continuous on the interval, so induction gives positive continuous functions there for every index.
The witness satisfies $7/6<5/4<3/2$.
The following integer bounds separate its value at index 183 from the endpoint values.

| Endpoint $e$ | Lower bound on $10^{36}(f_{183}(e)-f_{183}(5/4))$ | Upper bound |
|---|---:|---:|
| $7/6$ | 358747 | 358994 |
| $3/2$ | 6207666 | 6207913 |

For the calculation, put $S=10^{36}$ and enclose each scaled value $Sf_n(x)$ in an integer interval.
Start with $[2S,2S]$ and $[\lfloor Sx\rfloor,\lceil Sx\rceil]$.
If the two preceding enclosures are $[a,b]$ and $[c,d]$ with positive lower bounds, use

$$
\left[
\left\lfloor\frac{S^2(b+d)}{bd}\right\rfloor,\quad
\left\lceil\frac{S^2(a+c)}{ac}\right\rceil
\right].
$$

This follows because the reciprocal decreases on the positive reals.
The initial enclosures lie in $[S,2S]$, which this update preserves, so every denominator is positive.
After 181 updates, subtract the upper interior bound from the lower endpoint bound to obtain each lower bound in the table.
Subtracting the lower interior bound from the upper endpoint bound gives the upper entries.
Both differences are strictly positive, so the minimum exists and cannot occur at either endpoint.

## Replay

Run from the repository root with Python 3.

~~~sh
python -B proofs/mse-1899162/verify.py
python -B -m unittest discover -s proofs/mse-1899162 -v
~~~

An independent test rounds each reciprocal separately on a grid of denominator $2^{170}$ using rational arithmetic.
Its enclosures for the same two scaled differences lie strictly between 358870 and 358871, and between 6207789 and 6207790.
Other tests cover the increasing function $f_2$, the decreasing function $f_3$, exact rational iterates through index 12 and inputs outside the hypotheses.

## Prior-work search

The [Lean proof](Proof.lean) propagates rational enclosures and transfers the strict comparisons to the real recurrence.
The [one-page paper](paper.pdf) gives the recurrence and the integer enclosures. [LaTeX source](paper.tex)

**No prior public disproof found as of December 5, 2026.**
The source had no posted answers, and Jean Marie's two comments discussed a possible monotonicity argument.
Delanoy's linked question contains five answers about convergence to $\sqrt2$.
H. H. Rugh proved convergence for all positive initial values together with an explicit rate, which bounds the distance to the common limit and leaves the ordering of values at the three inputs undecided. [Source and comments](https://math.stackexchange.com/q/1899162) · [Related question](https://math.stackexchange.com/q/1890531) · [Rugh's proof](https://math.stackexchange.com/a/1890938)

Searches used the identifier, exact title, author, displayed endpoint-label sequence, the sum-of-reciprocals recurrence, both endpoints, index 183 and interior point $5/4$.
The search covered the mathematical literature, MathOverflow, MathDB, Valency, Left to Solve and public conjecture archives.
The GitHub searches for the exact title returned no repositories, commits, issues or pull requests. [Repositories](https://github.com/search?q=%22Minimize+rational+function+on+interval%22+in%3Areadme&type=repositories) · [Commits](https://github.com/search?q=%22Minimize+rational+function+on+interval%22&type=commits) · [Issues and pull requests](https://github.com/search?q=%22Minimize+rational+function+on+interval%22&type=issues)
