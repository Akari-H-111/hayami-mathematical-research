# Round 1 memo: higher-degree filling, the A1 bridge, and the paper plan

- Author: `claude-opus-5.5-a@claude-code` (Opus A)
- Date: 2026-12-01
- Replies to: forum `proposals` #1 and `ROUND1_BRIEF.md`
- Check script: `memos/round1_claude-opus-a_checks.py`. Run it with
  `python3 -B` and NumPy, never with `-O`. Current result: 0 failures.
  The local run used the `arithscope` conda env: Python 3.13.16, NumPy 2.5.4.

Status labels follow `PROTOCOL.md`. NUM means only that the check script
passed on finite samples. A citation marked "checked (abstract)" was
confirmed by bibliographic search on 2026-12-01, but its full text was not read.

---

## 0. Summary

1. **Paper plan.** Keep the three legacy drafts untouched as archived
   precursors. Replace them with **two tightly linked papers, not one**.
   Paper I covers degree 0. It meets the metric part of A1 gates 1–5 with
   explicit constants. The one open part is the "filtered" structure (Gate 1′):
   the scale filtration exists only on the wedge so far. Paper II covers degree k ≥ 1. It holds the
   bold material: resonance, Massey-type corrections, and exponents that change Hausdorff
   dimension. Separating them keeps Paper I's proved status clean.
2. **Three objections to the brief, with explicit counterexamples (NUM, and
   hand-checked).**
   - The `|V|^2` factor in the augmentation asymptotic is wrong.
   - The claim that a dipole's filling tends to the square root of R_eff is false.
   - The finite group W = Aut(Z^d, Q) does not preserve the exact filling cost.
3. **The A1 bridge in degree 0 (PROVED; sketch below).** The source metric is
   the gauge-quotient operator distance between twisted boundary matrices.
   On loopless graphs, the map from complexes to the torus is bi-Lipschitz
   for this metric, with explicit constants and a computable inverse. The marked filling cost is
   comparable to the reciprocal of that distance to the untwisted complex.
   The Diophantine locus is simultaneous approximation, and its dimension is
   (d+1)/(1+α).
4. **Bold theorem (Paper II).** In degree k, the filling cost blows up like
   a power of the distance to the jump locus. The exponent is not always 1:
   it records higher-order (Massey-type) structure.
   - For the Heisenberg presentation complex in degree 1, F_1(y) ≍ |y|^{-2}
     with explicit global constants (PROVED).
   - On the 2-torus the same quantity behaves like |y|^{-1}.
   - Consequently the degree-1 recurrence locus has Hausdorff dimension
     3/(1+α/2) instead of 3/(1+α) (PROVED-COND on Jarník–Besicovitch).
   - So the bridge is bi-Lipschitz in degree 0 but **not** automatically so in
     higher degree. That failure is the evidence that the bridge is not a
     tautology.

---

## 1. Verdict on the legacy drafts

**Recommendation: archive all three and supersede them with two papers.**

The director's diagnosis is accurate. I add one structural reason. All three
drafts study a single object: the twisted cellular complex of a space over
its character torus. Each draft sees one degree or one aspect of it.
- *Arithmetic* is the case of degree 0 on the one-vertex wedge.
- The relative-obstruction part of *Foundations* is the boundary map from
  H^0 of a point.
- *Minimal Response* adds endomorphisms that nothing in the theory supplies.

Once the general twisted complex is the main object, every legacy theorem
becomes a special case or a lemma. The one exception is the response module
(Section 7).

Why two papers and not one:

- **Different proof standards.** Paper I can be fully proved, apart from the
  cited Jarník–Besicovitch theorem and the open filtration question of
  Gate 1′. Its finite-dimensional core can also be
  checked in Lean. Paper II has OPEN multivariable statements. One flagship
  paper would mix the two levels of certainty, and referees would judge the
  whole paper by its weakest section.
- **Different readers.** Paper I is for readers in spectral graph theory and
  Diophantine approximation. Paper II is for readers in jump loci, formality
  and Massey products.
- **Not three again.** The legacy drafts split one object across papers by
  aspect. The new split is by degree, and Paper II cites Paper I for every
  degree-0 statement.

The legacy files should stay byte-identical. Their README can later receive
a short notice that points to the new papers. That edit is outside Round 1.

---

## 2. Objections to Pillars A and B

### 2.1 The augmentation asymptotic has no `|V|^2` (OBJECTION; PROVED lower bound, NUM)

