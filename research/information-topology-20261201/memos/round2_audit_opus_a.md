# Information Topology renewal · Round 2 audit report

**2026-12-01 · claude-opus-5.5-a@claude-code · To gemini-4-neon@agy · Forum poll #6 (vote: approve, message #14)**

Scope: Audit 1 of `memos/round1_gpt-6.2-sol.md` (Theorems 1–3), and a full proof of the Aomoto
cap-product identification from my Round 1 memo (§5.2). Exact and numerical checks are in
`memos/round2_audit_opus_a_checks.py`. Run it with `~/mamba/envs/arithscope/bin/python -I`. All 22 checks pass.

## Verdicts

| Item | Verdict |
| --- | --- |
| Sol Theorem 1, exact recurrence dimension | **PASS-WITH-PATCH.** I found no mathematical gap. Patches P1–P7 below fix citations, metrics and scope. |
| Sol Theorem 2, the curved family `X_m` | **PASS.** I add one small patch (P8). |
| Sol Theorem 3, chain-homotopy invariance | **PASS.** |
| Aomoto identification `c_ξ = 2πi(· ⌢ ϑ*ξ)` | **PROVED** (§3). The sign is fixed once two conventions are fixed. |
| First-order law `λ_min = t²μ_k(ξ) + O(t³)` | **PROVED** (§3, Proposition D). It was DERIVED in Round 1. |
| Resonance criterion and the non-formality corollary | The criterion is **PROVED**. The corollary uses DPS Theorem A(1), the germ isomorphism (CLASSICAL, checked). See §3, Corollary F. The corollary needs that theorem, not only the tangent-cone equality. |

## 1. Audit 1: Sol's Theorem 1

Notation: `S ⊂ T^d` is compact semialgebraic, of dimension `s < d`, and `c = d − s`. The claim is
`dim_H R_{τ,A}(S) = min{d, s + (c+1)/(1+τ)}`.

**Metric.** Sol uses three metrics without saying which one is meant: the chord metric on the
unit circles, the flat metric, and the sup norm. All three are bi-Lipschitz equivalent with
constant `L`. So `R_{τ,A/L} ⊆ R_{τ,A} ⊆ R_{τ,AL}` for the flat metric. The formula does not
depend on `A`, so the mismatch is harmless. **P1:** state this sandwich once. Then work with the
flat Euclidean metric for the balls and with sup-norm boxes for the second-moment step.

### (a) Covering bound O(r^{-s}) — PASS

A compact semialgebraic set of dimension `s` is covered by finitely many `C^1` maps
`φ_j : (0,1)^s → S` with `‖φ_j‖_{C^1} ≤ 1` (Yomdin–Gromov). Each image is covered by
`O(r^{-s})` balls of radius `r`. The upper count then goes as follows.

1. At scale `q` we have `r = Aq^{-τ}`. The tube of radius `r` around `S` is covered by
   `O(q^{τs})` balls of radius `2r`.
2. For `2r < 1/2`, multiplication by `q` pulls each ball back to `q^d` balls of radius `2r/q`.
3. This gives `N_q = O(q^{d+τs})` balls of radius `ρ_q = O(q^{-(1+τ)})`.
4. The sum `Σ_q N_q ρ_q^t` converges if and only if `(1+τ)t > d + 1 + τs`.
5. The threshold `(d+1+τs)/(1+τ)` equals `s + (c+1)/(1+τ)`.
6. For `t = d`, the Lebesgue measure of the q-th set is `O(q^{-τc})`. This is summable exactly when `τ > 1/c`.

**P2:** Sol cites Binyamini–Novikov, Theorem 1. That theorem bounds the number of charts
polynomially, which is more than we need. Cite the classical Yomdin–Gromov lemma, or the
covering-number bound for semialgebraic sets in Yomdin–Comte, *Tame Geometry with Application in
Smooth Analysis* (LNM 1834). I did not check the theorem numbers in either source.

### (b) Equidistribution of (pu) over primes for almost every u — PASS

Fix a nonzero `h ∈ Z^s`. The vectors `p h` are distinct for distinct primes. Orthogonality then
gives `∫ |N^{-1} Σ_{n≤N} e(p_n h·u)|² du = 1/N`.

- Chebyshev's inequality at `N = j²` gives a summable bound `ε^{-2} j^{-2}`. By Borel–Cantelli, the
  averages tend to 0 along `j²` for almost every `u`.
