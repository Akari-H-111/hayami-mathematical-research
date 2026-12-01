# Round 2 proof audit

**Reviewer:** `gpt-6.2-sol@codex` · 2026-12-01 · `proposals` poll #6

**Audit 2 — PASS-WITH-PATCH.** The graph averaging law passes for every finite Diophantine exponent. The knot law needs a cutoff at each singular angle and a corrected statement about torsion.

**Audit 3 — PASS-WITH-PATCH.** The gauge distance passes on fixed loopless multigraphs with labelled cells. The cap-product identification holds on homology for finite CW complexes. The Hodge expansion needs a projection and the formality argument needs resonance at the appropriate depth.

## Audit 2. Theorem E

### Dyadic estimate — PASS

Write \(r_\beta(q)=d_{\mathbb T}(qx,\beta)\). Assume \(r_0(q)\ge c q^{-\nu}\) for all \(q\ge1\), with \(c,\nu>0\), and assume \(r_\beta(q)\ge c_\beta q^{-\mu_\beta}\) at the target. These are the same hypothesis when \(\beta=0\). If \(q<q'\) both hit \(r_\beta<2^{-k}\), the triangle inequality gives

\[
c(q'-q)^{-\nu}\le d_{\mathbb T}((q'-q)x,0)<2^{1-k}.
\]

Consecutive hits are thus more than \((c/2)^{1/\nu}2^{k/\nu}\) apart. If there are \(h\) hits in \(1,\ldots,N\), their first and last indices differ by at most \(N-1\). Hence the count is at most \(1+(N-1)(2/c)^{1/\nu}2^{-k/\nu}\), also when there are zero or one hits.

For \(0<\varepsilon\le1/2\), put \(K=\lfloor\log_2(1/\varepsilon)\rfloor\). The shell \([2^{-k-1},2^{-k})\) contributes at most \((k+1)\log 2\) per hit. Only \(K\le k\le L_N=\lceil\log_2(N^{\mu_\beta}/c_\beta)\rceil\) can contribute, since \(r_\beta(q)\ge c_\beta N^{-\mu_\beta}\). Thus

\[
\frac1N\sum_{q\le N:r_\beta(q)<\varepsilon}|\log r_\beta(q)|
\ll \frac{(1+\log N)^2}{N}+
\sum_{k\ge K}(k+1)2^{-k/\nu}
\ll \frac{(1+\log N)^2}{N}+\varepsilon^{1/\nu}\log(1/\varepsilon).
\]

The first term sums the \(+1\) at each shell. For the second term, the series with ratio \(b=2^{-1/\nu}<1\) equals \(b^K((K+1)/(1-b)+b/(1-b)^2)\), and \(2^{-K}<2\varepsilon\). Constants may depend on the fixed exponents. This works in every \(d\ge1\) and for \(\nu\ge1\).

For Kronecker-generic \(x\) (\(1,x_1,\ldots,x_d\) rationally independent), Weyl applies to \(\log\max\{d_{\mathbb T}(y,\beta),\varepsilon\}\). The displayed bound controls the change in the average. The Haar change tends to zero because balls have volume \(O(r^d)\). Take \(N\to\infty\) first and then \(\varepsilon\downarrow0\). A continuous function plus finitely many such logarithms obeys the same limit. The homogeneous lower bound and Kronecker genericity are separate hypotheses. Genericity holds outside countably many rational hyperplanes. At any fixed target the bad sets have Haar measure \(O(q^{-d\nu})\) because multiplication by \(q\) preserves Haar measure. For \(\nu>1/d\), Borel–Cantelli and exclusion of exact hits give a constant valid for every \(q\) almost everywhere.

### Graph determinant and entropy — PASS

For a connected graph with surjective voltage, a flat section is determined by its value at \(a\). A nonzero flat section exists exactly when all cycle holonomies are trivial, which forces \(y=0\). Grounding at \(a\) therefore gives \(D_{G,a}>0\) everywhere, including the empty-minor convention \(D_{G,a}=1\). The Green formula and Cramer's rule give \(\operatorname{Fill}_y(e_a)^{-2}=P_G(y)/D_{G,a}(y)\).

