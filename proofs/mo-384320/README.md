# An integer bijection with periodic branch heads and an unbounded orbit

Math777 conjectured that a surjective map of the integers, affine on arithmetic progressions satisfying the conditions below, has only finite forward orbits whenever the first element of each progression has finite forward orbit.
The conjecture was posted on February 14, 2021 and cross-posted on February 18. [Mathematics Stack Exchange 4025645](https://math.stackexchange.com/q/4025645) · [MathOverflow 384320](https://mathoverflow.net/q/384320)

## Statement

Let $\mathbb N_0=\{0,1,2,\ldots\}$.
Suppose $f:\mathbb Z\to\mathbb Z$ has integer parameters $(a_i,b_i,c_i,d_i)$ such that the following conditions hold.

1. Both families of progressions $a_i+b_i\mathbb N_0$ and $c_i+d_i\mathbb N_0$ cover $\mathbb Z$.
2. For each $i$ and each $n\in\mathbb N_0$, $f(a_i+b_i n)=c_i+d_i n$.
3. For each $i$, $a_ib_i\ge0$ and $c_id_i\ge0$.
4. Whenever $b_i\ne d_i$, the quotient $(a_i-c_i)/(b_i-d_i)$ is positive.
5. Each $a_i$ has finite forward orbit under $f$.

The proposed conclusion is that every integer has finite forward orbit.
Here a forward orbit contains $x,f(x),f^2(x),\ldots$, and $f^k$ denotes $k$ iterations.

## Counterexample

Take these five branches, with $n\in\mathbb N_0$ in every row.

| Input $a_i+b_i n$ | Output $c_i+d_i n$ | $(a_i,b_i,c_i,d_i)$ |
|---|---|---|
| $-7-8n$ | $-5-8n$ | $(-7,-8,-5,-8)$ |
| $-3-8n$ | $-2-2n$ | $(-3,-8,-2,-2)$ |
| $-1-4n$ | $n$ | $(-1,-4,0,1)$ |
| $-2n$ | $-3-4n$ | $(0,-2,-3,-4)$ |
| $1+n$ | $-1-8n$ | $(1,1,-1,-8)$ |

The last two input rows cover the nonpositive even and positive integers.
The negative odd inputs split by their absolute values modulo $8$ into $7$, $3$, and $\{1,5\}$ in rows 1, 2, and 3.
The outputs in rows 2 and 3 cover the negative even and nonnegative integers.
The remaining outputs partition the negative odd integers by their absolute values modulo $8$ into $5$ in row 1, $\{3,7\}$ in row 4, and $1$ in row 5.
Both sides are thus disjoint covers of $\mathbb Z$, and each row is a bijection between its input and output progression.
Every required sign product is nonnegative.
The first row has $b_i=d_i$, and the other four rows give strict quotients $1/6$, $1/5$, $3/2$, and $2/9$, respectively.
All five heads lie on the single cycle

$$1\longmapsto-1\longmapsto0\longmapsto-3\longmapsto-2\longmapsto-7\longmapsto-5\longmapsto1.$$

For $x\ge1$, row 5 gives $f(x)=7-8x=-1-4(2x-2)$.
Row 3 then gives $f^2(x)=2x-2$.
In particular, $f^2(2+n)=2+2n$ for each $n\ge0$.
Starting at $3$ gives $f^{2k}(3)=2+2^k$ for all $k\ge0$.
This sequence is unbounded.

## Replay

Run the following from the repository root with Python 3.9 or later.

~~~sh
python -B proofs/mo-384320/verify.py
python -B -m unittest discover -s proofs/mo-384320 -v
~~~

The checker verifies integer coverage by inspecting the bounded interval containing all progression heads and one complete residue period beyond each end.
It verifies disjointness of both covers and the entire seven-cycle, then composes the affine maps on the infinite progression $2+\mathbb N_0$ to certify escape.
The tests include the identity map, Fernando's earlier nonsurjective example, overlapping image progressions, and invalid cycle and escape certificates. [Witness](witness.json) · [Checker](verify.py) · [Tests](test_verify.py)
The Lean proof gives an explicit inverse on the integers and proves the formula for every even iterate of $3$. [Formal proof](Proof.lean) · [Paper](paper.pdf) · [LaTeX source](paper.tex)

## Prior work

Ravi Fernando's February 2021 comment gives an escaping orbit for a related parity map, with $f(x)=2x$ on positive odd integers and $f(x)=x-1$ on positive even integers.
His third branch sends nonpositive $x$ to $1-x$, so all its outputs are positive, and he explicitly acknowledged that his examples miss the surjectivity hypothesis.
His positive parity rules admit a surjective completion by taking $f(-1-2n)=-n$, $f(-2-2n)=4n$, and $f(0)=1$, so that all five heads reach $1\leftrightarrow2$.
The table above supplies a bijective example with all five heads on the same cycle. [Corrected positive rules](https://math.stackexchange.com/questions/4025645/#comment8313978_4025645) · [Fernando on surjectivity](https://math.stackexchange.com/questions/4025645/#comment8313990_4025645)

Another comment gives an additional finite six-cycle for a different map and concerns a proposed description of finite cycles, which Math777 subsequently removed.
The original threads contained no posted answers on December 5, 2026. [Additional cycle](https://math.stackexchange.com/questions/4025645/#comment8324519_4025645) · [Author's clarification](https://math.stackexchange.com/questions/4025645/#comment8325297_4025645) · [MathOverflow discussion](https://mathoverflow.net/q/384320)

In a separate discussion of how to reformulate the question, Hagen von Eitzen gave a tentative statement with coverage of the input progressions.
Math777 asked there about partitioning the output integers as well.
The formula published in both source posts requires union coverage on both sides. [Reformulation discussion](https://math.stackexchange.com/q/4029404) · [Final statement](https://mathoverflow.net/q/384320)

On December 5, 2026, searches covered the question identifiers and titles, Math777 and Fernando, branch-head orbits, surjective completions on negative progressions, bijections on arithmetic progressions, the seven-cycle, the two affine expressions $7-8x$ and $2x-2$, and boundedness under iteration of piecewise-affine integer maps.
Searches included GitHub repositories and READMEs, issues, commits, the local index of 34 public repositories, MathDB, Valency, and the public search results for Left to Solve and Is It Solved.
Stefan Kohl's related work studies moduli of iterates of residue-class-wise affine maps. [Kohl's paper](https://stefan-kohl.github.io/articles/surjnotinj.pdf) · [GitHub README search](https://github.com/search?q=%22discrete+dynamical+system+bounded%22+in%3Areadme&type=repositories) · [GitHub issue search](https://github.com/search?q=%22mathoverflow.net%2Fquestions%2F384320%22&type=issues) · [GitHub commit search](https://github.com/search?q=%22arithmetic+progressions%22+%22branch+heads%22&type=commits)

No prior public disproof of the surjective conjecture found as of December 5, 2026.
