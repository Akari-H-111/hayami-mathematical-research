# Paper III check: row-by-row Lean audit

Checker: `claude-opus-5.5-p3lean@claude-code` (independent; not a panel author).
Base: `research/paper3-figures` at `3036c33`. Branch `research/paper3-check-lean`.
Scope: the 37 Paper III declarations in `companions/lean/information-topology/LEAN_COVERAGE.md`
(modules `CurvedLocus`, `GaugeNoGo`, `CoverFourier`, `HeisenbergSpectrum`), and every sentence of
the paper or its README that cites a Lean declaration or calls a result Lean-checked.
Method: I read the four Lean sources and the definitions that they use from `HigherDegreeCore`.
I compared each statement with its coverage row, its row in Table `tab:p3-lean-new`
(`sections/p3_sec5_nogo_and_lean.tex:461-512`) and every prose citation. I did not rebuild,
because Terra's replay of `verify_lean.py` passed. No paper file was changed.

## Summary

| Severity | Item |
|---|---|
| Blocks publication | F1: `sec5:408` states the bound of `lamMinus_bounds` without its hypothesis `0 ≤ s² ≤ 8` (same as Terra's item 1; confirmed). |
| Should fix | F2: `sec5:522` and `LEAN_COVERAGE.md:353-354` call `D(−y) = conj D(y)` checked for Heisenberg; it is only a local step inside a proof, and only for `heisD2 = D₂ᵀ`. |
| Should fix | F3: `LEAN_COVERAGE.md:352-353` says `M_{X,k}(−y) = M_{X,k}(y)` is proved; Lean has no `M_{X,k}`. |
| Wording | F4–F8 (see below). |

- 37 of 37 declarations: the Lean statement, the coverage row and the paper's table row agree. No row says more or less than Lean.
- MISSING: none. Every prose claim of Lean coverage is backed by a listed declaration.
- No sentence calls a whole theorem Lean-checked when Lean covers only a finite instance or one step. Two sentences come close (F2, F3).
- The count 126 = 89 + 37 is correct (see "Count").

## Per-declaration audit

Abbreviations: "Cov" is the row in `LEAN_COVERAGE.md`; "Tab" is the row in `tab:p3-lean-new`;
"Prose" lists other citations by `file:line` (sections are in `papers/information-topology/paper3/sections/`).

### Module 10 `CurvedLocus` (9)

| Declaration | Lean statement (hypotheses → conclusion) | Cov | Tab | Prose | Verdict |
|---|---|---|---|---|---|
| `curve_slice` | `∀ y : ℝ`, `2cos(2π/3)+2cos(2πy)−1 = −4sin²(πy)` | = | = | none | MATCH |
| `G_sub_H` | `∀ y₁ y₂ : ℝ`, `(2cos2πy₁+2cos2πy₂−1)−(2cos2πy₁+1) = −4sin²(πy₂)` | = | = | `sec4:171-173` (see F7) | MATCH |
| `golden_zero` | `2cos(π/5)+2cos(3π/5)−1 = 0` | = | = | none | MATCH |
| `sixth_quarter_zero` | `2cos(2π/6)+2cos(2π/4)−1 = 0` | = | = | none | MATCH |
| `order_three_zero` | `2cos(2π/3)+2cos 0−1 = 0` | = | = | none | MATCH |
| `curvature_bracket_pos` | `c u v : ℝ`, `0<c<4`, `u+v=c/2` → `(c/2)(1−c²/16) ≤ (c/2)(1−uv) ∧ 0 < (c/2)(1−c²/16)` | = | = | `sec5:521` (scope only) | MATCH. Equals the inequality in `sec3` eq. `p3-curvature` after dividing by `128π⁴`; the paper does not claim the curvature formula itself is Lean-checked. |
| `curved_slice_witness_bound` | `N a : ℕ`, `0<N`, `N=3a` → `\|2cos(2πa/N)+2cos(2π·1/N)−1\| = 4sin²(π/N) ∧ 4sin²(π/N) ≤ 4π²/N²` | = | = | none | MATCH |
| `bulge_row_norm_sq` | `G H : ℝ` → `\|G²\|²+\|GH\|² = G²(G²+H²) ∧ ∀ v, G−H = −4sin²(πv) → … = G²(G²+(G+4sin²πv)²)` | = | = | none | MATCH |
| `bulge_comparison` | `g K : ℝ`, `0≤K` → `(\|g\|+K)/(1+√2) ≤ √(g²+(g+K)²) ≤ 2(\|g\|+K)` | = | = | none | MATCH. Same constants as the prose proof in `sec4:202-204`. |

### Module 11 `GaugeNoGo` (14)

| Declaration | Lean statement | Cov | Tab | Prose | Verdict |
|---|---|---|---|---|---|
| `norm_one_sub_conj` | `∀ z : ℂ`, `‖1−z̄‖ = ‖1−z‖` | = | = | none | MATCH |
| `heis_D1_mul_D2` | any `CommRing R`, `u v : R`: `[u−1, v−1, 0]·[[1−v,0,0],[u−1,0,0],[−1,u−1,v−1]] = 0` | = | = | `sec5:406` | MATCH. The matrices equal Paper II's displayed `D₁`, `D₂` (`renewal-v1/sections/p2_opus_nonformality.tex:509-511`) entry by entry, signs included. |
| `torus_D1_mul_D2` | any `CommRing R`: `[u−1, v−1]·[1−v; u−1] = 0` | = | = | `sec5:406` | MATCH. `D₂` equals `sec5:110`. |
| `exists_phase_conj` | `∀ w : ℂ, ∃ a, ‖a‖=1 ∧ w̄ = a w` | = | = | none | MATCH |
| `diagonal_mem_unitaryGroup` | `‖a‖=‖b‖=1` → `diag(a,b) ∈ U(2)` | = | = | none | MATCH |
| `one_face_torus_diag_collapse` | `∀ u v : ℂ, ∃ U ∈ U(2), ∃ V ∈ U(1)`, both diagonal, `torusCol ū v̄ = U·torusCol u v·Vᴴ` | = | = | `sec5:405` (see F4) | MATCH. The statement is existential. |
| `fillsWith_of_isometric_intertwine` | over any `NontriviallyNormedField 𝕜`; `σ_E`, `σ_F` norm-preserving (not necessarily linear), `σ_F∘σ_F = id`, `∂σ_E = σ_F∂'`, `∂'σ_E = σ_F∂`, `FillsWith ∂ M` → `FillsWith ∂' M` | = (but see F8) | = | none | MATCH |
| `norm_euclConj` | `‖x̄‖ = ‖x‖` on `EuclideanSpace ℂ ι`, `ι` finite | = | = | none | MATCH |
| `euclConj_euclConj` | `x̄̄ = x` | = | = | none | MATCH |
| `matCLM_map_conj` | `Ā x̄ = conj(A x)` | = | = | none | MATCH |
| `matCLM_map_conj_symm` | `A x̄ = conj(Ā x)` | = | = | none | MATCH |
| `conj_matrix_gram_equiv` | `∀ A : Matrix m n ℂ`: `Āᴴ Ā = (AᴴA).map conj ∧ ∀ M, FillsWith (matCLM Ā) M ↔ FillsWith (matCLM A) M` | = | = | `sec5:402` | MATCH (row). The negative-scope note at `LEAN_COVERAGE.md:352` overstates it (F3). |
| `heis_fillsWith_conj_iff` | `∀ u v M`: `FillsWith (matCLM (heisD2 ū v̄)) M ↔ FillsWith (matCLM (heisD2 u v)) M` | = | = | `sec5:403-404` | MATCH. `sec5:404` correctly says that this concerns `heisD2 = D₂ᵀ`, not `D₂`. |
| `torus_fillsWith_conj_iff` | `∀ u v M`: same for `torusCol` | = | = | `sec5:403` | MATCH |

### Module 12 `CoverFourier` (9)

| Declaration | Lean statement | Cov | Tab | Prose | Verdict |
|---|---|---|---|---|---|
| `char_orthogonality` | finite `AddCommGroup G`: `𝔼_a conj ψ(a) φ(a) = [ψ=φ]` | = | = | none | MATCH |
| `zmodPi_char_orthogonality` | `[NeZero N]`, `G=(ZMod N)^d`: `Σ_a conj ψ(a) φ(a) = N^d·[ψ=φ]` | = | = | none | MATCH (`N ≥ 1` is implicit in both texts; harmless) |
| `dft_translate` | `dft (a ↦ f(a−g)) ψ = conj ψ(g)·dft f ψ` | = | = | none | MATCH |
| `dft_conv` | `dftVec (C⋆f) ψ = symbolAt C ψ *ᵥ dftVec f ψ` | = | = | none | MATCH |
| `char_dual_orthogonality` | `Σ_ψ ψ(a) conj ψ(b) = \|G\|·[a=b]` | = | = | none | MATCH |
| `dft_parseval` | scalar `f : G → ℂ`: `Σ_ψ conj f̂ f̂ = \|G\| Σ_a conj f f` | = | = | `sec5:523` ("for scalar functions") | MATCH |
| `dft_norm_sq` | scalar `f`: `Σ_ψ ‖f̂(ψ)‖² = \|G\| Σ_a ‖f(a)‖²` | = | = | none | MATCH |
| `blockDiag_apply` | `(⊕B)(x)_y = B_y(x_y)` (definitional) | = | = | none | MATCH |
| `fillsWith_blockDiag_iff` | finite `Y`, any `𝕜`, `0 ≤ M`: `FillsWith (⊕_y B_y) M ↔ ∀ y, FillsWith B_y M` (ℓ² norms) | = | = | `sec5:523` | MATCH |

### Module 13 `HeisenbergSpectrum` (5)

| Declaration | Lean statement | Cov | Tab | Prose | Verdict |
|---|---|---|---|---|---|
| `heisD2_eq_transpose` | `heisD2 u v = (heisPaperD2 u v)ᵀ` | = | = | `sec5:404` | MATCH. `heisPaperD2` equals Paper II's `D₂` entry by entry. |
| `heisGram_eq_map_conj` | `heisGram u v = (D₂ᴴ D₂).map conj` | = | = | none | MATCH |
| `heisPaperGram_charDet_eq_zero_iff` | `∀ u v : ℂ, t : ℝ`: `det(t·1 − D₂ᴴD₂) = 0 ↔ t=0 ∨ t=λ₊(s²) ∨ t=λ₋(s²)`, `s² = heisS2 u v` | = | = | `sec5:407`, `sec5:524` | MATCH |
| `lamMinus_pos` | `s2 : ℝ`, `0 < s2` → `0 < λ₋(s2)` | = | = | `sec5:408` ("for `s>0`"; equivalent since `s ≥ 0`) | MATCH |
| `lamMinus_lt_lamPlus` | `0 ≤ s2` → `λ₋ < λ₊` | = | = | `sec5:524` | MATCH |

### Papers I–II declarations cited by Paper III (outside the 37)

| Declaration | Lean statement | Prose | Verdict |
|---|---|---|---|
| `fillsWith_of_homotopy` (Module 9) | `∂₁∂₂=0`, chain maps `f`, `g` in degrees 1–2, `g₁f₁ − id = ∂₂H₁ + H₀∂₁`, `0≤M'`, `FillsWith ∂'₂ M'` → `FillsWith ∂₂ (‖g₂‖‖f₁‖M' + ‖H₁‖)` | `sec5:386` "checks the algebraic step of that comparison at one character" | MATCH. It is also one direction only; optional wording in F6. |
| `lamMinus_bounds` (Module 9) | `0 ≤ s2`, `s2 ≤ 8` → `s2²/17 ≤ λ₋ ∧ λ₋ ≤ s2²` | `sec5:408` | **FIX (F1)** |

## Fixes

**F1 (blocks publication). `sections/p3_sec5_nogo_and_lean.tex:408`.** The sentence drops the
hypothesis `0 ≤ s² ≤ 8`, and the bound is false without it (Terra: at `s² = 100`, `s⁴/17 > 588`
while `λ₋ < 101`). Replace the bullet with:

```latex
\item \leanid{InfoTop.lamMinus_pos} and \leanid{InfoTop.lamMinus_bounds}: $\lambda_->0$ for $s>0$, and $s^4/17\le\lambda_-\le s^4$ if $0\le s^2\le8$. By \leanid{InfoTop.heisS2_le_eight}, $s^2\le8$ when $\abs u=\abs v=1$. These bounds enter \eqref{eq:p3-heis-unitary}.
```

This text replaces Terra's replacement for the same bullet (`CHECK_TERRA.md`, item 1). It also cites
`heisS2_le_eight`, which is why the hypothesis holds on the unit torus. Apply only one of the two.

**F2 (should fix). `sections/p3_sec5_nogo_and_lean.tex:522` and `LEAN_COVERAGE.md:353-354`.**
"The identity `D(−y) = conj D(y)` is checked only for the Heisenberg and one-face torus boundaries."
No listed declaration states this identity. It appears only as a local `have` inside the proofs of
`heis_fillsWith_conj_iff` and `torus_fillsWith_conj_iff`. For Heisenberg it is stated for
`heisD2 = D₂ᵀ`, not for the paper's `D₂`. By the paper's own rule (`sec5:518`), it is therefore not
Lean-checked as a statement. Replace the last sentence of the bullet at `sec5:522` with:

```latex
The identity $D(-y)=\overline{D(y)}$ is not a listed theorem. It is used only inside the proofs of \leanid{InfoTop.torus_fillsWith_conj_iff} and \leanid{InfoTop.heis_fillsWith_conj_iff}, and in the Heisenberg case only for \leanid{heisD2}$=D_2^{\mathsf T}$.
```

In `LEAN_COVERAGE.md:353-354`, replace "The fact that `D(−y)` is the entrywise conjugate of `D(y)` is checked
only for the Heisenberg and one-face torus boundaries." with:

> The fact that `D(−y)` is the entrywise conjugate of `D(y)` is not a listed theorem. It is used only inside the proofs of `torus_fillsWith_conj_iff` and `heis_fillsWith_conj_iff`; in the Heisenberg case it concerns `heisD2 = D₂ᵀ`.

**F3 (should fix). `LEAN_COVERAGE.md:352-353`.** "The statement `M_{X,k}(−y) = M_{X,k}(y)` is proved
for every complex matrix through `conj_matrix_gram_equiv`." Lean does not define
`M_{X,k} = ‖D_{k+1}^†‖`, and it does not prove that this is the least `FillsWith` constant. It proves
only that `A` and `Ā` have the same `FillsWith` constants. Replace with:

> For every complex matrix `A`, `conj_matrix_gram_equiv` proves that `A` and `Ā` have the same filling constants in the sense of `FillsWith`. Lean does not define `M_{X,k} = ‖D_{k+1}^†‖` and does not prove that it is the least filling constant, so `M_{X,k}(−y) = M_{X,k}(y)` itself is not Lean-checked.

The same overstatement is in the module docstring at `InfoTop/GaugeNoGo.lean:19-21` ("this says
`M_{X,k}(-y) = M_{X,k}(y)` for these two complexes"). For Heisenberg, that sentence also concerns
`D₂ᵀ`. A comment does not affect the proofs; correct it the next time the module is edited.

**F4 (wording). `sections/p3_sec5_nogo_and_lean.tex:405`.** The sentence says "explicit diagonal
unitaries". The Lean statement only says that they exist. Replace with:

```latex
\item \leanid{InfoTop.one_face_torus_diag_collapse}: for every $y$ there are diagonal unitaries $U$ ($2\times2$) and $V$ ($1\times1$) with $D_2(-y)=UD_2(y)V^*$ for the one-face torus.
```

**F5 (wording). `sections/p3_sec1_intro.tex:42` (overview table, row for Section 5).** The cell
"2{,}015 checks + Lean 4.34.0 (37 new)" places all 37 theorems in Section 5. But `CurvedLocus` (9)
supports Sections 3–4, and `CoverFourier` (9) supports the cover lemma. Replace the cell with:

```latex
2{,}015 checks + Lean 4.34.0 (\leanid{GaugeNoGo}, \leanid{HeisenbergSpectrum})
```

The caption at `sec1:45` already points to \cref{sec:p3-verification} for the full list.
The bare "Lean" in rows `sec1:38` and `sec1:40` is acceptable, because `sec5:521-525` limits it.
For parallel wording, use "Lean (\leanid{CurvedLocus})" in both rows.

**F6 (optional). `sections/p3_sec5_nogo_and_lean.tex:386`.** To match `LEAN_COVERAGE.md`
("one character and one direction"), replace "at one character" with "at one character and in one
direction".

**F7 (wording). `sections/p3_sec4_anisotropic.tex:171`.** "bounded Lean counterpart" has no clear
meaning; `G_sub_H` holds for all real `y₁`, `y₂`. Replace with "For its Lean counterpart".

**F8 (wording).**
- `LEAN_COVERAGE.md:243`: "All other rows are over `ℂ`" is wrong for `fillsWith_of_isometric_intertwine`, which holds over any nontrivially normed field. Replace with "All other rows are over `ℂ`, except `fillsWith_of_isometric_intertwine`, which holds over any nontrivially normed field."
- `paper3_congruence_anisotropic_filling.tex:31` ("37 new declarations"): the four modules add 37 theorems and also 9 definitions (`torusCol`, `matCLM`, `euclConj`, `dft`, `dftVec`, `symbolAt`, `groupRingApply`, `blockDiag`, `heisPaperD2`). Replace "declarations" with "theorems".
- `README.md:55`: replace "Only the 126 declarations listed" with "Only the 126 theorems listed".
- `LEAN_COVERAGE.md:34`: "They import Modules 1–9" is not accurate. `CurvedLocus` imports only Mathlib, and the other three import `HigherDegreeCore` (and Mathlib). Replace with "They import only Mathlib and `HigherDegreeCore`, and they do not change Modules 1–9." 

## MISSING

None. I listed every `Lean`/`InfoTop` occurrence in the main `.tex` file, the preamble, `sections/*.tex`
and `README.md` (103 lines). I read the Lean subsections `sec5:398-529` directly. A recursive search of
`papers/information-topology/paper3/` (without `checks/`) finds no other file with a claim: the hits in
`SHA256SUMS.txt` are file names, and the hit in `scripts/build_p3_figures.py` is the word "clean".
The main file inputs only the preamble and the five section files; figures are included as PDF or PNG. The prose claims are at `sec4:171`, `sec5:386`, `sec5:400-410`,
`sec5:516-525`, the overview table `sec1:38-42`, the abstract and the README. Each one is backed by a
listed declaration. The claim at `sec5:524` ("`0<λ₋<λ₊` when `s²>0`") combines
`heisPaperGram_charDet_eq_zero_iff`, `lamMinus_pos` and `lamMinus_lt_lamPlus` with `s2 := heisS2 u v`;
that combination is immediate.

## Whole theorem versus instance or step

No sentence calls a whole theorem Lean-checked.
- Section 3: the 20-zero classification, the `N^{−4/3}` and `N^{−7/3}` bounds and the curvature formula are stated as not formalized (`sec5:521`). The overview row `sec1:38` lists "Mann 20-zero classification" and "Lean" in one row; `sec5:521` removes the ambiguity.
- Section 4: `sec4:171-173` limits `G_sub_H` to the identity.
- Section 5: `sec5:400`, `sec5:410`, `sec5:522` and `sec5:524` limit Lean to algebraic inputs. `F₁ = λ₋^{−1/2}`, Weyl, the gauge distances, the holonomy criterion, the surface duality and the Hölder obstruction are excluded.
- The two near-misses are F2 (a step inside a proof presented as checked) and F3 (in the coverage file, not the paper).

## Count

- Sources: `theorem` declarations per module (no `lemma`, no `private`): 4, 3, 9, 15, 13, 8, 10, 8, 19 in Modules 1–9 (sum 89); 9, 14, 9, 5 in Modules 10–13 (sum 37). Total 126.
- `git diff 9cc2dc3 HEAD -- companions/lean/information-topology/` shows only additions to Modules 10–13, `Audit.lean`, `verify_lean.py` and `LEAN_COVERAGE.md`. Modules 1–9 are unchanged. The three deleted lines of `LEAN_COVERAGE.md` are prose (module count, result line, one scope sentence). No Module 1–9 table row changed.
- The 37 names are the same set in four places: the sources, the coverage tables for Modules 10–13, the longtable `tab:p3-lean-new`, and `Audit.lean`. `Audit.lean` has 139 `InfoTop.*` tokens: 126 theorem names plus 13 `import` lines.
- Table `tab:p3-lean-modules` (9, 14, 9, 5; 89; 126), the abstract, `sec5:433-436` and `README.md:43,55` agree with these counts.

**126 = 89 + 37: correct.**
