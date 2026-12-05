# The sharp probability for shortest-path play

For the game in [the original question](https://math.stackexchange.com/q/5117115), every optimal minimizing move at a nonterminal vertex decreases its graph distance to the target whenever $p\ge p_*=(3-\sqrt3)/2$.
For every $1/2<p<p_*$ some finite graph has a unique optimal move that preserves distance.
Together these facts determine the least universal threshold in the question.

## Upper bound

The case $p=1$ follows directly from graph distance.
Assume $1/2<p<1$, and write $q=1-p$, $c=1/(p-q)$, $r=q/p$, and $d(x)$ for the distance to the target.
The minimizer can always reduce distance when allowed to move, and the maximizer increases it by at most one.
Until the hitting time $T$, this strategy decreases distance by at least $p-q$ in conditional expectation at each turn.
Summing up to $T\wedge k$ gives $\mathbb E[T\wedge k]\le c\,d(x)$.

The values for payoffs $T\wedge k$ increase with $k$ and have the preceding upper bound.
Taking their pointwise limit in the one-step recurrence gives a nonnegative function $V$ with $V(\mathrm{target})=0$ and

$$
V(x)=1+p\min_{y\sim x}V(y)+q\max_{y\sim x}V(y), \qquad
V(x)\le c\,d(x).
$$

The stopped-process argument in [the finite certificate](README.md#counterexample) shows that $V$ is the value for payoff $T$.

Suppose an optimal first move $x_0\to x_1$ fails to reduce distance, and put $L=d(x_0)>0$.
Continue choosing a neighbor of minimum value until reaching the target $x_t$.
The value falls by at least one at each step, so this gives a finite path.
Its portion after $x_1$ has length $t-1\ge d(x_1)\ge L$.
For $\Delta_i=V(x_{i-1})-V(x_i)$ we have $\Delta_1\ge1$ and

$$
p\Delta_{i+1}\ge 1+q\Delta_i \qquad (1\le i<t).
$$

Indeed, $x_{i-1}$ is available to the maximizer at $x_i$.
Induction gives $\Delta_{i+1}\ge c-(c-1)r^i$.
Summing and using $0<r<1$ gives

$$
V(x_1)> Lc-(c-1)\frac{r}{1-r}
       = Lc-\frac{2q^2}{(p-q)^2}.
$$

Because the move to $x_1$ is optimal, its value is at most the value of a neighbor on a shortest path, and hence at most $(L-1)c$.
These inequalities contradict one another whenever $2q^2\le p-q$, which is precisely $p\ge p_*$ in this range.

## Sharpness

Fix $1/2<p<p_*$, so $1/\sqrt3<r<1$.
For an integer $L\ge3$, join a start vertex to a target by internally disjoint arcs of lengths $L$ and $L+1$.
At the first vertex $a$ of the shorter arc, attach one path of length $L$ ending at a leaf.
The route from the target through $a$ to the leaf has length $R=2L-1$, with $a$ at distance $d=L-1$ along this route.
Assign its vertices values $U_0=0$ and

$$
U_j-U_{j-1}=c-(c-1)r^{R-j},\qquad 1\le j\le R.
$$

These increments are positive, equal one at the leaf, and satisfy $p(U_j-U_{j-1})=1+q(U_{j+1}-U_j)$ for $j<R$.
Consequently they give the required Bellman equation along the route, provided the extra neighbor of $a$ has a value between $U_{d-1}$ and $U_{d+1}$.

The other route from $a$ to the target goes first through the start and then along the longer arc.
It has $m=L+2$ edges.
Write $X_0=U_d$, $X_m=0$, so $X_1$ is the value assigned to the start.
Set $D_i=X_{i-1}-X_i$ and choose

$$
D_1=c+(U_d-mc)\frac{1-r}{1-r^m},\qquad
D_i=c+(D_1-c)r^{i-1}\quad(1\le i\le m).
$$

The geometric sum gives $\sum_{i=1}^m D_i=U_d$, and $pD_{i+1}=1+qD_i$.
Thus these values obey the Bellman equations if the lower-valued neighbor at $X_i$ is $X_{i+1}$ and the higher-valued one is $X_{i-1}$.

The error in $U_d=dc+o(1)$ as $L\to\infty$ is bounded in absolute value by $(c-1)r^L/(1-r)$.
The two increments next to $a$ both tend to $c$.
Since $m-d=3$, it follows that

$$
D_1\longrightarrow c(3r-2), \qquad
D_2\longrightarrow c[1-3r(1-r)], \qquad
D_1+D_2\longrightarrow c(3r^2-1).
$$

The first limit is strictly between $-c$ and $c$, so $U_{d-1}<X_1<U_{d+1}$ for sufficiently large $L$.
The second limit is positive since $r(1-r)\le1/4$.
Also $D_1<c$ for sufficiently large $L$, so $D_2,D_3,\ldots,D_m$ are increasing and positive.
The last limit is positive by $r>1/\sqrt3$, giving $X_0>X_2$.
All the required neighbor comparisons now hold, including the one at the start, whose two neighbors have values $X_0$ and $X_2$.
The finite nonnegative values therefore certify optimal play.

From the start the unique optimal move is to $X_2$, the first vertex of the longer arc.
That vertex has distance $L$ to the target, equal to the start's distance, whereas the move to $a$ reduces it to $L-1$.
This provides a finite counterexample for every $p$ in the claimed interval.
