# Lean coverage: Information Topology companion

This file lists every public theorem in the Lean 4 companion of the Information Topology
renewal. For each theorem it gives the Lean name, the module and the statement in
mathematical notation. The last section lists what Lean does **not** check.
A paper may call a statement "Lean-checked" only if it appears in the tables below.

## How to check

```bash
~/mamba/envs/arithscope/bin/python -B companions/lean/information-topology/verify_lean.py
```

The verifier runs the following checks, and it stops at the first failure:

1. It checks that the borrowed tree `self-similar-calabi-yau-visualizer/formal/` pins
   Lean `v4.34.0` and Mathlib rev `7801e8406155c31b340d28e2762f754d02b5e9b0`. It also checks
   that the `lean` binary from `lake env` reports version 4.34.0.
2. It searches every `.lean` file for `sorry`, `admit`, `native_decide`, `unsafe` and
   `axiom`. Comments are searched too.
3. It compiles the thirteen modules with the pinned `lean`. All `.olean` and `.ilean` files go
   to `$HOME/lean-build/information-topology/`, and old outputs are deleted first. The script
   only reads the prebuilt Mathlib. It never runs `lake build`, `lake update`, `lake clean`
   or `lake exe cache get`.
4. It runs `InfoTop/Audit.lean`, which prints the axioms of every public theorem. Each theorem
   may use only `propext`, `Classical.choice` and `Quot.sound`.
5. It checks that four lists of theorem names are equal: the sources, `Audit.lean`, the
   audit output and the theorem names written in backticks with the prefix InfoTop in this file.

Result on 2026-12-01, and again on 2026-12-05 after the comment-only change to `InfoTop/GaugeNoGo.lean`: **126 public theorems in 13 modules**. All 126 depend on exactly
`propext`, `Classical.choice` and `Quot.sound`.

Papers I and II (renewal v1) were checked with Modules 1–9, which hold 89 theorems. Modules 10–13
were added for Paper III. They import only Mathlib and `HigherDegreeCore`, and they do not change Modules 1–9.

Notation: `‖v‖²` means `Σ_i |v_i|²`, and `Aᴴ` is the conjugate transpose.
Definitions are named without the `InfoTop.` prefix. Only theorems carry that prefix.

## Definitions used in the statements

