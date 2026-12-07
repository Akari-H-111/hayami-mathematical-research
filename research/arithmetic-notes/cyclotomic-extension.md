# Extending cyclotomic weights on the divisibility poset

Fix a primitive fifth root of unity $z$ in $\mathbb C$. Order the positive integers by divisibility. Starting from the cyclotomic budget arrows, adjoin the arrow $10\to20$. Which other arrows are forced if the set must contain compositions and both factors of every factorization?

**Theorem.** The added arrows are exactly
$$
H_{i,j}:\quad 2\cdot5^i\longrightarrow 4\cdot5^j,
\qquad 1\le i\le j.
$$
The fixed cyclotomic weights extend uniquely to this generated set of arrows. The classification holds on all positive integers and for every primitive fifth root. In particular it applies to the mark $z=\exp(4\pi i/5)$ in the finite-window manuscript.

## Weights and labels

For $q\mid n$, let $M(q,n)$ consist of the positive divisors of $n$ that do not divide $q$. Write $a_m=|\Phi_m(z)|$ and $b_m=\Phi_m(1)$ for $m>1$. The arrow is a **budget arrow** when $a_m\le b_m$ for every $m\in M(q,n)$. Along a chain $q\mid r\mid n$, the two sets of labels partition $M(q,n)$. Budget arrows therefore admit compositions and all divisibility factorizations.

A compatible weight assigns a positive number $w_A$ to each subset $A\subseteq M(q,n)$. The empty and full subsets have weights $q$ and $n$. Adding label $m$ requires $w_{A\cup\{m\}}\ge a_m w_A$. On budget arrows the fixed rule is $w_A=q\prod_{m\in A}b_m$. Its endpoint follows by evaluating the cyclotomic product for $(X^n-1)/(X^q-1)$ at one. For $A\subseteq M(q,r)$ and $B\subseteq M(r,n)$, coherence requires the product of the two weights divided by $r$ to equal the weight of $A\cup B$ on the direct arrow.

For example, on the divisors of 500 the six added arrows start at 10, 50 or 250. From 10 they reach 20, 100 and 500. From 50 they reach 100 and 500. From 250 they reach 500.

## Which channels exceed their budgets?

In a window of divisors of $4\cdot5^R$, only labels 10 and 20 exceed their budgets when $R\ge1$. Here is the calculation. The norms $a_2=|1+z|$ and $a_4=|1+z^2|$ lie strictly between zero and two. For $d=2,4$, evaluating $\Phi_d(X^5)=\Phi_d(X)\Phi_{5d}(X)$ gives $a_d a_{5d}=2$. Thus $a_{10},a_{20}>1$, while $b_{10}=b_{20}=1$. Label 5 has amplitude zero. For $k\ge2$ the three labels $5^k,2\cdot5^k,4\cdot5^k$ have amplitudes $5,1,1$, respectively. Indeed, $\Phi_{j5^k}(X)=\Phi_{5j}(X^{5^{k-1}})$ for $j=1,2,4$, and $z^{5^{k-1}}=1$. These three amplitudes equal their budgets. At the mark $2/5$, writing $\varphi=(1+\sqrt5)/2$, the two balancing amplitudes are $a_4=\varphi$ and $a_{20}=2/\varphi$.

Two further calculations exclude exits from the window. For each prime $p\notin\{2,5\}$,
$$
a_p a_{5p}=\Phi_p(1)=p,
\qquad
a_p=|1+z+\cdots+z^{p-1}|<p .
$$
The strict inequality follows from the first two summands, which have different arguments. Hence $a_{5p}>1=b_{5p}$. Likewise $a_8a_{40}=2$, and $a_8=|1+z^4|<2$, so $a_{40}>1=b_{40}$. The polynomial identity used here follows by grouping the roots of $\Phi_d(X^5)$ by order when $5\nmid d$. Their orders are $d$ and $5d$, with each root simple.

## The generated arrows

Write $s_i=2\cdot5^i$ and $t_j=4\cdot5^j$. The arrows $s_i\to s_j$ and $t_i\to t_j$ with $1\le i\le j$ are budget arrows. Compose the seed $s_1\to t_1$ with $t_1\to t_j$, then factor through $s_i$. This forces each $H_{i,j}$. Each introduces label 20.

Conversely, a budget arrow ending at $s_i$ must start at a divisor of $s_i$ that is divisible by 10. Otherwise it would introduce the over-budget label 10. Thus it starts at $s_h$ for some $1\le h\le i$. A budget arrow starting at $t_j$ must end at a multiple of $t_j$. A third factor of two would introduce 40. A new prime $p\notin\{2,5\}$ would introduce $5p$. Thus the target is $t_k$ with $k\ge j$. These are all possible budget arrows adjacent to an added arrow in a composition.

Every intermediate divisor between $s_i$ and $t_j$ is either $s_h$ or $t_h$, with $i\le h\le j$. Factoring $H_{i,j}$ gives one horizontal and one vertical segment, allowing an identity. Two horizontal arrows cannot be composed. This proves that the displayed set together with the budget arrows is closed and minimal.

## Why the weights are unique

The new labels on $H_{i,j}$ are $4\cdot5^k$ for $0\le k\le j$, together with $5^k,2\cdot5^k$ for $i<k\le j$. Their amplitudes multiply to
$$
a_4a_{20}\cdot5^{j-i}=2\cdot5^{j-i}=t_j/s_i .
$$
All these amplitudes are positive. Following the edge inequalities from the empty set to $A$ gives $w_A\ge s_i\prod_{m\in A}a_m$. Following them from $A$ to the full set gives the reverse bound, because the full product already reaches the required endpoint. The resulting product weights satisfy every edge inequality with equality.

For a factorization of a horizontal arrow, the vertical segment uses labels of the form $j'5^k$ with $j'\in\{1,2,4\}$ and $k\ge2$. On each one $a_m=b_m$. The two segment weights therefore use the direct arrow's multipliers on disjoint sets of labels. Their product divided by the common endpoint gives the direct weight. Factorizations of a budget arrow use the fixed budget rule on both segments. This proves coherence for every factorization. The theorem concerns the extension generated by this seed. Other seeds can have different obstructions.

## Formal proof

The Lean theorem `Cyclotomic.primitive_fifth_new_arrows` classifies all new arrows under the sole mathematical hypothesis that $z$ is a primitive fifth root. The proof also specializes to $z=\exp(4\pi i/5)$. [Saturation.lean](ArithmeticNotes/Cyclotomic/Saturation.lean)

The theorem `CyclotomicWeights.unique_fixed_extension` quantifies over weights on every subset of the labels of every generated arrow. Its predicate includes positivity, both endpoint values, all edge inequalities, agreement with the fixed rule and the gluing equation. The proofs of existence and uniqueness use the exact channel values and the equality criterion for products. [Weights.lean](ArithmeticNotes/Cyclotomic/Weights.lean) · [Values.lean](ArithmeticNotes/Cyclotomic/Values.lean) · [Endpoint.lean](ArithmeticNotes/Cyclotomic/Endpoint.lean)

The earlier *Coherent Enlargements of Cyclotomic-Budget Categories*, v0.03, treated the finite windows at $\exp(4\pi i/5)$. The exit inequalities for $5p$ and 40 permit the passage to the full poset. [Build instructions](README.md#replay)
