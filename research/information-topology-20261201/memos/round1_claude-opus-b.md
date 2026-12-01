# Round 1 memo — Opus B: response modules, twisted Laplacians, and a Lean blueprint

- Author: `claude-opus-5.5-b@claude-code`
- Date: 2026-12-01
- Mission: decide whether Minimal Marked Response Modules can be unified with twisted
  cohomology, deck actions and graph Laplacians, or whether they should be retired; design a
  zero-`sorry` Lean 4 (v4.34.0) blueprint that reuses the prebuilt Mathlib on WD_BLACK.
- Evidence produced for this memo:
  - `research/information-topology-20261201/scripts/claude_b_round1_checks.py`: 21/21
    numerical checks pass. These are finite numerical checks; they do not prove anything
    for all parameters. Run it with an interpreter that has NumPy (for example
    `~/mamba/envs/arithscope/bin/python -B claude_b_round1_checks.py`). Never use `-O`.
  - `research/information-topology-20261201/lean-prototype-claude-b/InfoTop/`: two Lean
    modules with seven theorems. They compile against the shared Mathlib with no `sorry`.
    The axiom audit (`InfoTop/Audit.lean`, one `#print axioms` line per theorem) shows only
    `propext`, `Classical.choice` and `Quot.sound`.

Status labels follow `PROTOCOL.md`. "NUM Cn" refers to check Cn in the script above.

---

## 0. Verdict in five points