| Name | Module | Meaning |
|---|---|---|
| `IsMarkInvariant G N` | ResponseCore | `G_i(N) ⊆ N` for every mark `i` |
| `response G σ` | ResponseCore | the least submodule that contains `range σ` and is invariant under all `G_i` |
| `responseIter G σ r` | ResponseIteration | `N^(0) = range σ`, `N^(r+1) = N^(r) + Σ_i G_i(N^(r))` |
| `PreservesBoundary F B` | ResponseFunctor | `F_i(B) ⊆ B` for every `i` |
| `descend F B hF` | ResponseFunctor | the marks induced on `Z ⧸ B` by `Submodule.mapQ` |
| `IsStrict G σ G' σ' Φ` | ResponseFunctor | `Φ G_i = G'_i Φ` for all `i`, and `range(Φ σ) ⊆ range σ'` |
| `responseMap h` | ResponseFunctor | the restriction of `Φ` to a map `response G σ → response G' σ'` |
| `ExZ` | ResponseFunctor | the space `𝔽₂³`, written as `Fin 3 → ZMod 2` |
| `exMark`, `exMarks`, `exB`, `exSeed` | ResponseFunctor | the legacy `𝔽₂` example on `ExZ`: the mark `G(x,y,z) = (0,x,0)`, the same mark as a family indexed by `Unit`, `B = ⟨(0,0,1)⟩`, and the seed `s ↦ (s,0,0)` |
| `sqNorm v` | GreenFilling | `Σ_i \|v_i\|²` |
| `greenFiller A z` | GreenFilling | `Aᴴ (A Aᴴ)⁻¹ z` |
| `dirichletMin L a` | GreenFilling | `L⁻¹ e_a / (L⁻¹)_{aa}` |
| `holonomy x q j` | WedgeRow | `z_{q,j} = exp(2πi q x_j)` |
| `wedgeBoundary x q c` | WedgeRow | `∂_{q,x} c = Σ_j (z_{q,j} − 1) c_j` |
| `bSq x q` | WedgeRow | `b_q(x)² = Σ_j \|z_{q,j} − 1\|²` |
| `geomS k z` | ReverseDivisibility | `S_k(z) = 1 + z + ⋯ + z^{k−1}` |
| `arithMap x q k c` | ReverseDivisibility | `(T_{q,k} c)_j = S_k(z_{q,j}) c_j` |
| `FillsWith ∂ M` | HigherDegreeCore | every boundary `z` of `∂` has a filler `b` with `‖b‖ ≤ M ‖z‖` |
| `conjPairing u` | HigherDegreeCore | the linear functional `v ↦ Σ_j conj(u_j) v_j` |
| `heisD2 u v` | HigherDegreeCore | rows `(1−v, u−1, −1)`, `(0, 0, u−1)`, `(0, 0, v−1)` |
| `heisGram u v` | HigherDegreeCore | `G = ∂₂ ∂₂ᴴ` with `∂₂ = heisD2 u v` |
| `heisS2 u v` | HigherDegreeCore | `s² = \|1−u\|² + \|1−v\|²` |
| `lamPlus s²`, `lamMinus s²` | HigherDegreeCore | `λ± = ((1 + 2s²) ± √(1 + 4s²)) / 2` |
| `torusCol u v` | GaugeNoGo | the `2×1` boundary `D₂ = (1−v, u−1)ᵀ` of the one-face cell structure of `T²` |
| `matCLM A` | GaugeNoGo | a complex matrix `A` as a continuous linear map `ℂⁿ → ℂᵐ` with Euclidean norms |
| `euclConj x` | GaugeNoGo | coordinatewise conjugation `x ↦ x̄` on `ℂⁿ` |
| `dft f ψ` | CoverFourier | `f̂(ψ) = Σ_a conj ψ(a) f(a)` for `f : G → ℂ` and a character `ψ` of a finite abelian group `G` |
| `dftVec f ψ` | CoverFourier | `dft` applied to each coordinate of `f : G → ℂⁿ` |
| `symbolAt C ψ` | CoverFourier | `Ĉ(ψ) = Σ_g conj ψ(g) C_g` for matrices `C_g`, `g ∈ G` |
| `groupRingApply C f` | CoverFourier | `(C ⋆ f)(a) = Σ_g C_g f(a − g)` |
| `blockDiag B` | CoverFourier | the orthogonal direct sum `⊕_y B_y`, with `ℓ²` norms on both sides |
| `heisPaperD2 u v` | HeisenbergSpectrum | the paper's `D₂`, with columns `(1−v, u−1, −1)ᵀ`, `(0, 0, u−1)ᵀ`, `(0, 0, v−1)ᵀ` |

## Theorems

### Module 1: `InfoTop/ResponseCore.lean` (4 theorems; any ring `R`)

| Lean name | Statement |
|---|---|
| `InfoTop.seed_le_response` | `range σ ⊆ response(G, σ)` |
| `InfoTop.response_invariant` | `response(G, σ)` is invariant under every `G_i` |
| `InfoTop.response_le` | if `range σ ⊆ N` and `N` is invariant under every `G_i`, then `response(G, σ) ⊆ N` |
| `InfoTop.response_of_intertwine` | if `G_i δ = δ g_i` for all `i`, then `response(G, δ ι₀) = δ(response(g, ι₀))` (equivariant collapse) |

### Module 2: `InfoTop/ResponseCollapse.lean` (3 theorems; any ring)

| Lean name | Statement |
|---|---|
| `InfoTop.response_id` | `response(g, id) = T` (the whole space) |
| `InfoTop.response_full_seed` | if `G_i δ = δ g_i` for all `i`, then `response(G, δ) = range δ` |
| `InfoTop.response_of_fixed` | if `G_i σ = σ` for all `i`, then `response(G, σ) = range σ` |

### Module 3: `InfoTop/ResponseIteration.lean` (9 theorems)

The first seven hold over any ring. The last two need a division ring `K` and `dim_K H < ∞`.

| Lean name | Statement |
|---|---|
| `InfoTop.responseIter_zero` | `N^(0) = range σ` |
| `InfoTop.responseIter_le_succ` | `N^(r) ⊆ N^(r+1)` |
| `InfoTop.mark_mem_responseIter_succ` | `v ∈ N^(r)` implies `G_i v ∈ N^(r+1)` |
| `InfoTop.responseIter_mono` | `r ↦ N^(r)` is monotone |
| `InfoTop.responseIter_le_response` | `N^(r) ⊆ response(G, σ)` for every `r` |
| `InfoTop.iSup_responseIter` | `⋃_r N^(r) = response(G, σ)` (the supremum is the response) |
| `InfoTop.response_eq_of_stable` | if `N^(r+1) = N^(r)`, then `response(G, σ) = N^(r)` |
| `InfoTop.responseIter_finrank_lt` | if `N^(r) ⊊ N^(r+1)`, then `dim N^(r) < dim N^(r+1)` |
| `InfoTop.response_eq_responseIter_finrank` | `response(G, σ) = N^(D)` with `D = dim H − dim range σ`, so the iteration stops within `D` strict steps |