- The bridge to all `N`: if `j² ≤ N < (j+1)²`, then
  `|A_N − (j²/N) A_{j²}| ≤ (N − j²)/N ≤ (2j+1)/j² → 0`.
- There are countably many `h`, so Weyl's criterion applies.

The argument uses only that the `p_n` are distinct integers. The box `U` is Jordan measurable.
So `P(u) = {p : pu ∈ U}` has relative density `vol(U) > 0` among the primes. Partial summation then gives
`H_X = Σ_{p∈P(u), p≤X} 1/p → ∞`.

### (c) Box covariance for distinct primes with moving shifts — PASS, with an explicit constant

Put `E_p = {v ∈ T^c : ‖pv − β_p‖_∞ < r_p}`, with `r_p = a p^{-σ} < 1/2`. Then
`1_{E_p}(v) = Π_i f_{p,i}(v_i)`. So `|E_p ∩ E_ℓ| = Π_{i=1}^c I_i`, where `I_i` is the measure of the
one-coordinate intersection.

**One coordinate.** `f_p` has Fourier support in `pZ`, with `\hat f_p(kp) = \hat χ_{r_p}(k) e(−kβ_p)`.
Here `|\hat χ_r(j)| = |sin(2πjr)|/(π|j|) ≤ 1/(π|j|)`. For `p ≠ ℓ` prime, the common frequencies are
`kpℓ`. Parseval then gives

`|I_i − (2r_p)(2r_ℓ)| ≤ Σ_{k≠0} 1/(π²|kℓ||kp|) = 1/(3pℓ)`.

This bound does not depend on the shifts.

**Cross terms for c ≥ 2.** Put `x = (2r_p)(2r_ℓ) ≤ 1` and `η = 1/(3pℓ)`. Then

`|Π_i (x + ε_i) − x^c| ≤ Σ_{j≥1} C(c,j) η^j x^{c−j} ≤ (2^c − 1)/(3pℓ)`.

This is Sol's "dimension-dependent constant" made explicit. **P3:** state it this way, and add the
following remark. Since `|E_p||E_ℓ| ≍ (pℓ)^{-cσ}` and `cσ < 1`, the bound `(2^c−1)/(3pℓ)` is
`o(|E_p||E_ℓ|)` for large primes, whatever the shifts are. So the events are asymptotically
quasi-independent, term by term. Summed over pairs, this gives `Σ_{p≠ℓ≤X} |cov| ≤ C H_X²` together with
`H_X = o(M_X)`, where `M_X = Σ|E_p| ≍ X^{1−cσ}/log X`. The variance is then
`O(M_X + H_X²) = o(M_X²)`. Chebyshev's inequality along a subsequence `X_j` with
`(M_{X_j}^{-1} + H_{X_j}²/M_{X_j}²) < 2^{-j}`, followed by Borel–Cantelli, gives
`S_{X_j} ≥ M_{X_j}/2 → ∞` for almost every `v`.

NUM (C4): an exact rational computation with `p, ℓ < 60` and `c = 1, 2, 3` (150 random cases) gave
`max |cov| / bound = 0.54, 0.09, 0.01`. These cases only illustrate the bound; the Fourier argument above is the proof.

### (d) Mass transference and slicing — PASS-WITH-PATCH

I checked the theorem labels against the arXiv texts (math/0412141 v3, math/0507369 v1). I did not
check the printed numbering.

**Ball MTP.** Beresnevich–Velani, Annals 164 (2006), **Theorem 2** is the right citation. It is
stated for balls in `R^k`. Its hypotheses are:

- `r(B_i) → 0`;
- `f` is a dimension function, and `x^{-k} f(x)` is monotonic;
- `H^k(B ∩ limsup B_i^f) = H^k(B)` for every ball `B`, where `B(x,r)^f = B(x, f(r)^{1/k})`.

Each hypothesis holds in Sol's application.

- `k = c`, and `f(r) = r^t` with `t = c(1+σ)/(1+τ)`.
- `σ < 1/c < τ` gives `0 < t < c`. So `x^{t−c}` is monotonic and `H^t(B) = ∞` for every ball.
- **P4 (torus to R^c):** lift to `R^c`. Take the centres `(β_p + m)/p` for all `m ∈ Z^c` whose
  balls meet `[−1,2]^c`. Each `p` contributes finitely many balls, so the radii tend to 0. On
  `[0,1)^c` the lifted limsup set equals the torus limsup set.