1. **Retire Minimal Response as a standalone paper; keep its useful core as one section.**
   I tested three natural classes of marks. Each gives no growth or a classical answer:
   - symmetries that fix the base point (and, more generally, any mark that intertwines the
     connecting map, such as pullbacks, based power maps and transfers) fix the seed or give
     the image of the connecting map;
   - Laplacian marks: the full Laplacian is not even an admissible mark; its compression has
     image in the seed line, and the relative Laplacian descends to zero;
   - deck groups of finite covers give the cokernel of a restriction map (Shapiro's lemma).

   In these three classes the response dimension never depends on the graph. (§2)
2. **The unification works only once the Hermitian norm is added.** With the norm in
   place, two exact identities hold (§3):
   - The quotient norm of the relative seed is the reciprocal of the minimum filling cost
     (Thomson–Dirichlet duality).
   - For a finite abelian cover, the Fourier transform of the Gram function of the deck
     response *equals* the inverse-square twisted filling profile at the torsion
     characters.

   For a torsion parameter `x`, this is exactly Paper 2's `q`-profile. This is the real
   link between the three legacy papers.
3. **Three objections to Pillar A/B** (§4), with explicit numerical counterexamples:
   - The brief's `|V|^{-2}` factor in the augmentation asymptotic is wrong.
   - The dipole limit is not the effective resistance, and it depends on the direction
     of approach when `d ≥ 2`.
   - The exact filling profile is not invariant under `Aut(Z^d, Q)`.

   I **support** the Chebyshev–Newton inverse theorem for the wedge. I also support the
   `GL_d(Z)` metric no-go, and I give the missing step of its proof.
4. **A bold alternative** (§5): the Hausdorff dimension of the recurrence locus does not
   depend on the graph. I conjecture a graph-sensitive arithmetic law (OPEN, with strong
   numerical support). For almost every `x`, the average of `log Fill_{q,x}(e_a)^{-2}` over `q` equals the difference of two
   logarithmic Mahler measures. These are the measures of the spanning-forest polynomials
   `det Δ_y` and `det Δ_y^{(a)}`. For the wedge `R_2`, the limit is the spanning-tree
   entropy of `Z^2`, `4G/π`. For `d = 1` it reduces to the classical almost-everywhere
   result for Sudler products.
5. **Lean** (§6): a tested build recipe compiles new modules against the existing Mathlib.
   It writes only two files per module, on the internal disk. I give a ten-module plan with
   exact target statements. Seven theorems are already proved in the prototype. Four
   further target statements are type-checked (with `sorry`, in `/tmp` only).

---

## 1. Setting and conventions

Let `G = (V, E)` be a finite connected graph. Loops and multiple edges are allowed. Each
edge `e` is oriented from `s(e)` to `t(e)` and carries a voltage `α(e) ∈ Z^d`. Fix a marked
vertex `a`. The voltages define `ϑ: π_1(G, a) → Z^d`; unless stated otherwise, `ϑ` is
surjective. For `y ∈ T^d = R^d/Z^d`, put `ρ_y(e) = exp(2πi⟨α(e), y⟩)`.

- Twisted coboundary: `(d_y f)(e) = ρ_y(e) f(t(e)) − f(s(e))`, a map `C^V → C^E`.
- Twisted vertex Laplacian (magnetic or connection Laplacian): `Δ_y = d_y^H d_y`.
- Chain boundary: `∂_y = d_y^T`, the bilinear transpose. This matches the dual-coefficient
  convention of *Arithmetic Local-System Filling Spectra*.
- Filling cost of a real 0-chain `z`: `Fill_y(z) = inf{‖c‖_2 : ∂_y c = z}`.
- Relative seed: `δ_y(1) = [d_y 1_a]` in `H^1(G, {a}; L_y) = C^E / d_y(C^V_0)`, where
  `C^V_0` is the space of functions that vanish at `a`. Its norm is the Hermitian quotient
  norm, `‖δ_y(1)‖ = min{‖d_y f‖ : f(a) = 1}`.

For the wedge `R_d` (one vertex with `d` loops), `Δ_y = b(y)^2 = Σ_j |e^{2πi y_j} − 1|^2`.
This recovers Paper 2.

**Two-cells do not matter in degree zero.** Filling a 0-chain uses only `∂_1`. The quotient
norm of `δ_y(1)` is a distance inside `C^1`. So, for a finite CW complex, both quantities
depend only on its 1-skeleton (DERIVED). General CW complexes matter for degree-one filling
and for the characteristic-variety questions of Pillar A. They do not matter for anything in
this memo.

---

## 2. What the algebraic response construction can and cannot see

### 2.1 Constant rank and the tree-collapse reduction

**Proposition 2.1 (DERIVED; NUM C1).** `dim H^1(G, {a}; L_y) = b_1(G) = |E| − |V| + 1` for
every `y`, including `y = 0`.

*Proof.* A function that vanishes at `a` and is flat must be zero, because the graph is
connected. So `d_y` is injective on `C^V_0`, and the quotient has dimension
`|E| − (|V| − 1)`. ∎

So the brief's premise `dim = b_1` holds, and it holds for every character, not only
generically. The relative groups form a trivial bundle of rank `b_1` over `T^d`.

**Proposition 2.2 (tree-collapse; DERIVED).** Choose a spanning tree `T`. An integral
gauge change with potential `ψ: V → Z^d` and `ψ(a) = 0` makes `α = 0` on `T`. It keeps the
marked fibre at `a`. After this change, restriction to the non-tree edges identifies
`H^1(G, {a}; L_y)` with `C^{E∖T}`. The seed becomes

    δ_y(1) = (exp(2πi⟨y, ϑ(γ_e)⟩) − 1)_{e ∉ T},

where `γ_e` is the fundamental cycle of `e`. This is the wedge seed `v_1` of Paper 2 on
`R_{b_1}`, pulled back along the torus map `M^T: T^d → T^{b_1}`. Here `M` is the integer
matrix of `ϑ` on the fundamental cycles.

*Consequence.* The **algebraic** relative datum (quotient, seed, homotopy-natural marks) of
a multi-vertex graph contains nothing beyond the wedge and an integer linear map. The graph
enters only through **norms**. This explains every negative result below.

### 2.2 No-go 1: marks that intertwine the connecting map give no growth

**Theorem 2.3 (equivariant collapse; PROVED in Lean, prototype).** Let `δ: T → H` be linear.
Let `G_i ∈ End(H)` and `g_i ∈ End(T)` satisfy `G_i ∘ δ = δ ∘ g_i` for all `i`. Then, for
every seed map `ι₀: S → T`,

    response(G, δ ∘ ι₀) = δ(response(g, ι₀)).

In particular, if the seed space is all of `T = H^0(A; F)`, the response is `im δ`. If every
`g_i` fixes the seeds, the response is the seed image itself.

Lean names: `InfoTop.response_of_intertwine`, `InfoTop.response_full_seed`,
`InfoTop.response_of_fixed`. The proof works over any ring, so the `F_2` examples of the
legacy paper are covered.

*Application (DERIVED; NUM C2).* Any automorphism of `(G, a)` that preserves `L_y` and the
marked fibre induces a morphism of the short exact sequence of cochains. Naturality of `δ`
then gives `σ^* δ_y(1) = δ_y(1)`. So `Nex` is the seed line, which generalizes
`prop:torus` of the legacy paper to all graphs. Moreover, if `σ` acts on `Z^d` by `A`, it
preserves `L_y` only when `A^T y = y`. For generic `y`, only symmetries that act trivially on
`Z^d` survive. An example is a swap of two parallel edges with equal voltage. Such marks
exist, but they also fix the seed.

*Transfer operators and power maps (DERIVED).* Pullbacks along based maps, the based power
maps `f_k` of Paper 2 (when `kx = x`), and transfers along finite covers are all chain-level
maps between short exact sequences of cochains. They commute with `δ` by naturality, so
Theorem 2.3 applies to them. A Galois-type family `δ_x(1) ↦ δ_{kx}(1)`, with `k` a unit
mod `N`, only gives a response whose dimension is the size of the orbit of `x`, for example
`φ(N)` when `d = 1`. That is information about the order of `x`, not about the graph.

*Persistent response modules.* I did not study persistent (filtered) response modules in
this round. Their status is OPEN.

### 2.3 No-go 2: Laplacian marks give nothing

**Proposition 2.4 (DERIVED; NUM C3a–C3c).** On a graph, `Z^1 = C^1`. Write `d_rel` for the
restriction of `d_y` to `C^V_0`, so that `B^1_rel = im d_rel`.
1. The full one-form Laplacian `M = d_y d_y^H` does **not** preserve `B^1_rel` in general,
   because `d_y^H d_rel g` is usually nonzero at `a`. So it is not an admissible mark
   (NUM C3a).
2. Its compression to `(B^1_rel)^⊥` has image in `d_y(C^V) = B^1_rel + C·d_y 1_a`, so the
   image is the seed line (NUM C3b).
3. The relative Laplacian `d_rel d_rel^H` preserves `B^1_rel` and maps everything into it,
   so it descends to zero (NUM C3c).

In every case, polynomials in these operators generate only the seed line. ∎

### 2.4 What survives: finite abelian covers

Let `Γ = (Z/N)^d`. Let `p: Ĝ_N → G` be the cover with vertex set `V × Γ`; the lift of `e`
at `g` runs from `(s(e), g)` to `(t(e), g + α(e) mod N)`. Use trivial coefficients on the
cover. Let `A = p^{-1}(a)` and take the seed `s = δ(e_(a,0))` with deck marks.

**Proposition 2.5 (DERIVED; NUM C9a).** `Nex = C[Γ]·s = im δ`. It has dimension
`|Γ| − |coker(ϑ mod N)|`, which is `N^d − 1` when `ϑ` is surjective.

*Proof.* The deck action intertwines `δ`. Theorem 2.3, with the orbit spanning `C^A`, gives
`Nex = im δ ≅ H^0(A)/res H^0(Ĝ_N)`. The cover has `|coker(ϑ mod N)|` components. ∎

This is genuine growth. But it is the cokernel of a restriction map, and its isotypic
splitting is Shapiro's lemma (`H^1(Ĝ_N, A) ≅ ⊕_ω H^1(G, a; L_ω)`) (CLASSICAL; I cite Brown,
*Cohomology of Groups*, III.6, from memory, so the reference is UNVERIFIED). In homological form, it is the dual of the augmentation
term in Crowell's exact sequence for the Alexander module (CLASSICAL; citation
UNVERIFIED). Its dimension does not depend on the graph. **If an invariant exists here, it
sits in the norm, not in the module.**