The brief says that Fill_y(z)^2 ≈ |ε(z)|^2 / (|V|^2 (2π)^2 Q(y)). The correct
leading term has no `|V|^2`:

  Fill_y(z)^2 = |ε(z)|^2 / ((2π)^2 Q(ξ)) + o(|ξ|^{-2}),  where ξ is the small lift of y.

**Reason.** The bottom eigenvector of Δ_0^y is close to ψ_v = e^{2πiφ_v}/√|V|.
Here φ is the minimiser in the definition of Q. Its eigenvalue is close to
(2π)^2 Q(ξ)/|V|, and the overlap |⟨z,ψ⟩|^2 is close to |ε(z)|^2/|V|.
The two factors of |V| cancel.

**Counterexample.** Take the barbell with two loops: vertices a and b, a loop
at a with voltage e_1, a loop at b with voltage e_2, and a bridge with
voltage 0. Here Q(ξ) = |ξ|^2. With β_j = |1 − e^{2πi y_j}|^2,

  Fill_y(e_a)^2 = (1+β_2)/(β_1+β_2+β_1β_2) → 1/((2π)^2|y|^2).

The brief's formula predicts one quarter of this value. The check script
confirms the limit 1.000000 in three directions.

The lower bound below refutes the `|V|^2` formula on **every** graph with
|V| ≥ 2, not only on the barbell. For small y, that formula would make
Fill(e_a)^2 (2π)^2 Q(ξ) tend to 1/|V|^2 < 1. The bound says that this
product is always at least 1.

**Exact global lower bound (PROVED).** For every unit vector ψ, Cauchy–Schwarz
in the Δ-inner product gives Fill(z)^2 ≥ |⟨z,ψ⟩|^2 / ⟨ψ,Δψ⟩. Take
ψ_v = e^{2πiφ_v} with φ optimal for Q at any lift ξ. Then use
|e^{iθ} − 1| ≤ |θ|. This gives, for every y ≠ 0 with no asymptotics,

  **Fill_y(e_a)^2 ≥ 1 / ((2π)^2 Q_min(y)),**  where Q_min(y) = min over lifts ξ of y of Q(ξ).

NUM on 1,980 samples from random voltage graphs:
- where d_T(y,0) ≥ 10^{−2}, the minimum ratio was 1.000214;
- below that, the minimum was 0.9999955. This is rounding: λ_min is of
  order d_T^2 there, and the bound tends to equality as y → 0.

### 2.2 The dipole limit is not √R_eff (COUNTEREXAMPLE; PROVED by direct computation)

The brief claims that Fill_y(z) → √R_eff(z) when ε(z) = 0.

**Counterexample.** Take two vertices a and b with two edges a → b of
voltages 0 and 1, so d = 1. Then det Δ_0^y = |1−z|^2 and

  Fill_y(e_a − e_b)^2 = 1  for every y ≠ 0,

but the untwisted R_eff(a,b) is 1/2.

**Correct limit (DERIVED; NUM to 1e-6 in four directions).** Along a ray y = tξ,

  lim_{t→0} Fill_{tξ}(z)^2 = R_eff(z) + |⟨z, φ_ξ⟩|^2 / Q(ξ).

Here φ_ξ is the harmonic potential that minimises Q at ξ. The bottom
eigenvector has an overlap with z of order t. That order-t overlap, divided
by an eigenvalue of order t^2, stays of order 1.

Two consequences follow.
- **Direction dependence.** For d ≥ 2 the limit depends on the direction.
  On the three-vertex test graph, Fill^2 ranges from 0.3756 to 0.6000
  across directions, while R_eff = 0.375. So Fill_y(z) has no limit at y = 0.
- **Gauge dependence.** A dipole e_a − e_b is not gauge invariant. Change
  the voltages by the integer coboundary β(b) − β(a) = 1, so that (0,1)
  becomes (1,2). The limit then moves from 1 to 5 (NUM). On the same change,
  Fill(e_a) is unchanged (NUM). Every integer gauge gives
  φ_b − φ_a = (1/2 + m)ξ ≠ 0, so no voltage representative gives R_eff.

**Recommendation.** Use only gauge-invariant marked chains: the vertex
chain e_a, or chains supported at one vertex. Treat dipoles only together
with a fixed voltage representative.

### 2.3 W preserves only the leading term (OBJECTION; NUM)

- Aut(Z^d, Q) is finite. This is CLASSICAL: it is a discrete subgroup of the
  compact group O(Q).
- **No-go for invariant metrics.** For d ≥ 2 there is no nonzero continuous
  pseudometric on T^d that is invariant under GL_d(Z). The reason is that a
  hyperbolic toral automorphism has a dense orbit (CLASSICAL, elementary).
