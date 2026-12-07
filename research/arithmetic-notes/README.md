# Arithmetic and reconstruction notes

This collection develops selected results from the 2026 research drafts. Its main extension classifies cyclotomic weights on the divisibility poset and proves their uniqueness. [Read the proof](cyclotomic-extension.md)

## Recovering actions and controls

Let $K$ be a field. Give $A=K\times K$ its coordinatewise product and observe
$B(a,b)=(a_1-a_2)(b_1-b_2)$. This bilinear map takes every value in $K$.
Suppose that the left and right actions on $K$ come from unital $K$-algebra maps $L,R:A\to K$.
Exactly two ordered pairs satisfy the Leibniz identities in both arguments. They are the two orders of the coordinate projections.
Indeed, a character sends the idempotent $(1,0)$ to zero or one. This determines the character. Applying the first Leibniz identity at three copies of $(1,0)$ forces the two characters to differ. This example answers the reconstruction question in the early G2 notes for one explicit algebra and observation. [Bilinear.lean](ArithmeticNotes/Bilinear.lean)

For the feedback equation of the Inverse Leibniz IV draft, let $M:U\to V$ be a linear map and let $d:V\to K$ vanish on its image. Adjoin a column $c$ with $d(c)\ne0$. The enlarged controller reaches every target exactly when $\operatorname{im} M=\ker d$.
In this case, the unique coefficient of $c$ at target $y$ is $d(y)/d(c)$. Paper IV uses the target $y=-r_{\rm low}$, so the coefficient there is $-d(r_{\rm low})/d(c)$. The remaining vector belongs to the old image, where its preimage can be nonunique.
Over an infinite field, rescaling a nonzero $M$ gives infinitely many maps with the same image. This explains why a rank and a detector do not identify a missing raw matrix. [Reachability.lean](ArithmeticNotes/Reachability.lean)

The same file proves a limit on reconstruction at full reachability. A surjective $M$ has a singleton cokernel. No function of a class in that cokernel can tell, for every polynomial $r$, whether $r(z)=0$. The witnesses are $1$ and $X-z$. Evaluation at $z$ descends modulo any polynomial that vanishes there. In the draft's cubic example, take $z=-2$. Replaying its exact calculation gives two different contact factors, $1$ and $X+2$, and rank six for the eight-column landing map. The historical controller change at arity 13 remains a separate input to the manuscript's application. [Inverse Leibniz series](../../papers/inverse-leibniz/README.md)

## Cyclotomic weights and finite orders

- **Endpoint weights.** Suppose that primitive labels have weights in a field of characteristic zero. If their product over the divisors $m>1$ of every positive $n$ equals $n$, then each weight equals $\Phi_m(1)$. The proof evaluates the cyclotomic product and cancels factors already determined at smaller divisors. For any set of allowed labels, an arrow satisfies the label condition exactly when both parts of any divisibility factorization do. Source material comes from *Dirichlet–Mellin Coordinates*, v0.10. [Endpoint.lean](ArithmeticNotes/Cyclotomic/Endpoint.lean)
- **A global cyclotomic extension.** For any primitive fifth root, add the arrow $10\to20$ to the fixed budget arrows on all positive integers. Closure under composition and factorization adds exactly $2\cdot5^i\to4\cdot5^j$ for $1\le i\le j$. There is exactly one compatible family of positive weights on this domain that extends the fixed rule and agrees under every factorization. At the mark $2/5$, the divisors of 500 contain six added arrows. The earlier v0.03 manuscript treated finite windows. [Proof and definitions](cyclotomic-extension.md) · [Channel values](ArithmeticNotes/Cyclotomic/Values.lean) · [Generated arrows](ArithmeticNotes/Cyclotomic/Saturation.lean) · [Weight extension](ArithmeticNotes/Cyclotomic/Weights.lean)
- **Orders under a power map.** Fix an input order $r>0$ and an exponent $N$. The equation $r/\gcd(r,N)=m$ is equivalent to $r=md$ for a positive divisor $d$ of $N$ with $\gcd(m,N/d)=1$. The unique witness is $d=\gcd(r,N)$. For $N=p^a$, the only possible $d$ is $p^a$ when $p\mid m$. Otherwise every $p^j$ with $0\le j\le a$ gives an allowed order. The arithmetic statement comes from *Profinite Cyclotomic Choice Geometry*. The complex-torus covering and metric have their own formalization. [Towers.lean](ArithmeticNotes/Towers.lean) · [Calabi–Yau visualizer](https://github.com/Akari-H-111/self-similar-calabi-yau-visualizer)

## Descent and periods

- **Cubic descent.** The map $(i,j,k)\mapsto(i+j,i+k)$ over $\mathbf F_3$ has nine image points. Each fiber is one orbit under translation by $(2,1,1)$. Integer polynomial identities verify the covering equation and the formula for its cubic label. At the projective point $[0:1:0]$, the displayed isogeny triple vanishes in every coordinate. A global map needs an exceptional branch there. Identifying the finite quotient with the global Selmer group also requires arithmetic descent and local conditions. Source material comes from the finite and polynomial companions to *Three-Isogeny Selmer Descent*, v0.3. [Descent.lean](ArithmeticNotes/Descent.lean)
- **Ramanujan coefficients.** With $(a)_n$ the rising factorial, set $A_n=(1/4)_n(1/2)_n(3/4)_n/(n!)^3$. The identity $(4n)!/(n!)^4=256^n A_n$ holds for every $n$. A second factorial identity gives an explicit coefficientwise multiplier from $A_n$ to $(5n)!/(n!)^5$. Its first-degree multiplier is 1280. The comparison concerns formal coefficients. An analytic identification of the period systems would need additional hypotheses. Source material comes from the v0.01 Ramanujan period comparison. [Periods.lean](ArithmeticNotes/Periods.lean)

## Replay

Install Lean through Elan. From this directory run

```sh
lake exe cache get
lake build
```

The toolchain file pins Lean 4.34.0. The Lake manifest pins Mathlib and its dependencies. The default build treats warnings as errors. Its [entry point](ArithmeticNotes.lean) checks the theorem and definition dependencies in every imported research module against `propext`, `Classical.choice` and `Quot.sound`. To check a single module after fetching the cache, run e.g. `lake env lean ArithmeticNotes/Cyclotomic/Endpoint.lean`.