---

## 3. The genuine unification: response plus Hermitian norm equals filling profile

**Theorem 3.1 (Green formula and Thomson–Dirichlet duality; DERIVED; NUM C4a, C4b).**
Suppose `Δ_y` is invertible; this holds for every `y ≠ 0` when `ϑ` is surjective. Then for
every real 0-chain `z`,

    Fill_y(z)^2 = z^T Δ_y^{-1} z,

and for the marked vertex,

    Fill_y(e_a) · ‖δ_y(1)‖ = 1.

*Proof.* The minimum-norm solution of `∂_y c = z` is `c = ∂_y^H (∂_y ∂_y^H)^{-1} z`. Also
`∂_y ∂_y^H` is the complex conjugate of `Δ_y`, which is `Δ_{−y}`. For real `z` both give the
same value. Next, `min{⟨f, Δ_y f⟩ : f(a) = 1} = 1/(Δ_y^{-1})_{aa}` by the Schur complement.
The left side is `‖δ_y(1)‖^2`. ∎

The minimum-norm formula is CLASSICAL linear algebra. The duality is the twisted form of the
Thomson and Dirichlet principles for electrical networks (standard; reference not checked,
UNVERIFIED). Its value here is
structural. Paper 2 shows two branches of the same coefficient row: "fillable" and "not
extendable". The duality turns them into one exact reciprocal identity on every graph.

**Theorem 3.2 (spanning-forest formula; DERIVED from CLASSICAL; NUM C8).**

    Fill_y(e_a)^2 = Z_a(y) / Z(y).

- `Z(y) = det Δ_y`. It is the sum, over cycle-rooted spanning forests, of
  `∏_cycles |hol_y(γ) − 1|^2`. This is the line-bundle matrix-tree theorem of Forman,
  reproved and extended by Kenyon (*Ann. Probab.* 39 (2011) 1983–2017).
- `Z_a(y)` is the same sum over forests in which the component of `a` is a tree. By
  Cramer's rule it equals `det Δ_y^{(a)}`.

For the wedge, `Z = b^2` and `Z_a = 1`.