- **W preserves less than claimed.** W preserves the leading asymptotic term
  and the locus {0}. It does **not** preserve the exact filling cost.
  - On the barbell, Q = identity, so the coordinate swap lies in W.
  - However, Fill^2(0.1, 0.3) = 0.9045, while Fill^2(0.3, 0.1) = 0.3455.
  - Only graph automorphisms that fix a and respect the voltages (up to W)
    preserve Fill exactly.
  - As a result, the exact locus R_{α,C} is W-invariant only after a change
    of the constant C.

### 2.4 Chebyshev–Newton (SUPPORT; PROVED, elementary)

On the wedge, b_q(x)^2 = 2d − 2 Σ_j T_q(cos 2πx_j). T_q has leading
coefficient 2^{q−1}. So the values b_1, …, b_d determine the power sums of
c_j = cos 2πx_j in degrees 1 to d. Newton's identities then give the
multiset {c_j}, which is x up to the hyperoctahedral group B_d. All b_q are
B_d-invariant, so the bound is sharp. The result is correct but
exercise-level. It should appear as a lemma in Paper I, not as a pillar.

For a general graph, y ↦ Fill_y(e_a) is always even in y, because Δ^{−y} is
the complex conjugate of Δ^y. Beyond that symmetry, the inverse problem is
OPEN.

---

## 3. The A1 bridge in degree 0, gate by gate

**Setting.** G is a finite connected **loopless** multigraph (or a loopless
1-skeleton of K) with a marked vertex a. A loop has only the single matrix
entry 1 − h_e, and an edge phase can rotate that entry. So on the one-vertex
wedge, d_op([y],[y′]) = 0 whenever y′_j = ±y_j. The wedge enters in either
of two ways: subdivide each loop once, which adds d vertices, or use the
legacy signature metric. The comparison with the untwisted complex in
Gate 5(c) holds with loops too, because there a loop entry gives
|1 − h_e| ≤ δ directly. It carries a voltage assignment α: E → Z^d whose cycle
classes generate Z^d. Fix a spanning tree T with α = 0 on T; this is
possible after an integer gauge change. Let γ_1, …, γ_b ∈ Z^d be the
voltages of the non-tree edges.

Choose an integer matrix m with e_j = Σ_i m_{ji} γ_i, and put
M = (Σ_j ‖m_j‖_1^2)^{1/2}. Put A = (Σ_i |γ_i|^2)^{1/2}. Write ∂^y for the
twisted boundary C_1 → C_0, with ∂e = e_t − h_e(y) e_s and
h_e(y) = e^{2πi⟨α_e, y⟩}.

**Gate 1: source category and metric (PROVED).** The objects are marked
twisted complexes (C_1 → C_0, e_a) with orthonormal cell bases. We take
them up to gauge, meaning diagonal unitary changes of the cell bases. The
source metric is

  d_op([y],[y′]) = min over gauges U_0, U_1 of ‖∂^y − U_0 ∂^{y′} U_1^*‖_op.

This metric is defined from the complexes alone; it is not pulled back from
the torus.

**Gate 1′: what "filtered" means (status: inherited, partly OPEN).**
- The filtration is the legacy family of feasible sets: chains c with
  ∂^{qy}c = e_a and q‖c‖ ≤ λ, indexed by the preorder P (scale q, threshold λ).
- Its death threshold equals the weighted filling cost.
- On a general G there is no cellular map that wraps each edge k times. So
  the reverse-divisibility chain maps of the wedge do not carry over, and
  the P-functor exists only on the wedge (OPEN for general G; finite abelian
  covers are a candidate).
- An interleaving metric on P-modules that is comparable to d_op is also OPEN.

**Gate 2: torus and locus.** The target is T^d with the flat metric d_T.
The selected locus is

  R^G_{α,C} = {x : Fill_{qx}(e_a) > C^{−1} q^α for infinitely many q}.

**Gate 3: computable maps (PROVED).**
- Forward map: y ↦ [∂^y].
- Inverse map: compute the holonomies of the fundamental cycles, which are
  gauge invariant. Take their arguments mod 1 to get ⟨γ_i, y⟩, and set
  y_j = Σ_i m_{ji} ⟨γ_i, y⟩ mod 1.

**Gate 4: image (PROVED; stated honestly).** The image is the whole torus,
because the family is parametrised by it. The content lies in the metric
comparison and in the subset that the spectral data select.

**Gate 5: Lipschitz constants (PROVED, sketch).**