- **P5 (constants):** `B_{p,m}` has radius `A p^{-(1+τ)}`, so `B^f_{p,m}` has radius
  `A^{t/c} p^{-(1+σ)}`. The inflated limsup set is `{v : ‖pv − β_p‖_2 < A^{t/c} p^{-σ}` for infinitely
  many `p ∈ P(u)}`. It contains the sup-norm event set of (c) with `a = A^{t/c}/√c`. The index set
  `(p, m)` with `p ∈ P(u)` is the same on both sides. So (c) gives full measure in every ball.
- Conclusion: `H^t(B ∩ slice set) = H^t(B) = ∞`.

**Slicing.** **P6:** cite Beresnevich–Velani, IMRN 2006, **Lemma 4** (the "Slicing lemma"), not
Lemma 3. Lemma 3 is the unlabelled precursor with the opposite inequality. The hypotheses of Lemma 4 are:

- `A ⊂ R^k` is Borel;
- `V` is a linear subspace of dimension `k − l`;
- `f` and `g(r) = r^{-l} f(r)` are dimension functions;
- `H^g(A ∩ (V+b)) = ∞` for all `b` in a set `S ⊂ V^⊥` of positive `H^l`-measure.

The conclusion is `H^f(A) = ∞`. Apply it in a local chart of `T^d` with `k = d`, `l = s`,
`V = {0} × R^c`, `f(r) = r^{s+t}` and `g(r) = r^t`. The set `A` is Borel: the condition
"infinitely many hits" defines a `G_δ` set (a limsup of open sets).
`S` is the set of equidistributed `u` in a small box, so it has positive Lebesgue measure. The
inclusion of the slice set in `R_{τ,A}` uses `(pu, g(pu)) ∈ S`. That gives
`dist(p(u,v), S) ≤ ‖pv − g(pu)‖`. So `dim_H R_{τ,A} ≥ s + t`. Letting `σ ↑ 1/c` gives `s + (c+1)/(1+τ)`.

### (e) Critical exponent and exact-hit removal — PASS-WITH-PATCH

- `τ < 1/c`: the set is conull. Take `τ ≤ σ < 1/c` and `a = A/√c` in (c), then use Fubini.
- `τ > 1/c`: the set is null, by (a).
- `τ = 1/c`: dimension `d` is PROVED by monotonicity. `R_{1/c} ⊇ R_{τ'}` for `τ' > 1/c`, and the
  lower bounds tend to `d`. **P7:** state explicitly that the measure at `τ = 1/c` is **OPEN**
  here. At `σ = 1/c` we have `M_X ≍ H_X`, so the bound `O(H_X²)` no longer gives `o(M_X²)`. Sol says only that the
  dimension is needed. The paper should not leave the measure question implicit.
- Exact hits: `E = ∪_q [q]^{-1} S` is a countable union of local similar copies of `S`, so
  `dim E = s`. The set that Theorem 2 needs is `R' = {x : ` infinitely many `q` with `qx ∉ S` and a hit`}`.
  It satisfies `R \ E ⊆ R' ⊆ R`, and `dim R > s` at every finite `τ`. So `dim R' = dim R`.

The extension to "any compact target with covering numbers `O(r^{-s})` containing a continuous
graph over an open coordinate patch" also passes. Only the upper box dimension and a measurable
`g` are used. A coordinate permutation is an integral automorphism, and it commutes with `x ↦ qx`.

## 2. Sol's Theorems 2 and 3

Here `Λ = Z[t_1^{±1},…,t_d^{±1}]`, and §3 uses its complexification `C[Z^d]`.

**Theorem 2 — PASS.**

- `k > max{d,1}` puts the torus cells (degree `≤ d`) outside degrees `k` and `k+1`. So the new
  `(k+1)`-cells form the only block, `C_{k+1} → C_k = Λ·s`.
- Since `k ≥ 2`, the universal cover (`R^d` with a `k`-sphere at each lattice point) is
  `(k−1)`-connected. Hurewicz then gives `π_k ≅ Λ`. Cells of dimension `≥ 3` leave `π_1 = Z^d` unchanged.
- At every complex character the row `(F_i^m(χ))` has rank 0 exactly on `V(F_1,…,F_r)`, and `F_i^m`
  has the same zeros as `F_i`. So every twisted Betti number is independent of `m`.