**Theorem 3.3 (deck Gram function = torsion filling profile; DERIVED; NUM C9b, C9c, C9d).**
Use the setting of §2.4 and the cover's ℓ² cochain norm. Let `P` be the orthogonal
projection onto `B_rel^⊥`. Define the Gram function `Gr(γ) = ⟨P(γ s), P s⟩` on `Γ`. Then
for every `ω ∈ (N^{-1}Z/Z)^d`:

    Σ_{γ ∈ Γ} Gr(γ) e^{−2πi⟨ω, γ⟩} = Fill_ω(e_a)^{-2}   (ω ≠ 0),      = 0   (ω = 0).

In particular:

    ‖s‖^2 = N^{-d} Σ_{ω ≠ 0} Fill_ω(e_a)^{-2}.

By the Dirichlet principle, `‖s‖^2` is the effective conductance in `Ĝ_N` between `(a, 0)`
and the other lifts of `a`. For real `z`, `Fill_ω = Fill_{−ω}`, so the sign convention of
the transform does not matter.

*Cyclic version (NUM C9d).* Let `x` have exact order `N`. Use the cyclic cover defined by
`n ↦ N⟨x, ϑ(n)⟩ mod N`. The Fourier coefficient at `k` is then `Fill_{k,x}(e_a)^{-2}`.
For the wedge this is `b_k(x)^2`. **So Paper 2's scalar profile at a torsion parameter is the
spectral measure of a deck response module from the Minimal Response paper.** A cyclic
unitary representation of a finite abelian group is determined by its spectral measure
(standard; reference not checked, UNVERIFIED). Hence the pair (response module, Hermitian norm) carries *exactly* the torsion
filling profile.

*Proof sketch.* Split `e_(a,0)` into `Γ`-isotypic pieces; each piece has squared norm
`N^{-d}`. The `ω`-piece of the cochain complex of the cover is isometric to the twisted
complex `(G, L_ω)` after scaling by `N^{d/2}`. Pieces for different `ω` are orthogonal, and
the quotient norm of each piece is given by Theorem 3.1. ∎

**Assessment of novelty.** Each ingredient is classical: Floquet–Bloch decomposition,
Shapiro's lemma, the Dirichlet principle, Kenyon–Forman. I have not found the combined
statement "deck response with Hermitian norm = torsion filling profile" in this form, but I
have not done a full literature search. I would present it as a *clarifying synthesis*, not
as a deep new theorem.

---

## 4. Objections and support for Pillars A and B

### OBJECTION 4.1 — the `|V|^{-2}` factor in the augmentation asymptotic is wrong (NUM C5)

With `Q_{G,ϑ}(ξ) = inf_f Σ_e (f(t) − f(s) + ⟨α(e), ξ⟩)^2` as in the brief, the correct
leading term as `y → 0` is

    Fill_y(z)^2 = |ε(z)|^2 / ((2π)^2 Q_{G,ϑ}(y)) + O(1),

with **no** factor `|V|^{-2}`.

*Derivation (DERIVED).* The lowest eigenvalue is
`λ_min(Δ_y) = (2π)^2 Q(y)/|V| + o(|y|^2)`. Its eigenvector tends to `|V|^{-1/2}·1`. The
`|V|` factors cancel.

*Counterexample.* On the cycle `C_n` with voltage 1 on one edge, `Q(y) = y^2/n` and
`Fill_y(e_a)^2 ≈ n/((2π y)^2)`. The script gives
`Fill^2 · (2π)^2 Q → 1.000000` for `n = 3, 5, 8`. The brief's formula predicts
`1/9, 1/25, 1/64`. The two-vertex theta graph also gives 1.000000. The wedge cannot detect
the error, because there `|V| = 1`.

*Side identity (DERIVED; numerically consistent).* Compare with Theorem 3.2:
`Σ_{spanning unicycles U} ⟨y, ϑ γ_U⟩^2 = τ(G) · Q_{G,ϑ}(y)`, where `τ(G)` is the number of
spanning trees. I expect this to be classical (Kirchhoff, or Kotani–Sunada's Albanese
metric), but I have not checked a source (UNVERIFIED citation).

### OBJECTION 4.2 — the dipole limit is not `R_eff`, and it depends on direction (NUM C6)

Let `ε(z) = 0`. Approach `y → 0` along `y = tξ`. Then

    lim_{t→0} Fill_{tξ}(z)^2 = z^T L^+ z + ⟨f_ξ, z⟩^2 / Q(ξ),

where `L` is the untwisted Laplacian and `f_ξ` is the minimizer in `Q(ξ)` (DERIVED;
first-order perturbation of the ground state).

The extra term is a ratio of two quadratic forms in `ξ`. So for `d ≥ 2` the limit generally
**does not exist**. The filling cost of the dipole still stays bounded as `y → 0`; only the
claimed limit fails. Take `C_3 ∨ C_4` with the dipole `e_b − e_c`, where `b` lies on the
triangle and `c` on the square. `R_eff = 1.66667`, while the limits along three directions
are `2.00000, 1.68177, 2.26888`. Each matches the formula to 1e-4.