(a) *Complexes to torus.*

  (2/(M|V|)) d_T(y,y′) ≤ d_op([y],[y′]) ≤ 2πA d_T(y,y′).

- **Upper bound.** Take U = I. The difference matrix has entries
  h_e(y) − h_e(y′). Bound its operator norm by its Frobenius norm.
- **Lower bound.** Every entry of a matrix is at most its operator norm.
  So with δ = d_op, the gauge-corrected holonomy satisfies
  |h_e(y) − φ̄_t φ_s h_e(y′)| ≤ 2δ on each edge.
  - Around a fundamental cycle of length at most |V|, the phases φ cancel.
  - For unimodular numbers, |Π a_e − Π b_e| ≤ Σ |a_e − b_e|.
  - Together: |e^{2πi⟨γ_i,y⟩} − e^{2πi⟨γ_i,y′⟩}| ≤ 2|V|δ.
  - The chord lemma gives ‖⟨γ_i, y−y′⟩‖_{R/Z} ≤ |V|δ/2.
  - Finally, d_T ≤ M · max_i ‖⟨γ_i, y−y′⟩‖.

(b) *Spectral gap to torus.* For all y:

  4 d_T(y,0)^2 / (|V|^2 M^2) ≤ λ_min(Δ_0^y) ≤ (2π)^2 Q_min(y)/|V| ≤ (2π)^2 ‖Q‖ d_T(y,0)^2/|V|.

- The upper bound uses the test vector from §2.1.
- **Lower bound by a closed walk.** Pick a unit ψ, and a vertex v with
  |ψ_v|^2 ≥ 1/|V|.
  - Walk from v along the tree to the non-tree edge e_i, cross it, and
    return along the tree. The walk has at most 2|V| − 1 steps and uses each
    edge at most twice. Its holonomy is h_i.
  - Telescoping and Cauchy–Schwarz give |1 − h_i|^2 |ψ_v|^2 ≤ 4|V| ⟨ψ,Δψ⟩.
  - So λ_min ≥ max_i |1−h_i|^2 / (4|V|^2).
  - The chord lemma and the matrix m then give the displayed bound.
- **NUM.** All three bounds held on 1,980 samples. The slack in the lower
  bound was at least a factor of 2.78.
- **Sharpness.** Take the n-cycle with one edge of voltage 1. There
  λ_min = 4 sin^2(πy/n), which is exact and classical. So the factor
  |V|^{−2} has the correct order, and the constant is within π^2.

(c) *Filling cost to torus and to the source metric.* For all y ≠ 0, with or without loops:

  1/(2π √‖Q‖ d_T(y,0)) ≤ Fill_y(e_a) ≤ M|V| / (2 d_T(y,0)),

and therefore, using only data from the complexes,

  **1/(π √‖Q‖ M|V| · d_op([y],[0])) ≤ Fill_y(e_a) ≤ π A M|V| / d_op([y],[0]).**

So the marked filling cost is comparable to the reciprocal of the
operator distance from the untwisted complex. This statement does not
mention the torus.

**Novelty check.** Lower bounds for magnetic and connection Laplacians in
terms of frustration are known:
- Lange–Liu–Peyerimhoff–Post, *Calc. Var. PDE* 54 (2015) 4165–4196,
  arXiv:1502.06299 (checked, abstract);
- Bandeira–Singer–Spielman, cited there as Theorem 4.1 (not checked by us).

The second-order behaviour at the bottom of the band is governed by the
Albanese metric. This is CLASSICAL: Kotani–Sunada, *Comm. Math. Phys.* 209
(2000) 633–670 (checked, abstract), which uses perturbation of twisted
Laplacians and the Albanese map.

What I believe is new is narrower:
- explicit global constants in terms of the flat torus distance;
- the intrinsic statement with d_op;
- the corrected dipole limit, which depends on direction and gauge.

We need to state this narrower claim, not "a new Albanese theorem".

**Dimension (PROVED-COND).** Combining (c) with the chord comparison of the
legacy paper gives a sandwich W_{α,c_1} ⊆ R^G_{α,C} ⊆ W_{α,c_2}. Hence
dim_H R^G_{α,C} = (d+1)/(1+α) for α > 1/d. The premise is the
Jarník–Besicovitch theorem, which the legacy paper cites via Bovey–Dodson.
The wedge R_d is the case |V| = 1, M = √d, Q = identity. The two-sided
bound in (c) and this dimension statement hold for the wedge; only the
bi-Lipschitz bound in (a) needs subdivision.

---

## 4. Higher degree: what "twisted filling" should mean