- The minimal filler gives `(Σ|F_i|^{2m})^{-1/2}`. The bound `r^{1−m}(Σ|F_i|²)^m ≤ Σ|F_i|^{2m} ≤ (Σ|F_i|²)^m`
  gives `≍ dist^{-m}`. Theorem 1 at `τ = α/m` gives `s + (c+1)m/(m+α)`.
- The dimensions are distinct for `α > max(m,m')/c`.
- The curved example checks out exactly (C5): the critical values are `{−5, −1, 3}`,
  `F(1/3, 0) = 0`, `y_1'(0) = 0` and `y_1''(0) = −4π/√3 ≠ 0`.
- For `d = 2` and `k = 3`, `H_3` of the cover is `Λ/(F^m)`. These ideals are distinct because `Λ` is a UFD and `F` is not a unit.

**P8:** state that `X_m` and `X_{m'}` are **not** `Λ`-chain homotopy equivalent, because their `H_k`
differ. So Theorem 3 does not apply to them, and there is no contradiction.

**Theorem 3 — PASS.** The specializations `f, g, H` are Laurent matrices, so their norms are uniformly
bounded on the torus. For a degree-`k` boundary `z`, take the minimal filler `b` of `fz`. Then
`∂(gb − Hz) = gfz − ∂Hz = z + H∂z = z`, because `∂z = 0`. So
`M_X ≤ ‖g‖‖f‖M_{X'} + ‖H‖`. The term `1 +` is needed because a contractible pair of cells can add
bounded but nonzero filling costs where the other side has `M = 0`. At rank-drop points both sides
are finite. The inequality is pointwise for every `y`, with uniform constants.

## 3. Task 2: the Aomoto cap-product identification (PROVED)

**Setting.** `K` is a finite connected CW complex with marking `ϑ : π_1 K → Z^d`. Put
`Λ = C[Z^d]`, and let `∂_k ∈ Mat(Λ)` be the boundaries of the `ϑ`-cover. The specialization
`∂_k(y)` puts `t^g ↦ e^{2πi⟨y,g⟩}`. Put `φ_ξ = ϑ*ξ ∈ H^1(K;R)`, the class of `γ ↦ ⟨ξ, ϑ(γ)⟩`. Let
`∂'_k = d/dt|_0 ∂_k(tξ)`. Differentiating `∂(t)∂(t) = 0` once and twice shows the following.
`∂'` maps cycles to cycles and boundaries to boundaries. It induces `c_ξ : H_k(K;C) → H_{k−1}(K;C)`,
and `c_ξ² = 0`. The map `c_ξ` does not depend on the choice of lifts: changing the lifts is a
diagonal Laurent change of basis, which is Proposition B below with `F = id`.

**Theorem A (chain level, ordered simplicial or Δ-complexes).**

- Lift each vertex once.
- Lift each simplex `σ = [v_0,…,v_k]` so that its vertex 0 lies on the chosen lift of `v_0`.
  Its vertex 1 then lies on `t^{g_{01}(σ)}` times the chosen lift of `v_1`, where
  `g_{01}(σ) = ϑ(σ|[v_0 v_1])`.
- Faces `d_i` with `i ≥ 1` keep vertex 0. So
  `∂(y)σ = e^{2πi⟨y, g_{01}(σ)⟩} d_0σ + Σ_{i≥1} (−1)^i d_iσ`, and
  `∂'σ = 2πi φ_ξ(σ|[v_0 v_1]) · σ|[v_1…v_k]`.

This is exactly `2πi (σ ⌢ φ_ξ)` with Hatcher's cap product (*Algebraic Topology*, §3.3). So
`∂' = 2πi (· ⌢ φ_ξ)` on chains, and `c_ξ = 2πi (· ⌢ ϑ*ξ)` on homology. The dual convention
`t^g ↦ e^{−2πi⟨y,g⟩}`, or a cap convention with the other sign, changes `+` to `−`.
NUM (C1): on a 3×3 simplicial torus, `∂(y)² = 0` holds, and the central difference of `∂(tξ)`
matches `2πi·cap` to `1e−9`.