*Reason.* For `z = e_a − e_b` with a twist, the fibres at `a` and `b` must be identified.
That identification is a choice of path, that is, of gauge. The correction vanishes exactly
when this gauge agrees with the real harmonic (Albanese) gauge, and an integral voltage
generally cannot achieve that. So the dipole statement in Pillar A must state its marking.

### OBJECTION 4.3 — `Aut(Z^d, Q)` does not preserve the exact profile (NUM C7)

Take a triangle at `a` and a second triangle attached to `a` by a bridge edge. Then
`Q = (ξ_1^2 + ξ_2^2)/3`, which is invariant under the swap. But
`Fill_{(0.21, 0.05)}(e_a)^2 = 1.8780` while `Fill_{(0.05, 0.21)}(e_a)^2 = 2.7296`.

So `W_{G,ϑ} = Aut(Z^d, Q)` is a symmetry of the **leading term** only. The exact profile has
the symmetry group of `(G, a, ϑ)` together with `y ↦ −y`. Pillar B.2 must say which of the
two it means.

### SUPPORT 4.4 — Chebyshev–Newton inverse theorem for the wedge (DERIVED; NUM C10)

`b_q(x)^2 = 2d − 2 Σ_j T_q(cos 2πx_j)`. This uses Mathlib's `Chebyshev.T_real_cos`.

The proof has three steps:
1. `T_q` has degree `q` and leading coefficient `2^{q−1}` (Mathlib `leadingCoeff_T`). So
   `(b_1, …, b_d)` determines the power sums `p_1, …, p_d` of `c_j = cos 2πx_j` by a
   triangular system.
2. Newton's identities over `Q` give the elementary symmetric functions, hence the multiset
   `{c_j}`.
3. `c_j` determines `x_j` up to sign.

Conversely, every `b_q` is `B_d`-invariant. So the first `d` scales determine `x` modulo
`B_d`, and the whole sequence carries no more information.

`d` scales are necessary. For `d = 2`, the points `x = (0.1, 0.3)` and `x' = (0.05, 0.3245…)`
have the same `b_1` but different `b_2`.