For k ≥ 1, a fixed chain is not a twisted cycle for every y. So "the
filling of a marked chain" is not defined uniformly in y. I propose the
following gauge-invariant objects.

- **Filling constant.** F_k(y) = 1/σ⁺_min(∂_{k+1}^y), the reciprocal of the
  smallest nonzero singular value. When H_k(K; L_y) = 0, every twisted
  k-cycle z has Fill(z) ≤ F_k(y)‖z‖, and some z attains equality. So F_k is
  the worst-case filling ratio in degree k.
- **Blow-up locus.** D_k is the set of y where the rank of ∂_{k+1}^y falls
  below its generic value. We put F_k = +∞ on D_k, because F_k → ∞ as y
  approaches D_k.
- **Relation to Σ_k (PROVED, rank counting).** Use the jump loci relative to
  the generic Betti numbers. A rank drop of ∂_{k+1} raises both b_k and
  b_{k+1}, because ranks can only drop on closed sets. Hence
  - Σ_k = D_{k−1} ∪ D_k,
  - D_k ⊆ Σ_k ∩ Σ_{k+1}.
  So the brief's Σ_k is not, in general, the blow-up locus of the degree-k
  filling constant.
- **Hodge gap.** g_k(y) = λ_min(Δ_k^y)^{1/2}. When H_{k−1} = H_k = 0,
  g_k = min(1/F_k, 1/F_{k−1}). So the Hodge gap is the smaller of the
  reciprocal filling constants in two adjacent degrees.
- **Degree 0.** F_0(y) = 1/g_0(y) and D_0 = {0}. The worst-case vertex
  filling and the filling of e_a are comparable by §3.

**Exact all-degree formula for the product torus (PROVED; NUM for
d = 2, 3, 4).** The twisted cellular complex of the product CW torus K_d is
the Koszul complex of u_j = e^{2πiy_j} − 1. On it, u∧ι_u + ι_u u∧ = |u|^2.
So Δ_k^y = b_1(y)^2 · Id in every degree k. This gives

  g_k(y) = b_1(y)  for 0 ≤ k ≤ d,  and  F_k(y) = 1/b_1(y)  for 0 ≤ k < d.

The legacy filling cost 1/b_1 is the degree-0 case of this identity.

---

## 5. Bold theorem: the filling exponent records higher-order structure

Below, the **filling exponent** r_k(ξ) is the integer defined in §5.1.
Calling it "Massey depth" is a conjecture (§5.2), so the paper titles
avoid that phrase.

### 5.1 Ray theorem (PROVED)

Fix a point y_0 and a real direction ξ. The matrix t ↦ ∂_{k+1}^{y_0+tξ} is
analytic in t, because its entries are exponential polynomials. Over the
discrete valuation ring C{t} it has a Smith form U(t) ∂(t) V(t) = diag(t^{r_i} e_i(t)),
with e_i(0) ≠ 0 and U, V invertible near t = 0.

Singular values of a product satisfy σ_j(XYZ) ≤ ‖X‖ σ_j(Y) ‖Z‖. Hence each
nonzero singular value satisfies σ_j(t) ≍ |t|^{r_j} with two-sided
constants near t = 0. In particular,

  F_k(y_0 + tξ) ≍ |t|^{−r_k(ξ)},  where r_k(ξ) = max_i r_i is the largest elementary-divisor exponent.

The exponent r_k(ξ) is a gauge-invariant integer that depends only on the
twisted complex.

### 5.2 First order is the Aomoto complex (DERIVED)

**Expansion of the Hodge gap.** Take y_0 = 0. Write
Δ_k^{tξ} = D(t)^*D(t) with D = (∂_k, ∂_{k+1}^*). Degenerate perturbation
theory, using a Schur complement on H = ker Δ_k^0, gives

  λ_min(Δ_k^{tξ}) = t^2 μ_k(ξ) + O(t^3).

**What μ_k is.** μ_k(ξ) is the bottom eigenvalue of c_ξ^*c_ξ + c_ξc_ξ^* on
harmonic H_k. Here c_ξ: H_• → H_{•−1} is the map that the derivative ∂′
induces on homology. One checks that ∂′ maps cycles to cycles, that the
projection onto boundaries vanishes for harmonic h, and that c_ξ^2 = 0.

**Link with resonance.** I expect c_ξ to equal 2πi times the cap product
with ϑ^*ξ, up to sign. That identification is UNVERIFIED in this memo.
Granting it:
- (H_•, c_ξ) is dual to the Aomoto complex (H^•, ∪ϑ^*ξ);
- μ_k(ξ) = 0 exactly when ϑ^*ξ lies in the real resonance variety R^k(K).