### Module 4: `InfoTop/ResponseFunctor.lean` (15 theorems)

The first ten hold over any ring. The last five are about the legacy `𝔽₂` growth example.

| Lean name | Statement |
|---|---|
| `InfoTop.descend_comp_mkQ` | `F̄_i ∘ π = π ∘ F_i`, where `π : Z → Z ⧸ B` and `F̄_i` is the descended mark |
| `InfoTop.response_descend` | `response(F̄, π σ) = π(response(F, σ))` |
| `InfoTop.comap_response_descend` | `π⁻¹(response(F̄, π σ)) = B + response(F, σ)` |
| `InfoTop.response_descend_seed_indep` | if `σ(s) − σ'(s) ∈ B` for all `s`, then `response(F̄, π σ) = response(F̄, π σ')` |
| `InfoTop.isStrict_id` | the identity is a strict morphism |
| `InfoTop.isStrict_comp` | the composite of two strict morphisms is strict |
| `InfoTop.response_map_eq` | if `Φ G_i = G'_i Φ` for all `i`, then `Φ(response(G, σ)) = response(G', Φ σ)` |
| `InfoTop.response_map_le` | for a strict morphism `Φ`, `Φ(response(G, σ)) ⊆ response(G', σ')` |
| `InfoTop.responseMap_id` | the induced map of the identity is the identity |
| `InfoTop.responseMap_comp` | the induced map of `Ψ Φ` is the composite of the induced maps (functor law) |
| `InfoTop.ex_preservesBoundary` | `G(x,y,z) = (0,x,0)` preserves `B = ⟨(0,0,1)⟩` |
| `InfoTop.ex_e1_not_seed_mod_B` | there are no `s, a ∈ 𝔽₂` with `a (0,0,1) = s (1,0,0) − (0,1,0)` (closed by `decide`) |
| `InfoTop.ex_responseIter_zero_ne_top` | in the example, `N^(0) ≠ Z ⧸ B` |
| `InfoTop.ex_responseIter_one_eq_top` | in the example, `N^(1) = Z ⧸ B` |
| `InfoTop.ex_strict_growth` | in the example, `N^(0) ⊊ response = Z ⧸ B` |

### Module 5: `InfoTop/GreenFilling.lean` (13 theorems; over `ℂ`)

Here `A : Matrix m n ℂ` with `det(A Aᴴ)` a unit, and `c₀ = Aᴴ (A Aᴴ)⁻¹ z`.
In the Dirichlet part, `L` is positive definite.

| Lean name | Statement |
|---|---|
| `InfoTop.star_dotProduct_self` | `vᴴ v = ‖v‖²` |
| `InfoTop.star_dotProduct_conjTranspose_mulVec` | `vᴴ (Aᴴ w) = (A v)ᴴ w` |
| `InfoTop.greenFiller_fills` | `A c₀ = z` |
| `InfoTop.greenFiller_sqNorm` | `‖c₀‖² = zᴴ (A Aᴴ)⁻¹ z` (Green formula) |
| `InfoTop.sqNorm_filler` | if `A c = z`, then `‖c‖² = ‖c₀‖² + ‖c − c₀‖²` |
| `InfoTop.green_min_norm` | `min {‖c‖² : A c = z} = Re(zᴴ (A Aᴴ)⁻¹ z)`, and the minimum is attained |
| `InfoTop.inv_diag_pos` | `(L⁻¹)_{aa}` is real and `Re (L⁻¹)_{aa} > 0` |
| `InfoTop.dirichletMin_apply_self` | `f₀(a) = 1` for `f₀ = L⁻¹ e_a / (L⁻¹)_{aa}` |
| `InfoTop.mulVec_dirichletMin` | `L f₀ = e_a / (L⁻¹)_{aa}` |
| `InfoTop.star_dotProduct_mulVec_dirichletMin` | `fᴴ L f₀ = conj(f(a)) / (L⁻¹)_{aa}` for every `f` |
| `InfoTop.dirichletMin_value` | `f₀ᴴ L f₀ = 1 / Re (L⁻¹)_{aa}` |
| `InfoTop.dirichlet_lower_bound` | if `f(a) = 1`, then `Re(fᴴ L f) ≥ 1 / Re (L⁻¹)_{aa}` |
| `InfoTop.dirichlet_duality` | `min {Re(fᴴ L f) : f(a) = 1} = 1 / Re (L⁻¹)_{aa}`, and the minimum is attained (Thomson–Dirichlet / Schur duality) |