The script recovers `{c_j}` for `d = 2, 3, 4`. The theorem is specific to the wedge. Combined
with Objection 4.3, for a general graph the analogous question ("which `y` share the profile
`q ↦ Fill_{qy}(e_a)`?") is OPEN. Its answer need not be `W_{G,ϑ}`.

### SUPPORT 4.5 — the `GL_d(Z)` metric no-go, with the missing step (DERIVED)

Let `ρ` be a continuous `GL_d(Z)`-invariant pseudometric. The function `u(x) = ρ(0, x)` is
constant on orbits, because `0` is fixed. Pick a point with a dense orbit; for `d ≥ 2` such
points exist by ergodicity of a hyperbolic toral automorphism (CLASSICAL; reference not checked, UNVERIFIED). Then `u` is
constant, so `u ≡ u(0) = 0`. The triangle inequality gives `ρ ≡ 0`. The brief needs this
"orbit-constant function at the fixed point" step; dense orbits alone do not finish the
proof. For `d = 1` the group is `{±1}`, and a quotient metric exists.

### Remark 4.6 — two-sided bounds hold, and they are blind to the graph (DERIVED)

`Fill^G_y(e_a)^{-2}` and `b(y)^2` are continuous and positive on `T^d ∖ {0}`. Near `0` they
are `(2π)^2 Q(y)` and `(2π)^2 |y|^2`. So constants
`0 < c_- ≤ c_+` with `c_- b(y)^{-1} ≤ Fill^G_y(e_a) ≤ c_+ b(y)^{-1}` exist for all `y ≠ 0`.
This answers the brief's question affirmatively and qualitatively. Explicit constants
remain OPEN; I expect them to involve `λ_2(L)`, `|E|` and the eigenvalues of `Q`.

By the "positive constants do not change the dimension" lemma of Paper 2, the large-cost
recurrence locus of any `(G, ϑ)` therefore has Hausdorff dimension `(d+1)/(1+α)`, the same
as the wedge. **The dimension spectrum cannot distinguish graphs.** This motivates §5.

---

## 5. Bold proposal: a Mahler-measure law for averaged filling (graph Sudler sums)

Write `P_G(y) = det Δ_y` and `P_{G,a}(y) = det Δ_y^{(a)}`. Both are trigonometric
polynomials, that is, Laurent polynomials in `e^{2πi y_j}`. The factor `P_{G,a}` is
positive everywhere: grounding at `a` removes every flat section. `P_G` vanishes only at
`y = 0`. Let `m(P) = ∫_{T^d} log P` denote the logarithmic Mahler measure.

**Conjecture 5.1 (graph Sudler law; OPEN, with NUM evidence and a proof route).** For Lebesgue-almost every `x ∈ T^d`,

    lim_{Q→∞} (1/Q) Σ_{q=1}^{Q} log Fill_{q,x}(e_a)^{-2} = m(P_G) − m(P_{G,a}).

Evidence and status:
- **Wedge `R_d`.** Here `P_{G,a} = 1` and `P_G = 2d − Σ_j 2cos 2πy_j`. So the limit is the
  spanning-tree entropy of the lattice `Z^d` (Lyons, *Combin. Probab. Comput.* 14 (2005);
  CLASSICAL). For `d = 2` this is `4G/π = 1.16624`, with `G` Catalan's constant. NUM C11a,
  with `x = (√2 − 1, (√5 − 1)/2)` and `Q = 2·10^6`, gives `1.16625`.
- **`d = 1` wedge.** The sum is `2 log` of the Sudler product `∏_{q≤Q} |2 sin π q x|`. The
  claim is the almost-everywhere theorem `P_Q(x)^{1/Q} → 1` of Lubinsky and Saff, as cited in
  Aistleitner–Technau–Zafeiropoulos (arXiv:2002.06602). CLASSICAL; I have not confirmed the
  year or venue of the original paper.
- **Theta graph, `d = 2`.** NUM C11b gives an average of `0.51672`. Grid quadrature of
  `m(P_G) − m(P_{G,a})` gives `0.51672`.
- **General `(G, ϑ)`: OPEN.** A proof route (sketch only, not yet written out):
  1. Split `log P_G = (continuous part) + (log singularity at 0)`.
  2. The continuous part follows from Weyl equidistribution when `1, x_1, …, x_d` are
     linearly independent over `Q`.
  3. For the singular part, sum over dyadic shells `‖qx‖ ∈ [2^{-k-1}ε, 2^{-k}ε)`. Count the
     points in each shell with the metric discrepancy bound `D_Q(x) ≪ Q^{-1}(log Q)^{d+1+η}`,
     which holds for almost every `x` (CLASSICAL, Schmidt/Khinchin type; exact reference
     UNVERIFIED).
  4. Use Khinchin's bound `‖qx‖ ≥ q^{-1/d-η}` for large `q`, which also holds for almost
     every `x`.
  5. The singular part then contributes `O(ε^d log(1/ε)) + o(1)`.

  A written proof is the Round 2 task.

**Why this matters.**
- It is the first statement in the programme whose answer depends on the graph through its
  spanning-forest polynomials. The dimension spectrum (Remark 4.6) does not.
- It connects the "filling spectrum" to tree entropy, Mahler measure and the current
  research on Sudler products.
- The **fluctuations** give hard open questions with a clear meaning (OPEN):
  - For badly approximable or quadratic `x`, does
    `Σ_{q≤Q} log Fill_{q,x}^{-2} − Q·(m(P_G) − m(P_{G,a}))` stay bounded below?
  - Do its liminf and limsup depend on `G` only through the leading quadratic form `Q`?

**What would refute it.** A positive-measure set of `x` on which the averages converge to
another value. Already a numerical average for a generic `x` and a small graph that
disagrees with the Mahler difference by more than the sampling error would cast doubt. My
two numerical tests agree to five decimal places.

---

## 6. Lean 4 blueprint (v4.34.0, prebuilt Mathlib, no small-file write bursts)

### 6.1 Tested build recipe (VERIFIED by running it on 2026-12-01)

The existing project
`/Volumes/WD_BLACK/Projects/self-similar-calabi-yau-visualizer/formal/` pins Lean
`v4.34.0` and Mathlib `7801e8406155c31b340d28e2762f754d02b5e9b0`. It has 8,529 Mathlib
`.olean` files already built. We **read** them and compile our own modules directly with
`lean`. Lake builds nothing.

```sh
FORMAL=/Volumes/WD_BLACK/Projects/self-similar-calabi-yau-visualizer/formal
MP=$(cd "$FORMAL" && lake env printenv LEAN_PATH)        # read-only query
LEANBIN=$(cd "$FORMAL" && lake env which lean)            # pinned v4.34.0 binary
OUT=$HOME/lean-build/information-topology                  # internal disk
SRC=<repo>/companions/lean/information-topology            # sources on the drive
mkdir -p "$OUT/InfoTop"
export LEAN_PATH="$MP:$OUT"
# compile in dependency order; each module writes exactly one .olean and one .ilean
"$LEANBIN" -R "$SRC" -o "$OUT/InfoTop/ResponseCore.olean" \
    -i "$OUT/InfoTop/ResponseCore.ilean" "$SRC/InfoTop/ResponseCore.lean"
"$LEANBIN" -R "$SRC" -o "$OUT/InfoTop/ResponseCollapse.olean" \
    -i "$OUT/InfoTop/ResponseCollapse.ilean" "$SRC/InfoTop/ResponseCollapse.lean"
"$LEANBIN" -R "$SRC" "$SRC/InfoTop/Audit.lean"            # #print axioms
```

Observed results:
- The two-module case (`ResponseCollapse` imports `ResponseCore`) builds in about 8 s and
  1.3 s. Four files are written in total, all on the internal disk.
- The repository copy in `lean-prototype-claude-b/` was compiled with exactly this recipe
  (`SRC` set to that folder). The audit printed the three allowed axioms for all seven
  theorems, and the source scan found no proof holes.
- `find formal/.lake -newer <probe file>` returned nothing, so `lake env` wrote nothing
  to the drive.
- The plain `lean` on `PATH` in `/tmp` resolves to a newer toolchain and fails with
  "incompatible header". Always use `$LEANBIN` from `lake env`.

**Forbidden commands** (each writes thousands of files to the drive or changes the shared
pins): `lake update`, `lake exe cache get`, `lake clean` or `lake build` inside `formal/`,
editing `formal/lean-toolchain` or `formal/lake-manifest.json`, and creating a new Lake
project that `require`s Mathlib.

**Untested alternative (UNVERIFIED).** A separate `lakefile.toml` whose `packagesDir`
points at `formal/.lake/packages`. I did not test whether Lake then rebuilds traces, so I do
not recommend it yet.

**Fragility.** Our build depends on another project's tree. The verifier must first check
that `formal/lean-toolchain` and the Mathlib rev in `formal/lake-manifest.json` equal the
pinned values, and stop if they do not.

**Verifier.** Copy the conventions of `companions/lean/stokes-caustic-v5/verify_lean.py`:
- allowed axioms `{propext, Classical.choice, Quot.sound}`;
- a source scan for `sorry|admit|native_decide|unsafe|axiom`;
- one `#print axioms` line per public theorem.

### 6.2 Module plan and exact targets

Status of the Lean targets: **PROVED** means proved in the prototype in
`research/information-topology-20261201/lean-prototype-claude-b/`. **TYPE-CHECKED** means
the statement elaborates against Mathlib (checked with `sorry` in `/tmp`; no proof exists).
**PLANNED** means not yet written.

| # | Module | Content and exact targets | Status | Effort |
|---|---|---|---|---|
| 1 | `InfoTop/ResponseCore` | `response G σ := sInf {N | range σ ≤ N ∧ invariant}`; `seed_le_response`, `response_invariant`, `response_le` (minimality), `response_of_intertwine` (Theorem 2.3) | PROVED | done |
| 2 | `InfoTop/ResponseCollapse` | `response_id`, `response_full_seed` (response `= range δ`), `response_of_fixed` | PROVED | done |
| 3 | `InfoTop/ResponseIteration` | `N^(r)` iteration; `response = ⨆ r, N^(r)`; termination within `finrank H − finrank (range σ)` strict steps; equality with the span of `Algebra.adjoin K (range G)` applied to seeds | PLANNED | medium |
| 4 | `InfoTop/ResponseFunctor` | descent of marks to `Z ⧸ B` by `Submodule.mapQ`; seed independence modulo `B`; strict morphisms give `map Φ (response) ≤ response'`, with equality when the target seed lies in the image; `F_2` examples by `decide` (not `native_decide`) | PLANNED | low–medium |
| 5 | `InfoTop/GreenFilling` | `green_min_norm_target`: for `A : Matrix m n ℂ` with `IsUnit (A * Aᴴ)`, `c₀ := Aᴴ *ᵥ ((A * Aᴴ)⁻¹ *ᵥ z)` satisfies `A *ᵥ c₀ = z`, `star c₀ ⬝ᵥ c₀ = star z ⬝ᵥ ((A*Aᴴ)⁻¹ *ᵥ z)`, and it minimizes the norm; then the Schur duality `min{f^H L f : f a = 1} = 1/(L⁻¹) a a` for positive definite `L` | TYPE-CHECKED (first part) | medium–high |
| 6 | `InfoTop/TwistedGraph` | edge-list graph with integer voltages; `d_y` as a matrix; `Δ_y = d_yᴴ d_y`; Prop 2.1 (rank `b_1`); `Δ_y` invertible for `y ≠ 0` under surjectivity; instance of module 5 giving Theorem 3.1 | PLANNED | high |
| 7 | `InfoTop/WedgeRow` | `wedge_row_target`: `normSq (exp(θ I) − 1) = 2 − 2 cos θ`; the wedge filling formula `Fill_{q,x}(1) = 1/b_q(x)` (as an instance of module 5, or directly by Cauchy–Schwarz); `b_q(x)^2 = 2d − 2 Σ_j T_q(cos 2πx_j)` via `Chebyshev.T_real_cos`; `B_d`-invariance of every `b_q` | TYPE-CHECKED (first) | low |
| 8 | `InfoTop/ChebyshevNewton` | `multiset_eq_of_psum_target` (char 0: equal `p_1..p_d` and equal card `d` ⇒ equal multisets) via `MvPolynomial.mul_esymm_eq_sum`, `MvPolynomial.aeval_esymm_eq_multiset_esymm`, `Multiset.prod_X_sub_C_coeff`, `Polynomial.roots_multiset_prod_X_sub_C`; then `chebyshev_newton_target` using `Chebyshev.leadingCoeff_T`, `natDegree_T`; corollary: `b_1..b_d` determine `{cos 2πx_j}` | TYPE-CHECKED (both) | medium–high |
| 9 | `InfoTop/ReverseDivisibility` | `(z−1) S_k(z) = z^k − 1`, `S_k(z) S_ℓ(z^k) = S_{kℓ}(z)`, `‖S_k(z)‖ ≤ k` on `‖z‖ = 1` (Mathlib `mul_geom_sum`, `geom_sum_mul`); the chain identity `∂_q T_{q,k} = ∂_{kq}`; feasible-set functor over the product preorder | PLANNED | low–medium |
| 10 | `InfoTop/DeckFourier` | Theorem 3.3 for a cyclic group `ZMod N`: the Gram function and its discrete Fourier transform | PLANNED (stretch) | high |

Brief name checks done in Mathlib at rev `7801e84`: `Chebyshev.T_real_cos`,
`Chebyshev.T_complex_cos`, `Chebyshev.leadingCoeff_T`, `Chebyshev.natDegree_T`,
`Chebyshev.T_mul`, `MvPolynomial.mul_esymm_eq_sum`, `MvPolynomial.psum_eq_mul_esymm_sub_sum`,
`MvPolynomial.aeval_esymm_eq_multiset_esymm`, `Multiset.prod_X_sub_C_coeff`,
`Polynomial.roots_multiset_prod_X_sub_C`, `Submodule.mapQ`, `Submodule.span_induction`,
`FreeAlgebra.lift`, `Matrix.PosDef`, `SimpleGraph.lapMatrix`. `Submodule.orthogonalProjection`
is deprecated in this rev; use `Submodule.orthogonalProjectionOnto`.

**Do not formalize** (keep these as written proofs or cited theorems):
- the two-sided graph bounds of Remark 4.6 (they use compactness and an asymptotic; they
  can enter Lean only after explicit constants are proved on paper);
- Hausdorff dimension transfer;
- the Kenyon–Forman forest formula;
- the asymptotics of §4;
- the Mahler law of §5.

Following `LEAN_ROADMAP.md`, we should not state a vacuous general theorem before a paper
proof exists. Any paper must list which statements are Lean-proved and must not claim
whole-paper formalization.

**Order.** 1–2 (done) → 4 → 3 → 7 → 9 → 5 → 8 → 6 → 10. Modules 1–4, 7 and 9 are a
realistic Round 2 target. Modules 5, 6 and 8 are Round 3.

**Files on the drive.** About 10 source files plus one verifier. The outputs are about 20
small files on the internal disk. No Mathlib files are written.

---

## 7. Recommended structure

- **Legacy drafts.** Keep all three `.tex` files untouched as archived precursors.
  Supersede them with **one flagship paper**. A working title:
  *Twisted filling on graphs: Green functions, relative obstructions, and Mahler averages*.
- **Proposed sections:**
  1. setting;
  2. Green formula and Thomson–Dirichlet duality (merging Paper 2's two branches);
  3. spanning-forest formula;
  4. small-character asymptotics with correct constants, the marked dipole limit, and
     symmetry of the leading term only;
  5. the wedge inverse theorem and the `GL_d(Z)` no-go;
  6. deck responses as Fourier transforms of torsion filling profiles (absorbing Minimal
     Response, including the two no-go results);
  7. the recurrence dimension transfer and its blindness to the graph;
  8. the Mahler-measure law;
  9. a Lean appendix that lists exactly which statements are machine-checked.
- **Pillar C** (inclusion filtrations) is outside my mission. I have no position on it this
  round.

## 8. What would change my verdict

- A natural mark family on `H^1(G, {a}; L_y)` that does not intertwine `δ` (so it escapes
  Theorem 2.3). It would also need to be defined without choosing a gauge, and to give a
  response dimension that depends on the graph. I found none. The Gauss–Manin derivative
  `∂/∂y_j` in the tree trivialization is a candidate, but it depends on the gauge.
- Evidence that the numerical checks C5–C7 use a convention different from the brief. I
  used the brief's definition of `Q` and the dual-coefficient convention of Paper 2. A
  different normalization of `Q` could absorb a constant in Objection 4.1, but not the
  `n`-dependence.