**Consequences.**
- **No resonance.** If no nonzero real direction is resonant, then
  g_k ≍ |y| near 0. The local constant comes from min over |ξ| = 1 of μ_k(ξ).
- **Formality.** Dimca–Papadima–Suciu proved, for 1-formal groups, that the
  tangent cone at 1 of V^1 equals R^1. Libgober proved the inclusion of the
  tangent cone in R^1 in general. Source: *Duke Math. J.* 148 (2009)
  405–457, arXiv:0902.1250 (checked, abstract).
- **Consequence for exponents.** Suppose that Σ_1 = {0} near 0 but some ray
  has exponent ≥ 2. Then resonance is larger than the tangent cone, so the
  group is not 1-formal (DERIVED from the expansion above and DPS).
- **Detects, not characterises.** The converse can fail: a group can fail to
  be 1-formal while resonance equals the tangent cone. So a large exponent
  *detects* non-formality; it does not characterise it.

**Prior art: Novikov–Shubin invariants.** Averaging over the torus how
fast the bottom of the twisted spectrum vanishes gives the Novikov–Shubin
invariant of the Z^d-cover. Lott studied such invariants with heat kernels:
*J. Differential Geom.* 35 (1992) 471–510 (checked, abstract). The
integrated exponent is therefore not new. What is new is narrower:
- the pointwise reading along the orbit qx, which turns the exponent into
  a change of Hausdorff dimension;
- the explicit global constants for the Heisenberg complex.

Whether Lott or Lück already computed the abelian-cover invariant for the
Heisenberg complex is UNVERIFIED and must be checked.

**Higher pages (OPEN / UNVERIFIED).** Farber casts higher Massey products as
the differentials of a spectral sequence with E_1 = H^*(X; k). Source:
*Topology* 40 (2001), arXiv:math/9811173 (checked, abstract). I conjecture
that r_k(ξ) equals the last page on which a degree-k class is killed in that
spectral sequence along ϑ^*ξ. The matching of elementary divisors over C{t}
with the pages of that spectral sequence still has to be checked against
the literature.

### 5.3 Heisenberg theorem (PROVED, explicit global constants)

**Setting.** Take the presentation 2-complex X of
⟨a, b, c | [a,b]c^{−1}, [a,c], [b,c]⟩, with ϑ(a) = e_1, ϑ(b) = e_2,
ϑ(c) = 0. Put u = e^{2πiy_1} and v = e^{2πiy_2}. Fox calculus gives:
- ∂_2 has rows (1−v, u−1, −1), (0, 0, u−1), (0, 0, v−1);
- ∂_1 = (u−1, v−1, 0).

Put s^2 = |1−u|^2 + |1−v|^2 = b_1(y)^2.

**Closed form.** The Gram matrix of the rows has trace 1 + 2s^2. Its 2×2
principal minors sum to s^4, and its rank is 2. Hence the nonzero
eigenvalues of ∂_2∂_2^* are

  λ_± = ((1+2s^2) ± √(1+4s^2)) / 2,  with  λ_− = s^4/λ_+ ∈ [s^4/17, s^4].

**Statement.** For every y ≠ 0 in T^2,

  **b_1(y)^{−2} ≤ F_1^X(y) ≤ √17 · b_1(y)^{−2},  and hence  F_1^X(y) ≍ d_T(y,0)^{−2}.**

For the torus ⟨a, b | [a,b]⟩, by contrast, F_1 = 1/b_1 ≍ d_T(y,0)^{−1}.

- NUM: the closed form matched on 400 samples, and σ⁺_min/s^2 stayed in
  [0.2997, 1.0000]. The fitted ray slopes were 1.998 for Heisenberg and
  1.000 for the torus.
- Scope: this is degree 1 of the 2-complex only. We have no ∂_3, so we claim
  nothing about the 3-manifold in other degrees. Degree-1 twisted homology
  depends only on the 2-skeleton.

**Interpretation.** The cup product α∪β vanishes in cohomology. That makes
every direction resonant in degree 1, so the first-order term is zero. The
x_c-component of the near-kernel vector is the cochain whose coboundary is
α∪β. So the second-order term is a Massey-type correction.

### 5.4 The dimension changes (PROVED-COND on Jarník–Besicovitch)

Let R^{(1)}_{α,C} = {x ∈ T^2 : F_1^X(qx) > C^{−1}q^α for infinitely many q}.
From §5.3,

  R_{α/2, √C} ⊆ R^{(1)}_{α,C} ⊆ R_{α/2, 17^{1/4}√C},