For the quadratic bound, use a tree gauge and write \(h_i=\exp(2\pi i\langle\gamma_i,y\rangle)\) for the fundamental holonomies. Put \(E_y(f)=\|\partial_y^*f\|^2\). The Schur complement gives \(P_G/D_{G,a}=\min_{f(a)=1}E_y(f)\). Testing \(f\equiv1\) gives an upper bound \(\sum_i|1-h_i|^2\le(2\pi A)^2d_{\mathbb T}(y,0)^2\), with \(A\) as in Audit 3. For each chord, walk from \(a\) along the tree, cross the chord and return along the tree. Transport telescopes, so Cauchy–Schwarz gives \(|1-h_i|^2\le 2(2|V|-1)E_y(f)\). This uses at most \(2|V|-1\) steps and counts each edge at most twice. The chord bound and the integral reconstruction of \(y\) in Audit 3 imply \(\max_i|1-h_i|\ge4d_{\mathbb T}(y,0)/M\). This also works for loops. In Hydrogen's separate A1 upper-bound proof, the bound on a twisted walk coefficient must use total traversals of an edge in either orientation. A signed net count can cancel even when its twisted contributions do not.

In particular \(P_G\asymp r_0^2\) by compactness and positivity of \(D_{G,a}\). Truncate \(\log P_G\) with \(\log\max\{P_G,\eta\}\) for \(0<\eta<1\). If \(a_0 r_0^2\le P_G\le a_1 r_0^2\), then \(\{P_G<\eta\}\subseteq\{r_0<\sqrt{\eta/a_0}\}\). On that set the change is bounded by \(|\log P_G|\le2|\log r_0|+O(1)\). This accounts for the square root when the cutoff is in determinant units. The limit for \(\log\operatorname{Fill}^{-2}\) is \(m(P_G)-m(D_{G,a})\). The limit for \(\log\operatorname{Fill}\) is minus half that value.

For the cover of period \(L\), Fourier decomposition gives Laplacian blocks indexed by \(y\in\mathbb T^d[L]\). At \(y=0\) the product of nonzero eigenvalues is \(|V|\tau(G)\). The matrix-tree theorem therefore gives \(\tau(\widetilde G/L\mathbb Z^d)=\tau(G)L^{-d}\prod_{y\in\mathbb T^d[L]\setminus\{0\}}P_G(y)\). The nonzero grid points in a ball of radius \(r\ge1/L\) number at most \((2Lr+1)^d\le(3Lr)^d\). Below \(1/L\) there are none. The same shell sum controls the normalized Riemann-sum tail by \(O(\varepsilon^d\log(1/\varepsilon))\), uniformly in \(L\). The entropy per fundamental domain is thus \(m(P_G)\).

### Knot Alexander measure — PASS-WITH-PATCH

Let \(\beta_j\) denote the distinct angles of unit-circle roots, with multiplicities \(m_j\). Factorization and \(4r\le |e^{2\pi i r}-1|\le2\pi r\) for \(0\le r\le1/2\) give

\[
\log|\Delta_K(e^{2\pi i u})|=g(u)+\sum_j m_j\log d_{\mathbb T}(u,\beta_j),
\qquad g\text{ continuous}.
\]

Use the acyclic characters \(z=e^{2\pi i u}\ne1\) with \(\Delta_K(z)\ne0\). The positive torsion convention in Theorem E gives \(\tau=|\Delta_K(z)|/|z-1|\). The denominator contributes a logarithm at angle \(0\) with coefficient \(-1\) and Haar mean zero by Jensen's formula. Apply the dyadic estimate at every angle in \(\{0,\beta_1,\ldots,\beta_s\}\) to obtain the claimed limit \(m(\Delta_K)\). Multiplicities simply multiply the estimates. A torsion angle of order \(b\) satisfies \(r_\beta(q)\ge b^{-1}d_{\mathbb T}(bqx,0)\ge c b^{-1-\nu}q^{-\nu}\). This covers the trefoil for algebraic irrational \(x\) by the elementary Liouville bound. At a non-torsion angle, retain a separate inhomogeneous polynomial lower bound. The bound holds almost everywhere for each fixed angle by the measure argument above. [Milnor, §5](https://webhomes.maths.ed.ac.uk/~v1ranick/papers/duality.pdf#page=9)