### Module 6: `InfoTop/WedgeRow.lean` (8 theorems)

| Lean name | Statement |
|---|---|
| `InfoTop.normSq_exp_sub_one` | `\|e^{iθ} − 1\|² = 2 − 2 cos θ` |
| `InfoTop.norm_sq_holonomy_sub_one` | `\|z_{q,j} − 1\|² = 2 − 2 cos(2π q x_j)` |
| `InfoTop.bSq_eq_sum_cos` | `b_q(x)² = Σ_j (2 − 2 cos(2π q x_j))` |
| `InfoTop.bSq_eq_chebyshev` | `b_q(x)² = 2d − 2 Σ_j T_q(cos 2πx_j)` |
| `InfoTop.row_filling` | for `u ≠ 0`: `min {‖c‖² : Σ_j u_j c_j = 1} = 1 / Σ_j \|u_j\|²`, and the minimum is attained (the proof uses `c_j = conj(u_j) / Σ\|u\|²`; the statement does not name it) |
| `InfoTop.wedge_filling` | if `b_q(x) ≠ 0`: `min {‖c‖² : ∂_{q,x} c = 1} = 1 / b_q(x)²`, that is, `Fill_{q,x}(1) = 1 / b_q(x)` |
| `InfoTop.bSq_signed_perm` | `b_q(ε₁ x_{σ(1)}, …, ε_d x_{σ(d)}) = b_q(x)` for every permutation `σ` and signs `ε_j = ±1` (`B_d` invariance) |
| `InfoTop.bSq_add_int` | `b_q(x + n) = b_q(x)` for every `n ∈ ℤ^d` |

### Module 7: `InfoTop/ReverseDivisibility.lean` (10 theorems)

| Lean name | Statement |
|---|---|
| `InfoTop.geomS_mul_sub_one` | `(z − 1) S_k(z) = z^k − 1` (any ring) |
| `InfoTop.geomS_mul_geomS_pow` | `S_k(z) S_l(z^k) = S_{kl}(z)` (any commutative semiring) |
| `InfoTop.norm_geomS_le` | if `\|z\| = 1`, then `\|S_k(z)\| ≤ k` |
| `InfoTop.holonomy_pow` | `z_{q,j}^k = z_{kq,j}` |
| `InfoTop.norm_holonomy` | `\|z_{q,j}\| = 1` |
| `InfoTop.wedgeBoundary_arithMap` | `∂_{q,x} T_{q,k} = ∂_{kq,x}` (chain identity) |
| `InfoTop.arithMap_comp` | `T_{q,k} T_{kq,l} = T_{q,kl}` |
| `InfoTop.arithMap_one` | `T_{q,1} = id` |
| `InfoTop.norm_arithMap_apply_le` | `\|(T_{q,k} c)_j\| ≤ k \|c_j\|` |
| `InfoTop.arithMap_nonexpansive` | `q² ‖T_{q,k} c‖² ≤ (kq)² ‖c‖²`, so `T_{q,k}` is nonexpansive from the norm `‖·‖_{kq}` to `‖·‖_q`, where `‖c‖_q = q ‖c‖` |

### Module 8: `InfoTop/ChebyshevNewton.lean` (8 theorems)

Rows 1–3 hold over any field `K` of characteristic 0. Rows 4–8 are over `ℝ`. In every row, `x, y, c, c'` are `d`-tuples.

