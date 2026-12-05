# A counterexample to Shapiro's reduced-denominator conjecture

For the anchored composition $\omega=(3,3,1,7)$ and $u=t^2$, the signed enumerator is

$$F_\omega(t)=-\frac{u^{12}}{(1+u^2)(1+u+u^2)}.$$

The denominator vanishes at $u=i$ and equals $2$ at $u=-1$.
Every geometric sum $1+u+\cdots+u^{m-1}$ that vanishes at $i$ also vanishes at $-1$, since $4\mid m$.
The denominator is reduced, since its constant term is one and the numerator is a monomial.
Consequently it cannot be a product of the factors required in Boris Shapiro's Conjecture 7.

## Statement and hypotheses

For a composition $\omega$ of positive integers, a descendant $\eta\preceq\omega$ is obtained by repeatedly merging adjacent parts or inserting a part equal to two.
Write $|\eta|$ for its sum and $\ell(\eta)$ for its number of parts.
The signed weight enumerator is $F_\omega(t)=\sum_{\eta\preceq\omega}(-1)^{\ell(\eta)}t^{|\eta|}$, counting each distinct descendant once.
A composition is anchored if it has one part or both its end parts are odd.
In Section 7.6 of version 2, Conjecture 7 asserts that the reduced denominator for an anchored composition is a product of factors $\Phi_B(t)=(1-t^B)/(1-t^2)$ associated with positive even periods $B$.
Version 1 made the stronger requirement that the periods come from sums of the parts between consecutive odd entries, including both endpoints.
The witness has weight $14$, odd ends $3,7$, and such block weights $6,4,8$.
Its poles are roots of unity, so the contradiction concerns the product assertion after cancellation. [Version 2, Section 7.6](https://arxiv.org/html/2608.19733v2#Thmconjecture7) · [Version 1, Section 6.3](https://arxiv.org/html/2608.19733v1#Thmconjecture7)

## Calculation of the enumerator

Let $p=(0,3,6,7,14)$ be the prefix sums of $\omega$.
After a prefix of a potential descendant, store the set $S$ of possible numbers of original parts already consumed.
The initial state is $\{0\}$, and a word is accepted if its final state contains $4$.
Reading a part $v\ge1$ gives the transition

$$T_v(S)=\{j:\exists k\in S,\ k\le j\le4,\ v-(p_j-p_k)\in 2\mathbb Z_{\ge0}\}.$$

The excess counts inserted twos in the block that became $v$.
These block assignments are precisely the membership criterion in Lemma 1 of the paper, and determinizing them counts a word only once. [Membership criterion](https://arxiv.org/html/2608.19733v2#Thmlemma1)

Let $H_S$ be the signed series of all accepted continuations from $S$, so that $H_{\varnothing}=0$ and $H_{\{0\}}=F_\omega$.
Splitting at the first letter yields $H_S=\mathbf1_{4\in S}-\sum_{v\ge1}t^v H_{T_v(S)}$.
The transitions at $v=14,15$ repeat for all larger letters of matching parity.
Thus multiplication by $1-t^2$ gives a finite linear system with constant matrix at $t=0$ equal to the identity.
For example, from $\{4\}$ only even letters give nonempty transitions, all returning to $\{4\}$, so $H_{\{4\}}=1-u$.
Substitution for the remaining reachable states gives the following values, with $L=(1+u)(1+u^2)$.

| State $S$ | Signed series $H_S$ |
| --- | --- |
| $\{4\}$ | $1-u$ |
| $\{3\}$ | $-t^7(1-u)$ |
| $\{2,4\}$ | $(1-u)(1+u^4)$ |
| $\{2\}$ | $-u^8/L$ |
| $\{1,3\}$ | $-t^7(1-u)(1+u^2+u^4)/(1+u^2)$ |
| $\{1\}$ | $t^{19}/L$ |
| $\{0,2,4\}$ | $(1-u)(u^2-u+1)(u^7+u^6+u^2+u+1)/(1+u^2)$ |
| $\{0,2\}$ | $-u^8(u^3-u+1)/L$ |
| $\{0\}$ | $-u^{12}/((1+u^2)(1+u+u^2))$ |

## Independent exact check

The checker recomputes the signed counts by total weight, independently of this table and the symbolic elimination used to obtain it.
Each matrix entry after multiplication by $1-t^2$ has degree at most $15$, since the letters of each parity have constant transitions starting at weight $14$.
The right-hand entries also have degree at most $15$.
Cramer's rule on the nine reachable nonempty states expresses the initial series as $A/B$ with $\deg A,\deg B\le135$ and $B(0)=1$.
If $P=-t^{24}$ and $Q=1+t^2+2t^4+t^6+t^8$, then $AQ-BP$ has degree at most $159$.
Consequently the $160$ exact equalities $[t^n](QF_\omega-P)=0$ for $0\le n\le159$ establish the rational identity in every degree.
The checker also exhausts all possible geometric-sum factors by integer polynomial division.
The [Lean proof](Proof.lean) counts signed compositions by a finite recurrence, proves its period of 24 from degree 17, and verifies the reduced denominator and its obstruction to a geometric-sum factorization.
The [paper](paper.pdf) gives the determinant calculation. [LaTeX source](paper.tex)
A separate symbolic calculation evaluated the two determinants in Cramer's rule over $\mathbb Z[t]$, obtaining $-t^{24}/((1+t^4)(t^2-t+1)(t^2+t+1))$ after cancellation.

From the repository root, run these commands with standard-library Python.

```sh
python proofs/shapiro-2608-19733-conj-7/verify.py
python -m unittest discover -s proofs/shapiro-2608-19733-conj-7 -v
```

Controls reproduce the paper's formula for $(1,3)$, exclude the nonanchored $(2,1)$, reject a corrupted denominator coefficient, and compare the automaton with literal merge-and-insert closure through degree $12$ for $(1,2,1)$.
An additional test verifies the same violating enumerator for $(5,1,3,5)$.

## Prior public work

No prior public disproof found as of 2026-12-05 UTC.
The search covered both arXiv versions, the author's separately hosted manuscript, the cited Katz-Shapiro-Welker paper with its December 2026 revision, and the earlier Shapiro-Welker treatment of real-root strata.
Shapiro publishes related functions for $(3,1,1,3)$, $(3,1,1,5)$, $(3,1,1,3,1,1,3)$ and $(3,3,1,5)$.
Their displayed reduced denominators are products of the prescribed factors.
The Katz-Shapiro-Welker paper supplies the generating cellular complexes and finite-degree computations.
The open-problem catalog lists the original block-factor assertion, and OpenAlex returned zero citing records for the source DOI on the audit date. [Author's copy](https://staff.math.su.se/shapiro/Articles/principal_strata_counterexample.pdf) · [Katz, Shapiro and Welker](https://arxiv.org/html/2112.15205v2) · [Shapiro and Welker](https://staff.math.su.se/shapiro/Articles/welk.pdf) · [Catalog entry](https://www.emergentmind.com/open-problems/block-factor-denominator) · [OpenAlex](https://api.openalex.org/works/https://doi.org/10.48550/arxiv.2608.19733)

Queries included both conjecture names, arXiv:2608.19733, the author, real-divisor composition ideals, signed generating functions, partial cyclotomic cancellation, the witnesses $(3,3,1,7)$ and $(5,1,3,5)$, their reversals, and the five-part example $(1,6,1,3,3)$.
The public checks included GitHub commit, issue and README searches, MathOverflow, Math Stack Exchange, web-indexed MathDB, TruReTuring, Hexagon, Palomar, the Valency DataCite prefix and the local index of 34 public mathematical result repositories.
The few fuzzy matches from GitHub and Palomar concerned unrelated results. [GitHub commits](https://github.com/search?q=%222608.19733%22&type=commits) · [GitHub issues](https://github.com/search?q=%22Euler+denominator+shadow%22&type=issues) · [GitHub repository READMEs](https://github.com/search?q=%222608.19733%22+in%3Areadme&type=repositories) · [MathOverflow](https://mathoverflow.net/search?q=2608.19733) · [Math Stack Exchange discussion](https://math.stackexchange.com/q/5156052) · [TruReTuring](https://www.trureturing.org/conjectures.html?lang=en) · [Hexagon](https://hexagonmath.org/api/v1/works?q=2608.19733) · [Palomar](https://data.palomar-registry.org/api/v1/results?q=2608.19733) · [Valency DOI search](https://api.datacite.org/dois?prefix=10.83295&query=2608.19733)