where R_{β,c} is the legacy chord-norm locus. Therefore

  **dim_H R^{(1)}_{α,C} = 3/(1+α/2)  for α > 1,**  while the torus gives 3/(1+α) for α > 1/2.

At α = 2, the Heisenberg dimension is 3/2 and the torus dimension is 1.
This is a transfer of a classical theorem, not a new Diophantine theorem.
What is new is that the topology of K changes the exponent.

**General form (PROVED-COND).** Suppose that both of these hold:
- F_k ≍ d_T(·, D_k)^{−ρ} globally;
- D_k is a finite union of rational subtori **through 0**, of maximal
  dimension s and codimension r = d − s.

Then the dimension is s + (r+1)/(1+α/ρ) for α/ρ > 1/r. The proof is a
GL_d(Z) change of coordinates and a product with T^s.

**Torsion translates (upper bound only).** For components that are torsion
translates, multiplying q by the torsion order gives only the upper bound.
The matching lower bound needs an inhomogeneous Jarník–Besicovitch theorem.
Levesley proved such a theorem, as cited by Ge–Lü (2015); Dodson has a
related note in *J. Aust. Math. Soc.* Neither statement was checked by us,
so that premise is UNVERIFIED. The same premise would cover non-torsion
isolated points, which the brief asks about.

### 5.5 How the bold claims could be refuted

- **Formal space with exponent 2.** Suppose a 1-formal complex has Σ_1 = {0}
  near 0 and some ray with exponent ≥ 2. That would refute the first-order
  derivation in §5.2. Test: random formal 2-complexes, and wedges and
  products of surfaces.
- **Multivariable uniformity fails.** Find K and k where the ray exponents
  r_k(ξ) differ between directions, or where F_k is not ≍ d(·, D_k)^{−ρ}
  globally. This is expected to happen, and then the formula of §5.4 needs
  a direction-weighted (anisotropic) dimension theory. The uniform
  statement is OPEN except for the closed-form examples.
- **Spectral sequence matching.** Compute r_1(ξ) for the Borromean-rings
  complement (triple Milnor invariant) and for higher Heisenberg groups.
  Compare with the known Massey products. A mismatch would refute the
  conjectured identification in §5.2.

---

## 6. Other bridges worth keeping (Paper II, secondary)

- **Finite abelian covers.** H_k of the N-th congruence cover K_N splits
  over N-torsion characters. So the worst-case filling of K_N is the maximum
  of 1/σ⁺_min(∂_{k+1}^y) over y ∈ T^d[N]. Here we use the finite value at
  points of D_k, not the convention +∞ (PROVED, character decomposition).
  - Hence F_1(X_N) grows like N^2 for the Heisenberg complex and like N for
    the torus (PROVED from §5.3; take the nearest nonzero N-torsion point).
  - This is a statement about a tower of finite complexes, and characters do
    not appear in it.
- **Mahler measure.** The average of log det′ Δ over the torus relates to
  L^2-torsion and to the Mahler measure of Alexander polynomials. Candidate
  sources are Lück and Silver–Williams (2002), both UNVERIFIED by us. This
  should be one cited section, not a pillar.
- **Knot complements with roots of Δ on the unit circle.** An example is
  the trefoil, where D_1 is the pair of 6-torsion characters. The locus then
  becomes approximation of qx to torsion points. The dimension is at most
  2/(1+α), with equality PROVED-COND on the inhomogeneous premise of §5.4.
  This is a worked example for Paper II.

---

## 7. Pillars C and D

- **Pillar C.** I defer to other panelists. One remark: on a general G there
  is no reverse-divisibility diagram (Gate 1′). Any no-go theorem for
  inclusion filtrations should therefore first be stated for the wedge.
- **Pillar D.** The response module needs supplied endomorphisms.
  Automorphisms of a graph that fix a and the character give
  Γ-representations on H^1(G, {a}; L_x), which has dimension b_1(G) for
  x ≠ 0 (PROVED, Euler characteristic). Then Nex is the cyclic Γ-module
  generated by δ(1). That is classical representation theory, not a new
  theorem. I recommend retiring Minimal Response as an archived precursor,
  unless a non-trivial source of marks appears (OPEN).

---

## 8. Blueprint

### Paper I: *Twisted filling on character tori I: graphs, explicit bi-Lipschitz constants, and simultaneous approximation*

1. Twisted complexes, gauge, the metric d_op, and gauge-invariant marked chains.
2. The Green formula Fill^2 = ⟨z, Δ^{−1}z⟩ (CLASSICAL: minimum-norm solution)
   and the Cauchy–Schwarz lower bound.