| Lean name | Statement |
|---|---|
| `InfoTop.aeval_psum` | evaluating the power-sum polynomial `p_k` at `x` gives `Σ_j x_j^k` |
| `InfoTop.esymm_eq_of_psum_eq` | if `Σ x_j^k = Σ y_j^k` for `1 ≤ k ≤ d`, then `e_k(x) = e_k(y)` for `0 ≤ k ≤ d` (Newton) |
| `InfoTop.multiset_eq_of_psum_eq` | under the same hypothesis, the multisets `{x_j}` and `{y_j}` are equal |
| `InfoTop.sum_eval_eq_of_chebyshev` | if `Σ_j T_k(c_j) = Σ_j T_k(c'_j)` for `1 ≤ k ≤ d`, then `Σ_j P(c_j) = Σ_j P(c'_j)` for every real polynomial `P` with `deg P ≤ d` |
| `InfoTop.multiset_eq_of_chebyshev_sums` | under the same hypothesis, the multisets `{c_j}` and `{c'_j}` are equal |
| `InfoTop.cos_multiset_eq_of_bSq` | if `b_k(x) = b_k(y)` for `1 ≤ k ≤ d`, then `{cos 2πx_j} = {cos 2πy_j}` as multisets |
| `InfoTop.bSq_eq_of_cos_multiset_eq` | if `{cos 2πx_j} = {cos 2πy_j}`, then `b_q(x) = b_q(y)` for every `q` |
| `InfoTop.bSq_all_of_first_d` | if `b_k(x) = b_k(y)` for `1 ≤ k ≤ d`, then `b_q(x) = b_q(y)` for every `q` |

### Module 9: `InfoTop/HigherDegreeCore.lean` (19 theorems)

In the first three rows, `C₂ → C₁ → C₀` and `D₂ → D₁` are normed spaces with continuous linear
maps. Here `f`, `g` are chain maps and `g₁ f₁ − id = ∂₂ H₁ + H₀ ∂₁`. The statements hold at a
single character.

| Lean name | Statement |
|---|---|
| `InfoTop.homotopy_filler_boundary` | if `∂₁ z = 0` and `∂'₂ b = f₁ z`, then `∂₂ (g₂ b − H₁ z) = z` |
| `InfoTop.homotopy_filler_norm_le` | if `M' ≥ 0` and `‖b‖ ≤ M' ‖f₁ z‖`, then `‖g₂ b − H₁ z‖ ≤ (‖g₂‖ ‖f₁‖ M' + ‖H₁‖) ‖z‖` |
| `InfoTop.fillsWith_of_homotopy` | if `∂₁ ∂₂ = 0` and `M' ≥ 0` is a filling constant for `∂'₂`, then `‖g₂‖ ‖f₁‖ M' + ‖H₁‖` is a filling constant for `∂₂` |
| `InfoTop.koszul_anticommutator` | in the exterior algebra, `ι_φ(u ∧ ω) + u ∧ ι_φ(ω) = φ(u) ω` |
| `InfoTop.conjPairing_self` | `Σ_j conj(u_j) u_j = Σ_j \|u_j\|²` |
| `InfoTop.koszul_torus` | with `u_j = e^{2πi x_j} − 1` and `φ = ⟨u, ·⟩`: `ι_φ(u ∧ ω) + u ∧ ι_φ(ω) = b_1(x)² ω` |
| `InfoTop.heisGram_trace` | `tr G = 1 + 2s²` |
| `InfoTop.heisGram_minor_sum` | the sum of the three `2×2` principal minors of `G` is `s⁴` |
| `InfoTop.heisD2_det` | `det ∂₂ = 0` |
| `InfoTop.heisGram_det` | `det G = 0` |
| `InfoTop.charDet_fin_three` | for any `3×3` matrix `A`: `det(t − A) = t³ − (tr A) t² + (sum of 2×2 principal minors) t − det A` |
| `InfoTop.heisGram_charDet` | `det(t − G) = t (t² − (1 + 2s²) t + s⁴)` |
| `InfoTop.lam_sum` | `λ₊ + λ₋ = 1 + 2s²` |
| `InfoTop.lam_prod` | if `s² ≥ 0`, then `λ₊ λ₋ = s⁴` |
| `InfoTop.lamPlus_pos` | if `s² ≥ 0`, then `λ₊ > 0` |
| `InfoTop.lamMinus_eq` | if `s² ≥ 0`, then `λ₋ = s⁴ / λ₊` |
| `InfoTop.heisGram_charDet_eq_zero_iff` | `det(t − G) = 0` if and only if `t ∈ {0, λ₊, λ₋}` |
| `InfoTop.heisS2_le_eight` | if `\|u\| = \|v\| = 1`, then `s² ≤ 8` |
| `InfoTop.lamMinus_bounds` | if `0 ≤ s² ≤ 8`, then `s⁴/17 ≤ λ₋ ≤ s⁴` |

### Module 10: `InfoTop/CurvedLocus.lean` (9 theorems; over `ℝ`)

Here `G = 2cos 2πy₁ + 2cos 2πy₂ − 1` and `H = 2cos 2πy₁ + 1`.