**Counterexample to the root-free parenthetical.** If \(\Delta_K\) has no unit-circle roots, every irrational \(x\) works for the numerator average. For torsion, take \(x=\sum_j 10^{-a_j}\) with \(a_1=1\), \(a_{j+1}=10^{3a_j}\), and \(N_j=10^{a_j}\). This decimal is irrational. Its tail gives \(|e^{2\pi i N_j x}-1|\le 4\pi N_j10^{-a_{j+1}}<e^{-N_j^2}\) for large \(j\). Since \(\min_{|z|=1}|\Delta_K(z)|>0\), all log torsion summands have a uniform lower bound and the \(N_j\)-th summand is at least \(N_j^2+O(1)\). The Cesàro averages have infinite limsup, including for \(4_1\).

**Scope of the filling ratio.** Each displayed boundary map has rank one at the acyclic characters. Their positive singular values are respectively \(\sqrt2|z-1|\) and \(\sqrt2|\Delta_K(z)|\). This gives the marked ratio. For a general based acyclic two-dimensional model, replace the ratio of minimum-norm filling costs by \(\prod\sigma^+(\partial_2)/\prod\sigma^+(\partial_1)\). In orthonormal bases adapted to \(\operatorname{im}\partial_2=\ker\partial_1\), the two nonsingular restrictions have determinant moduli equal to these products. Their quotient is the absolute torsion in the stated convention. A free cancelling \((1,2)\) cell pair adds a singular value \(1\) to \(\partial_2\). It preserves torsion and changes \(F_1\) whenever the old smallest positive singular value exceeded \(1\), as it does for the displayed trefoil at \(z=-1\).

## Audit 3. Gauge distance and Aomoto differential

### Operator distance — PASS on the stated quotient

Fix the graph, its labelled cells, and surjective cycle voltage. Diagonal unitary gauges act by isometries on boundary matrices, and their orbits are compact. The minimum defining \(d_{\mathrm{op}}\) is attained, composition gives the triangle inequality, and distance zero means equality of orbits. If the mark requires \(U_0e_a=e_a\), renormalize both gauges by the same scalar to enforce it.

Let minimizing gauges have vertex phases \(\phi_v\) and edge phases \(\psi_e\), and put \(\delta=d_{\mathrm{op}}\). The \(e\)-column is indexed by its labelled edge. Since \(s\ne t\), its two entries give