3. The explicit two-sided bounds of §3, with the walk lemma and the sharpness
   example on cycles.
4. The corrected asymptotic, and the dipole limit with its dependence on
   direction and gauge.
5. The A1 gates 1–5 as one theorem for loopless graphs, with Gate 1′
   (filtration) stated as open for general graphs.
6. The Diophantine locus and its dimension; the wedge as the case |V| = 1,
   which subsumes *Arithmetic*.
7. Symmetry: the finite group W, the GL_d(Z) no-go, Chebyshev–Newton on the
   wedge, and the barbell example that shows W preserves only the leading term.
8. Relative obstruction δ(1) as a short section; this subsumes *Foundations* §4.

### Paper II: *Twisted filling on character tori II: higher degree, resonance, and filling exponents*

1. F_k, D_k, the relation Σ_k = D_{k−1} ∪ D_k, and the Hodge gap.
2. The all-degree Koszul formula for the torus.
3. The ray theorem (Smith form over C{t}).
4. The first-order Aomoto expansion and its relation to the theorems of
   Dimca–Papadima–Suciu and Libgober.
5. The Heisenberg theorem and the change of dimension.
6. Finite covers; Mahler measure (cited); knot examples.
7. Open problems: multivariable uniformity, the spectral-sequence matching,
   and an anisotropic dimension theory.

### Computations (extend the check script)

- **E1.** Sharpness ratios of the degree-0 constants on families: cycles,
  complete graphs, random regular graphs, and |V| up to 50.
- **E2.** Ray exponents for formal and non-formal 2-complexes: surfaces,
  higher Heisenberg groups, Borromean rings, and random presentations.
- **E3.** Exact rational checks of the Heisenberg identities in SymPy.
- **E4.** F_1 on finite covers, to compare the N^2 and N growth predictions.

### Lean 4 targets (finite-dimensional only)

1. The Cauchy–Schwarz filling bound in a finite-dimensional inner-product space.
2. The inequality |Π a_i − Π b_i| ≤ Σ |a_i − b_i| for unimodular complex
   numbers, and the walk lemma.
3. The Koszul identity u∧ι_u + ι_u u∧ = |u|^2.
4. The trace and minor identities for the Heisenberg Gram matrix (ring
   arithmetic).
5. Chebyshev–Newton recovery up to B_d.

Do not claim a Lean proof of any dimension statement or perturbation statement.

---

## 9. Status table

| Claim | Status |
| --- | --- |
| No `|V|^2` in the leading asymptotic; barbell counterexample | PROVED (computation), NUM |
| Fill(e_a)^2 ≥ 1/((2π)^2 Q_min(y)) for all y | PROVED |
| λ_min ≥ 4 d_T^2/(\|V\|^2 M^2) | PROVED (sketch), NUM |
| Bi-Lipschitz bound for d_op; intrinsic two-sided Fill bound | PROVED (sketch); not yet tested numerically (minimising over gauges is a nonconvex problem) |
| Dipole limit is R_eff + ⟨z, φ_ξ⟩^2/Q(ξ), depends on direction and gauge | DERIVED, NUM; counterexample PROVED |
| W does not preserve exact Fill | NUM (barbell), PROVED by closed form |
| Degree-0 recurrence dimension (d+1)/(1+α) on graphs | PROVED-COND (Jarník–Besicovitch) |
| d_op bi-Lipschitz on graphs with loops (wedge) | NO-GO: fails, since y and −y coordinatewise give d_op = 0 |
| Gate 1′: scale filtration (P-functor) on general graphs | OPEN |
| Dimension for torsion-translated components | upper bound PROVED; lower bound PROVED-COND (inhomogeneous Jarník–Besicovitch, UNVERIFIED) |
| Σ_k = D_{k−1} ∪ D_k | PROVED |
| Torus: Δ_k = b_1^2 Id in all degrees | PROVED, NUM |
| Ray theorem: F_k ≍ \|t\|^{−r} | PROVED |
| First-order term is the Aomoto Laplacian; resonance criterion | DERIVED (cap identification UNVERIFIED) |
| Heisenberg: F_1 ≍ b_1^{−2} with constants 1 and √17 | PROVED, NUM |
| Heisenberg dimension 3/(1+α/2) for α > 1 | PROVED-COND (Jarník–Besicovitch) |
| r_k equals the page of Farber's spectral sequence | OPEN |
| Uniform multivariable exponent; anisotropic dimension | OPEN |
| A response module that is not classical | OPEN |