| Lean name | Statement |
|---|---|
| `InfoTop.curve_slice` | `2cos(2π/3) + 2cos(2πy) − 1 = −4 sin²(πy)` |
| `InfoTop.G_sub_H` | `G − H = −4 sin²(πy₂)` for all `y₁, y₂` |
| `InfoTop.golden_zero` | `2cos(π/5) + 2cos(3π/5) − 1 = 0` (the zero `(1/10, 3/10)`) |
| `InfoTop.sixth_quarter_zero` | `2cos(2π/6) + 2cos(2π/4) − 1 = 0` (the zero `(1/6, 1/4)`) |
| `InfoTop.order_three_zero` | `2cos(2π/3) + 2cos 0 − 1 = 0` (the zero `(1/3, 0)`) |
| `InfoTop.curvature_bracket_pos` | if `0 < c < 4` and `u + v = c/2` (any real `u`, `v`), then `(c/2)(1 − c²/16) ≤ (c/2)(1 − uv)` and `(c/2)(1 − c²/16) > 0` |
| `InfoTop.curved_slice_witness_bound` | if `N > 0` and `N = 3a`, then `\|2cos(2πa/N) + 2cos(2π/N) − 1\| = 4 sin²(π/N)` and `4 sin²(π/N) ≤ 4π²/N²` |
| `InfoTop.bulge_row_norm_sq` | `\|G²\|² + \|GH\|² = G²(G² + H²)` for real `G`, `H`; if also `G − H = −4 sin²(πv)`, then it equals `G²(G² + (G + 4 sin²(πv))²)` |
| `InfoTop.bulge_comparison` | if `K ≥ 0`, then `(\|g\| + K)/(1 + √2) ≤ √(g² + (g + K)²) ≤ 2(\|g\| + K)` |

### Module 11: `InfoTop/GaugeNoGo.lean` (14 theorems)

`D₁ D₂ = 0` holds over any commutative ring. All other rows are over `ℂ`, except
`fillsWith_of_isometric_intertwine`, which holds over any nontrivially normed field. Here `Ā` is the
entrywise conjugate of a matrix `A`, and a filling constant is meant in the sense of `FillsWith`.

| Lean name | Statement |
|---|---|
| `InfoTop.norm_one_sub_conj` | `\|1 − z̄\| = \|1 − z\|` |
| `InfoTop.heis_D1_mul_D2` | Heisenberg, paper orientation: `(u−1, v−1, 0) · D₂ = 0`, where `D₂` has columns `(1−v, u−1, −1)ᵀ`, `(0, 0, u−1)ᵀ`, `(0, 0, v−1)ᵀ` |
| `InfoTop.torus_D1_mul_D2` | torus: `(u−1, v−1) · (1−v, u−1)ᵀ = 0` |
| `InfoTop.exists_phase_conj` | for every `w ∈ ℂ` there is `a` with `\|a\| = 1` and `w̄ = a w` |
| `InfoTop.diagonal_mem_unitaryGroup` | if `\|a\| = \|b\| = 1`, then `diag(a, b)` is unitary |
| `InfoTop.one_face_torus_diag_collapse` | for all `u, v ∈ ℂ` there are a diagonal unitary `U` (`2×2`) and a diagonal unitary `V` (`1×1`) with `D₂(ū, v̄) = U D₂(u, v) Vᴴ`, where `D₂ = (1−v, u−1)ᵀ` |
| `InfoTop.fillsWith_of_isometric_intertwine` | if `σ_E`, `σ_F` preserve norms, `σ_F` is an involution, `∂ σ_E = σ_F ∂'` and `∂' σ_E = σ_F ∂`, then every filling constant of `∂` is one of `∂'` |
| `InfoTop.norm_euclConj` | `‖x̄‖ = ‖x‖` on `ℂⁿ` |
| `InfoTop.euclConj_euclConj` | conjugating twice gives `x` back |
| `InfoTop.matCLM_map_conj` | `Ā x̄ = conj(A x)` |
| `InfoTop.matCLM_map_conj_symm` | `A x̄ = conj(Ā x)` |
| `InfoTop.conj_matrix_gram_equiv` | `Āᴴ Ā = conj(Aᴴ A)` entrywise, and for every `M`: `M` is a filling constant of `Ā` if and only if it is one of `A` |
| `InfoTop.heis_fillsWith_conj_iff` | `M` is a filling constant of `heisD2 ū v̄` if and only if it is one of `heisD2 u v` |
| `InfoTop.torus_fillsWith_conj_iff` | `M` is a filling constant of `D₂(ū, v̄)` if and only if it is one of `D₂(u, v)`, for `D₂ = (1−v, u−1)ᵀ` |