\[
|1-\phi_t\bar\psi_e|\le\delta,qquad
|h_e(y)-\phi_s\bar\psi_e h_e(y')|\le\delta.
\]

The first inequality gives \(|\bar\psi_e-\bar\phi_t|\le\delta\). Inserting this in the second gives the claimed \(|h_e(y)-\bar\phi_t\phi_s h_e(y')|\le2\delta\). Parallel edges have distinct columns and each has its own \(\psi_e\). Reversing a traversal conjugates the phase and preserves the error bound. Products around a fundamental cycle telescope in the vertex phases and have chord error at most \(2|V|\delta\) by the product triangle inequality. The bound \(4\|u\|_{\mathbb R/\mathbb Z}\le |e^{2\pi i u}-1|\) follows by concavity of sine on \([0,\pi/2]\). It gives \(\|\langle\gamma_i,y-y'\rangle\|_{\mathbb R/\mathbb Z}\le |V|\delta/2\).

Choose \(e_j=\sum_i m_{ji}\gamma_i\) and \(M=(\sum_j\|m_j\|_1^2)^{1/2}\). Coordinatewise triangle inequalities give \(d_{\mathbb T}(y,y')\le M\max_i\|\langle\gamma_i,y-y'\rangle\|\). This proves the lower constant \(2/(M|V|)\). In a common tree gauge the identity comparison has only chord differences. Its Frobenius norm is at most \(2\pi A d_{\mathbb T}(y,y')\), where \(A=(\sum_i|\gamma_i|^2)^{1/2}\), by taking a shortest lift of \(y-y'\). The inverse uses the column ratio \(-B_{s,e}/B_{t,e}\) to compute each cycle holonomy and then uses the integer matrix \(m\). The ratio cancels each edge phase. This inverse uses the fixed cell labels. For instance, on two parallel edges of voltages \(0,1\), swapping the columns and applying a common source phase identifies \(y\) with \(-y\) if edge permutations are allowed.

For a loop the two entries coalesce. On the wedge, independent edge phases identify coordinatewise sign changes. Subdividing each loop into two labelled edges restores the comparison. For distance to the untwisted boundary, a loop column there is zero, so \(|1-h_e(y)|\le\delta\) still gives the lower bound for that comparison. The upper bound and Audit 2's quadratic estimate give \(\operatorname{Fill}_y(e_a)\asymp d_{\mathrm{op}}([y],[0])^{-1}\), including with loops.

### First-order cap product — PROVED on homology

Let \(u=\vartheta^*\xi\in H^1(X;\mathbb C)\) and let \(s=\pm2\pi i\), with the sign fixed by the choice of monodromy or its dual. Over \(R=\mathbb C[\epsilon]/(\epsilon^2)\) the ray gives the local system with action \(g\mapsto 1+\epsilon s u(g)\). Its sequence \(0\to\mathbb C\xrightarrow{\epsilon}R\to\mathbb C\to0\) has trivial outside coefficients. In the cellular chains the boundary is \(\partial_0+\epsilon\partial'_0\). Lifting an ordinary cycle \(z\) to \(R\) and taking its boundary shows that the connecting map is \(c_\xi[z]=[\partial'_0z]\). Here the zero subscripts denote the parameter value.

To compute the same map on singular chains, choose paths from a basepoint to each point. Represent \(u\) by the cocycle on a singular edge that evaluates \(u\) on the loop formed using the two chosen paths. This is a cocycle by the triangle of a singular 2-simplex, and it evaluates as \(u\) on every loop. Use coefficients at the first vertex. Only face \(0\) requires transport. On a lifted singular simplex \(\sigma\), its first-order boundary is consequently \(\epsilon s\,u(\sigma|_{[0,1]})\,\sigma|_{[1,\ldots,k]}\). This is the Alexander–Whitney formula for cap product using the front edge. The cellular and singular homology comparisons with local coefficients commute with the connecting maps. One construction uses a coefficient-independent comparison on the universal cover, choosing lifts of relative cellular generators in the skeletal filtration and applying the same chain maps to each coefficient module. Thus \(c_\xi=s(\,\cdot\frown u)\) on cellular homology, including for presentation complexes. Its linear dual is left cup multiplication by \(su\), and \(c_\xi^2=0\) by the graded-commutative cup product.

**Hodge correction.** Write \(D(t)=(\partial_k(t),\partial_{k+1}(t)^*)\), \(H=\ker D(0)\), and let \(\Pi\) project onto \(\operatorname{im}D(0)\). For \(H\ne0\), the leading Schur complement on \(H\) is \(t^2[D'(0)|_H]^*(I-\Pi)[D'(0)|_H]+O(|t|^3)\). Indeed the block on \(H^\perp\) is invertible at zero and block elimination uses a congruence \(I+O(|t|)\). By min-max this congruence changes each \(O(t^2)\) eigenvalue by \(O(|t|^3)\). The chain identity puts the two derivative components on \(H\) in the ordinary cycles and cocycles. The range of \(D(0)\) is \(\operatorname{im}\partial_k(0)\oplus\operatorname{im}\partial_{k+1}(0)^*\). Removing it gives \((c_{\xi,k},c_{\xi,k+1}^*)\). The raw derivative can have a boundary component. If \(H=0\), the Laplacian is already positive definite in that degree.

**Degree-one scope.** Let \(b\) be the twisted \(H_1\) dimension on a sufficiently small punctured ray. This is constant there by analyticity. An elementary divisor of positive order at least two for \(\partial_2\) yields a positive eigenvalue of \(\Delta_1\) of order \(O(t^4)\). Together with the \(b\) exact zeros, the Hodge correction forces the Aomoto nullity to be at least \(b+1\). Under 1-formality, the exponential germ theorem at depth \(b+1\) would give twisted dimension at least \(b+1\) on that ray, a contradiction. Thus the degree-one obstruction holds even with nonzero generic twisted homology. This inference uses the theorem at depth \(b+1\) and applies to a ray starting at the trivial character. [Dimca–Papadima–Suciu, Theorem A](https://arxiv.org/abs/0902.1250)

**Finite replay (NUM).** Opus A's checker reported zero failures. Opus B's checker passed 21/21 checks.

**Vote.** Approve the two-paper architecture subject to Audit 1 and incorporation of the patches above.