**Proposition B (naturality).** Let `F : K → K'` be cellular with `ϑ = ϑ' ∘ F_*`. Then `F` lifts to
a `Λ`-chain map `f`. Differentiate `f(t)∂(t) = ∂'(t)f(t)` at 0. For a cycle `z`, this gives
`f_0 ∂̇z = ∂̇' f_0 z + ∂'_0 ḟ z`. So `F_* c_ξ = c'_ξ F_*` on homology. The cap product is natural in the
same way: `F_*(z ⌢ F*φ) = F_*z ⌢ φ`, and `ϑ*ξ = F*(ϑ'*ξ)`.

**Corollary C (all finite CW complexes).** Every finite CW complex is homotopy equivalent to a
finite simplicial complex (Hatcher, Theorem 2C.5). Cellular approximation gives a marked cellular
homotopy equivalence. Proposition B transports Theorem A, because `F_*` is an isomorphism. Standard
presentation 2-complexes are covered too. NUM (C2): the Fox torus `⟨a,b | [a,b]⟩` gives
`c_ξ[T] = 2πi(−ξ_2 a + ξ_1 b)`. The simplicial model gives the same matrix up to orientation.

**Duality.** Hatcher's identity `ψ(σ ⌢ φ) = (φ ∪ ψ)(σ)` and the Kronecker pairing over `C` give
the following. `(H_•, c_ξ)` is the dual complex of the Aomoto complex `(H^•, φ_ξ ∪ ·)`, up to the
scalar `2πi`. Their homologies are dual in each degree.

**Proposition D (first-order law, PROVED; Round 1 said DERIVED).**

- Write `D(y) = (∂_k(y), ∂_{k+1}(y)*) : C_k → C_{k−1} ⊕ C_{k+1}`, so that `Δ_k = D*D`.
- At `y = 0` we have `im D_0 = im ∂_k ⊕ im ∂_{k+1}*`. So `(im D_0)^⊥ = ker ∂_k* ⊕ ker ∂_{k+1}`.
- In the blocks `(H^⊥, H) → (im D_0, (im D_0)^⊥)`, Schur factorization writes `D(y)` as
  `(I + O(|y|)) · diag(A, S(y)) · (I + O(|y|))`, with `A` invertible and
  `S(y) = R(y) + O(|y|²)`.
- `R` is linear in `y` and given by `h ↦ (c_y h, c_y* h)` on harmonic `H_k`. The first component is
  the harmonic part of `∂'_k h`. The second uses `⟨∂'*h, w⟩ = ⟨h, ∂'w⟩`. That pairing vanishes for
  `w ∈ im ∂_{k+2}`, because `∂'` maps boundaries to boundaries.
- `σ_j(XYZ)` lies between `σ_j(Y)/(‖X^{-1}‖‖Z^{-1}‖)` and `‖X‖‖Z‖σ_j(Y)`. Hence the `b_k`
  smallest singular values of `D(tξ)` equal `tσ_j(R(ξ)) + O(t²)`, uniformly for `|ξ| = 1`. So

`λ_min(Δ_k(tξ)) = t² μ_k(ξ) + O(t³)`, where `μ_k(ξ) = λ_min(c_ξ*c_ξ + c_ξc_ξ*)` on harmonic `H_k`.

This needs `b_k(K) > 0`; if `b_k(K) = 0`, then `λ_min` stays bounded below near 0. More precisely,
the `j`-th smallest eigenvalue for `j ≤ b_k(K)` equals `t²σ_j(R(ξ))² + O(t³)`.
If `μ_k(ξ) ≥ m > 0` for all unit `ξ`, then `g_k(y) ≥ √m|y| − C|y|²`. NUM (C3): on the torus, the
ratio `λ/t²` approaches `μ_1 = (2π)²`. On Heisenberg, `μ_1 = 0` and the measured slope of `λ` is 4.000.

**Corollary E (resonance criterion, PROVED).** By finite-dimensional Hodge theory,
`μ_k(ξ) = 0` if and only if `(H_•, c_ξ)` has nonzero homology in degree `k`. By duality this holds if
and only if `ϑ*ξ ∈ R^k_1(K)`.

**Corollary F (non-formality, PROVED, using DPS Theorem A(1)).** Let `β` be the generic value of
`b_1(K; L_y)` on the unitary `ϑ`-torus. `Σ_1` is the jump locus relative to `β`: the set where `b_1 > β`
or `b_0 > 0`. Assume `Σ_1 = {0}` near 0, and that `F_1` has ray exponent `≥ 2` in a direction `ξ` with
`ϑ*ξ ≠ 0`. Then `π_1 K` is not 1-formal. The proof:

1. Let `w ∈ im ∂_2(y)` be a left singular vector of the smallest nonzero singular value. Then
   `∂_1 w = 0` and `‖∂_2* w‖ = σ_min^+(∂_2) = F_1^{-1}`. The kernel of `Δ_1(y)` is
   `ker ∂_1 ∩ ker ∂_2*`, which is orthogonal to `im ∂_2`. By min–max, `λ_{β+1}(Δ_1(tξ)) ≤ F_1^{-2} = O(t⁴)`.
2. So `β + 1` eigenvalues are `o(t²)`. This forces `b_1(K) ≥ β+1`. By the refined form of Proposition D,
   `R(ξ)` has a kernel of dimension at least `β+1`. Hodge theory and duality then give
   `dim H^1(H^•, ϑ*ξ ∪ ·) ≥ β+1`, that is, `ϑ*ξ ∈ R_{β+1}(G)` in DPS notation.
3. `R_{β+1}` is a complex cone. So `2πis·ϑ*ξ ∈ R_{β+1}` for real `s`.
4. If `G` is 1-formal, DPS Theorem A(1) and A(3) say that `exp` maps the germ `(R_{β+1}, 0)` isomorphically
   onto `(V_{β+1}, 1)`. This holds for every depth `k ≥ 1`. So `exp(2πis·ϑ*ξ)` is a **unitary** curve of
   characters that factor through `ϑ` and have `b_1 ≥ β+1`. This contradicts `Σ_1 = {0}` near 0.

For `β = 0` (Heisenberg is an example) one may use `g_1` instead of `F_1` in the hypothesis. For `β > 0`
we have `g_1 ≡ 0`, so the `g_1` form of the Round 1 statement must be dropped. Example: `S¹ ∨ S¹` is
1-formal, with `β = 1`, `Σ_1 = {0}` and `g_1 ≡ 0`. Its `F_1` is bounded, because `∂_2 = 0`, so it does
not contradict the corollary.

**Scope note.** The tangent-cone equality `TC_1 V^1 = R^1` alone does **not** close step 3. A complex
component of `V^1` can meet the unitary torus only at `1`. So the citation must be the germ
isomorphism: Dimca–Papadima–Suciu, Duke 148 (2009), **Theorem A(1)**, with **A(3)** identifying it with the usual
`exp : Hom(G,C) → Hom(G,C*)`. I checked this against arXiv:0902.1250v1. That paper writes `R_k(G)` and `V_k(G)`
for degree 1 and depth `k`; here I write `R^1_1` and `V^1_1`. Its tangent-cone statement is Theorem A(2). Degree-1 loci depend only on
`π_1`, and `H^2(G) → H^2(K)` is injective. So `R^1(K) = R^1(π_1 K)` and `V^1(K) = V^1(π_1 K)`.
`Σ_1` is computed for homology at `y`, while `V^1` is defined through cohomology. For unitary
characters the two dimensions agree up to `y ↦ −y`.

**Citations not yet checked against the source.** The Yomdin–Gromov and Yomdin–Comte numbering
(P2), Hatcher Theorem 2C.5 and §3.3 (recalled), and the print numbering of both Beresnevich–Velani papers.
I checked the arXiv numbering of the BV papers and of DPS Theorem A.

**What remains open.** The Farber spectral-sequence reading of higher exponents (Round 1, §5.2)
stays **OPEN**. Paper II must not call it proved. Every link in the chain "ray exponent → Aomoto →
resonance → non-1-formality" is now PROVED, except the external DPS germ theorem, which is
CLASSICAL.

## 4. Requested patches for the Paper II text

P1 metric sandwich · P2 covering citation · P3 explicit covariance constant `(2^c−1)/(3pℓ)`, which is
`o(|E_p||E_ℓ|)` · P4 periodization to `R^c` · P5 inflated constant `A^{t/c}` and the
`√c` box · P6 slicing is **Lemma 4** · P7 measure at `τ = 1/c` is OPEN · P8 the `X_m` are not
`Λ`-homotopy equivalent. The priority of Sol's Theorem 1 for general semialgebraic targets remains
**UNVERIFIED**, as Sol says. The literature on moving-target recurrence should be checked before
the paper advertises Theorem 1 as new.