### Module 12: `InfoTop/CoverFourier.lean` (9 theorems)

`G` is a finite abelian group and `ψ`, `φ` are characters `G → ℂ`. In the last row, `Y` is a
finite index set, each `B_y` is a continuous linear map between normed spaces, and `M ≥ 0`.

| Lean name | Statement |
|---|---|
| `InfoTop.char_orthogonality` | `𝔼_a conj ψ(a) φ(a) = 1` if `ψ = φ`, and `0` otherwise |
| `InfoTop.zmodPi_char_orthogonality` | on `G = (ℤ/N)^d`: `Σ_a conj ψ(a) φ(a) = N^d` if `ψ = φ`, and `0` otherwise |
| `InfoTop.dft_translate` | the transform of `a ↦ f(a − g)` is `conj ψ(g) f̂(ψ)` |
| `InfoTop.dft_conv` | for matrices `C_g` and `f : G → ℂⁿ`: the transform of `C ⋆ f` at `ψ` is `Ĉ(ψ) f̂(ψ)` |
| `InfoTop.char_dual_orthogonality` | `Σ_ψ ψ(a) conj ψ(b) = \|G\|` if `a = b`, and `0` otherwise |
| `InfoTop.dft_parseval` | `Σ_ψ conj f̂(ψ) f̂(ψ) = \|G\| Σ_a conj f(a) f(a)` |
| `InfoTop.dft_norm_sq` | `Σ_ψ \|f̂(ψ)\|² = \|G\| Σ_a \|f(a)\|²` |
| `InfoTop.blockDiag_apply` | `(⊕_y B_y)(x)_y = B_y(x_y)` |
| `InfoTop.fillsWith_blockDiag_iff` | if `M ≥ 0`, then `M` is a filling constant of `⊕_y B_y` if and only if `M` is a filling constant of every `B_y` |

### Module 13: `InfoTop/HeisenbergSpectrum.lean` (5 theorems)

Here `D₂ = heisPaperD2 u v` is the paper's Heisenberg boundary and `s² = \|1−u\|² + \|1−v\|²`.

| Lean name | Statement |
|---|---|
| `InfoTop.heisD2_eq_transpose` | `heisD2 u v = D₂ᵀ` |
| `InfoTop.heisGram_eq_map_conj` | `heisGram u v = conj(D₂ᴴ D₂)` entrywise |
| `InfoTop.heisPaperGram_charDet_eq_zero_iff` | for real `t`: `det(t − D₂ᴴ D₂) = 0` if and only if `t ∈ {0, λ₊, λ₋}` |
| `InfoTop.lamMinus_pos` | if `s² > 0`, then `λ₋ > 0` |
| `InfoTop.lamMinus_lt_lamPlus` | if `s² ≥ 0`, then `λ₋ < λ₊` |

## What Lean does not check (negative scope)

The statements below stay on paper. A paper must not call them Lean-checked.

**Graphs and degree-zero filling (Paper I).**
- Lean has no twisted graph complex. Twisted coboundaries `d_y`, Laplacians `Δ_y = d_yᴴ d_y` and
  the relative seed `δ_y(1)` are not defined. So `GreenFilling` has **no graph instance**.
  The theorems there hold for an abstract matrix `A`. They give `Fill_y(z)² = ⟨z, Δ_y⁻¹ z⟩` only
  after a reader substitutes `A = ∂_y`. The identity `Fill_y(e_a) · ‖δ_y(1)‖ = 1` is also on paper.
- The wedge is the only concrete instance. `wedge_filling` is proved directly from
  `row_filling`, not from `GreenFilling`.
- Lean does not check the following: the intrinsic gauge metric `d_op` and its bi-Lipschitz
  bounds; the spanning-tree bounds and the Albanese lower bound; the small-character
  asymptotics and the dipole limit; positivity of the grounded minor `D_{G,a}`.
- Lean does not check the `GL_d(ℤ)` no-go, the Albanese orbifold or `Aut_Fill ⊊ W`.
  It also does not check Kirchhoff termination, Kronecker-generic rigidity or the `(1,2)`-bouquet example.
- `ChebyshevNewton` stops at the multiset `{cos 2πx_j}`. Lean does not check the next step,
  which says that this multiset fixes `x` up to the `B_d` action on the torus.
