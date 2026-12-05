# A nonshortest optimal move at probability 3/5

On December 29, 2025, dgeyfman asked about a game on a finite, simple, connected, undirected graph with a designated target.
At each step the minimizer moves the token to a neighbor with probability $p$, and the maximizer moves it to a neighbor with probability $1-p$.
The payoff to the maximizer is the number of steps until the token first reaches the target.
The author proposed that above some universal threshold every optimal minimizing move reduces distance to the target, and that the least such threshold is $2-\sqrt2$.
[Original question and revision history](https://math.stackexchange.com/posts/5117115/revisions)

The finite example below disproves the proposed value.
The existence conjecture holds, with sharp threshold $(3-\sqrt3)/2$.
[Proof of the sharp threshold](threshold.md)

## Counterexample

Use the 7-cycle $0,1,2,3,4,5,6,0$ and attach the path $1,7,8,9,10,11,12$.
This graph is finite, connected, simple and undirected.
Start at 0 and take vertex 3 as the target.
The unique shortest-path move is to 1, at distance 2 from the target, while vertex 6 has distance 3.
Set $p=3/5$, which exceeds $2-\sqrt2$ since $(7/5)^2<2$.

Let $V(u)$ be the value of the game starting at $u$.
In vertex order 0 through 12, the following integer vector gives $461457 V$.

```text
4798090  4344490  2199253  0  1761925  3251170  4331395
6408703  8351380  10111753  11598670  12675403  13136860
```

Write $N(u)$ for the set of neighbors of $u$.
The displayed vector $A$ has $A(3)=0$, and direct integer substitution gives the following identity at every other vertex.

$$
5A(u)=5\cdot461457+3\min_{v\in N(u)} A(v)+2\max_{v\in N(u)}A(v).
$$

These equations certify the game values.
Indeed, when the minimizer always selects a minimum neighbor, the current value plus the elapsed time, stopped at the target, is a supermartingale.
The vector is nonnegative, so stopping after at most $k$ moves and then letting $k$ increase gives expected duration at most the starting value.
When the maximizer always selects a maximum neighbor, the same stopped process is a submartingale.
If the opponent has finite expected duration, the expected remaining value tends to zero by boundedness, which gives the reverse inequality.
Infinite expected duration already gives that inequality.

At the start, the advantage of moving to 6 is strictly positive.

$$
V(1)-V(6)=\frac{4344490-4331395}{461457}=\frac{485}{17091}>0.
$$

Thus the unique optimal first move goes to vertex 6.

## Replay

```sh
python -B proofs/mse-5117115/verify.py
python -B -m unittest discover -s proofs/mse-5117115
ruff check proofs/mse-5117115
```

The checker reads [the graph and certificate](witness.json), validates the hypotheses, computes graph distances, and checks every Bellman equation.
The tests independently reconstruct the fractions using the two path recurrences, exercise a path whose optimal move decreases distance, and reject malformed or inadmissible games and an incorrect certificate.

The [Lean proof](Proof.lean) verifies the finite counterexample against opponents whose strategies may depend on the entire observed history.
From vertex 6 one strategy bounds every truncated expected duration by $4331395/461457$.
From vertex 1 a delaying strategy already forces a strictly larger expected duration within 94 turns.
Taking increasing limits gives the strict separation for unrestricted hitting times.
The [paper](paper.pdf) contains both the finite counterexample and the mathematical proof of the sharp threshold for all graphs. [LaTeX source](paper.tex)

## Prior work

No prior public disproof found as of December 5, 2026 UTC.
The original author analyzed a pentagon with a pendant path and obtained the proposed value as the limiting switching probability for that graph.
On April 2, 2026, vitamancy suggested replacing the pentagon by a larger odd cycle and attaching traps to every internal vertex on the shorter arc.
The comment conjectured that such traps could defeat a shortest-path strategy for all $p<1$ and gave neither a parameter value nor a verified example.
We credit the longer-cycle construction idea to vitamancy.
Our witness uses a single pendant path, and the sharp threshold bounds what any finite graph can achieve.
The original post has one revision, one comment, no answers and no linked questions at the check date.
[Source and comment](https://math.stackexchange.com/questions/5117115/conjecture-of-behavior-of-a-2-player-stochastic-game-on-a-graph#comment11066157_5117115)

Peres, Schramm, Sheffield and Wilson developed the connection between tug-of-war, accumulated payoffs and the infinity Laplacian in the fair-coin setting.
Fu, Hammond and Pete study biased tug-of-war with boundary payoffs.
Searches by author, post number and title, and by expected duration, hitting time, running payoff, biased infinity Poisson equation, shortest-path policy, odd cycle, pendant path, both proposed constants, and the witness values produced no earlier resolution of this threshold question.
[Peres et al.](https://arxiv.org/abs/math/0605002) · [Fu et al.](https://arxiv.org/abs/2206.08300)

The prior-work check also covered public GitHub commits, issues and repository READMEs, and locally indexed public mathematical-results repositories.
An additional search of all 26,323 text and source files in the We-Solve research snapshot for the post, authors, witness and game terminology found no matching record. [Pinned archive](https://github.com/We-Solve/research/tree/fb764d7b76cf6ed56746bef9385a866847dc5c05)
Unrelated short Git commit hashes match the question number.
[GitHub commit search](https://github.com/search?q=%225117115%22&type=commits) · [GitHub issue search](https://github.com/search?q=%22tug-of-war%22+%22shortest+path%22&type=issues) · [GitHub repository search](https://github.com/search?q=%22biased+tug-of-war%22+in%3Areadme&type=repositories)