- The Laplacian no-go (marks built from `d_y d_yᴴ`), the deck-response module of finite
  abelian covers and the effective algebra `A_ex` are not formalized.
- `ReverseDivisibility` proves the identity, composition and chain laws as equations. It does
  not build the functor on `ℕ_|^op` or the feasible-set functor as category-theory objects.

**Higher degrees (Paper II).**
- The chain-homotopy comparison is proved at **one** character and in **one** direction.
  The two-sided comparison `1 + M_{X,k} ≍ 1 + M_{X',k}` holds uniformly in `y`, and that
  uniformity needs compactness and Laurent entries. It stays on paper.
- Koszul: Lean proves only the algebraic anticommutator. Two facts behind the statement
  `Δ_k^y = b_1(y)² Id` are not formalized. The first is that contraction is the adjoint of wedge
  for the Hermitian inner product. The second is that the cellular complex of `T^d` equals the
  Koszul complex, signs included.
- Heisenberg: Lean takes `∂₂` as a definition and does not derive it by Fox calculus.
  It proves the Gram identities, the factorisation of `det(t − G)` and the bounds on `λ₋`.
  Module 13 adds the link to the paper orientation: the real roots of `det(t − D₂ᴴ D₂)` are
  `0 < λ₋ < λ₊` when `s² > 0`. Lean still does not prove that `σ_min^+(∂₂)² = λ₋` in the sense
  of `LinearMap.singularValues`, or that the minimum-norm filler has norm `λ₋^{−1/2} ‖z‖`. So the bounds
  `b_1^{−2} ≤ F_1 ≤ √((17+√33)/2) b_1^{−2} < √17 b_1^{−2}` are not Lean-checked, and neither is `F_1 ≍ d_T(y,0)^{−2}`.
- Lean does not check any Hausdorff-dimension statement. This covers Sol's Theorems 1 and 2,
  the Heisenberg dimension shift, the Yomdin–Gromov covering and the mass transference step.
- Lean does not check the Cesàro / Mahler law (Theorem E) or any statement about knots and
  Reidemeister torsion. Smith normal forms, ray exponents and the Aomoto / Dimca–Papadima–Suciu
  non-formality test are also outside Lean.

**Response modules.**
- The `𝔽₂` witness covers only the legacy growth example. The legacy "descended identity"
  example and the remark on induced algebra maps are not formalized.
- Lean does not prove that the response equals the span of `Algebra.adjoin K (range G)` applied
  to the seeds. That item from the Round 1 plan was dropped.

**Paper III (Modules 10–13).**
- `CurvedLocus` proves single identities at three torsion points. It does not prove that the
  curve `G = 0` has exactly 20 torsion points; that classification uses Mann's theorem and stays
  on paper. The bounds `g_c(N) ≤ C N^{−4/3}` (van der Corput or stationary phase), the chord bound
  `g(N_j) ≤ C N_j^{−7/3}`, and every Hausdorff-dimension statement are not formalised.
  `curvature_bracket_pos` is the algebraic inequality only; the formula for the curvature of the
  level curve in terms of this bracket is on paper.
- `GaugeNoGo` does not formalise Weyl's or Mirsky's inequality for singular values, the
  gauge distances `d^𝒰_k` and `d^𝒟_k` as minima over gauge groups, the holonomy criterion on the
  support graph, the surface duality with Paper I's `d_op`, or the Hölder obstruction. The two
  `D₁ D₂ = 0` identities check a postulated `D₂`; they do not derive `D₂` by Fox calculus.
  For every complex matrix `A`, `conj_matrix_gram_equiv` proves that `A` and `Ā` have the same
  filling constants in the sense of `FillsWith`. Lean does not define `M_{X,k} = ‖D_{k+1}^†‖` and does
  not prove that it is the least filling constant, so `M_{X,k}(−y) = M_{X,k}(y)` itself is not
  Lean-checked. The fact that `D(−y)` is the entrywise conjugate of `D(y)` is not a listed theorem.
  It is used only inside the proofs of `torus_fillsWith_conj_iff` and `heis_fillsWith_conj_iff`; in
  the Heisenberg case it concerns `heisD2 = D₂ᵀ`.
- `CoverFourier` proves character orthogonality, Parseval, the convolution identity and the
  block-diagonal filling criterion separately. It does not identify the cellular complex of the
  cover `Y_N` with `ℂ[(ℤ/N)^d] ⊗ C_*(X)`, and it does not assemble the pieces into the statement
  `Fill_k(Y_N) = max_y M_{X,k}(y)` of `lem:p2-fourier`.
