# Paper III: independent check, Terra

Base: `3036c331a69dd1b20dd43ea524d65797209d1400`. Scope: Sections 4–5, their introduction claims, verification coverage and figures. Status labels concern the reasoning checked here; external theorems are dependencies, not independently reproved.

## Publication-blocking corrections

1. **Lean statement, Section 5, line 408 — VALID WITH A FIX.** `InfoTop.lamMinus_bounds` assumes `0 ≤ s² ≤ 8`; the sentence states the bound without this condition. The bound is false for arbitrary `s² ≥ 0`: at `s²=100`, `s⁴/17 > 588`, while `λ₋ < 101`. Replace the bullet with:

   > `InfoTop.lamMinus_pos` and `InfoTop.lamMinus_bounds`: `λ₋ > 0` for `s² > 0`; if `0 ≤ s² ≤ 8`, then `s⁴/17 ≤ λ₋ ≤ s⁴`. These bounds enter (5.3).

   The condition holds for the unitary characters in the application. `LEAN_COVERAGE.md` states it correctly.

2. **Figure 6(a), caption and legend — VALID WITH A FIX.** The code plots `min{2, 1+2/(1+α)}`, but the legend and caption give `1+2/(1+α)`. The stated expression exceeds 2 for `0<α<1`. Replace both occurrences by `min{2, 1+2/(1+α)}`.

3. **Figure 2(a), caption — VALID WITH A FIX.** The positive minimum is over the torsion grid, not over the zero oval. Replace the opening with:

   > (a) The minimum `g(N) = min{|G(y)| : y ∈ T²[N], G(y) ≠ 0} = Fill₃(X₁,N)⁻¹` for `2 ≤ N ≤ 2000`, for the curved characteristic oval `G(y) = 0`, ...

4. **Figure 5(a,b), caption — VALID WITH A FIX.** The plotted landscape is clipped at 6.2; the script also replaces denominators at most `10⁻¹²` by `10⁻¹²`. At exact zeros the paper sets `M=0`. Replace the first caption sentence by:

   > Three sampled views of `min{6.2, ln(1 + 1/max(σ,10⁻¹²))}` for the curved `(G², GH)` complex on `[-1/2,1/2]²`, with `σ=|G| sqrt(G²+H²)`; this display fills in the zero set and clips the height.

   This is separate from the known coarse-ridge issue.

## Section 4

- **Uniformity theorem — VALID**, conditional on the cited analytic curve selection theorem. The exterior-power identity gives `ΔR/ΔR−1 ≍ σR²`; the order of a sum of squared real-arc moduli is twice the least minor order. For rational `ρ`, the comparison quotient is semialgebraic. Curve selection rules out both unboundedness and approach to zero. A single nontrivial Nash arc forces rationality for any real exponent. The structural test uses constant positive rank, the uniform lower bound and the `O(|z|^{m+1})` perturbation.
- **Example 4.2, first row — VALID.** Axis orders give the two sharp exponents; the universal cover of `T² ∨ S³` is 2-connected, and its third homotopy module is its free third homology module. Four-cell attachments realize the row.
- **Example 4.2, curved row — VALID.** `G=H−K`, `K≈v²`; the specified Nash arcs have distance order `N` and denominator order `N+min(N,2L)`. The two values 2 and 3/2 follow.
- **Curved shell lemma — VALID**, subject to the external mass transference theorem. For distinct primes Fourier coefficients yield the stated `1/(3pℓ)` bound uniformly in centers. The variance estimate and prime reciprocal divergence yield full measure when `a+b<1`. Fubini gives a full-measure normal limsup for almost every tangential coordinate; the one-dimensional ball theorem applies to each such section, and Fatou gives the `1+η` lower bound. The endpoint `a+b=1` follows by narrowing targets. The upper covering bound also holds for `b≥1`.
- **Double-transition theorem — VALID.** The `q²` inverse branches and shell covering give the displayed cost. The derivative changes sign at 3. The core lower bound is used only when its tangential exponent is below 1; the collar handles the remaining range. Exact-hit curves have dimension 1 and do not alter the stated spectrum. Area summability gives nullity above `4/3`; the paper does not assert the critical measure.
- **Remark on threshold 8 — VALID.** A single long-side ball yields `3/(1+α/4)` and crosses the short-side bound at 8. No exact isolated-core formula follows from this observation.
- **Variable-width theorem and breakpoint example — VALID.** A dyadic shell changes `h` by `O(1/log q)`, so its width changes by a bounded factor. Summation is uniform in scale. The lower bound at a maximizing scale requires `θ*<1` and follows from the shell lemma. The three example values are `11/9`, `15/8`, `13/10`.
- **Finite-contact corollary — VALID.** The sublevel width is `min(q^(−t/2), q^(−t)|v|^(−ℓ))`. The affine profile has derivative sign `2ℓ−1−t`. The maximizing scale is admissible when the bulge wins; otherwise the regular collar wins. The area estimate has a logarithm for `ℓ=1`.
- **Scope remark — VALID.** The endpoint measure and irrationally rotated bulges are not established by the given arguments.

External checks: Coste, [Theorem 1.15](https://perso.univ-rennes1.fr/michel.coste/polyens/RASroot.pdf), supplies a Nash curve in a semialgebraic set approaching a closure point. Beresnevich–Velani, [Theorem 2](https://annals.math.princeton.edu/wp-content/uploads/annals-v164-n3-p06.pdf), supplies the Euclidean ball mass transference used for `f(r)=r^η`. The cited sources are inputs, not computations by the scripts.

## Section 5

- **Filling-faithful example — VALID.** Pullback of absolute distance under `σρ` is a pseudometric; on the rank-drop locus `σρ=0`.
- **Weyl lemma — VALID.** The min–max proof covers rectangular matrices and zero singular values.
- **Theorem 5.4(1) — VALID.** Aligned SVDs attain the singular-value lower bound. Integral Laurent coefficients give `D(−y)=conj D(y)`. Paper II's Koszul and Heisenberg statements supply the stated lists; `s²≤8` gives the displayed constants.
- **Theorem 5.4(2a,b) — VALID.** Holonomy gives necessity; a spanning forest gives sufficiency. Surjectivity of the integral voltage map is equivalent to trivial annihilator, including exclusion of finite-index proper subgroups. Entrywise errors bound cycle holonomy errors and hence the flat distance.
- **Theorem 5.4(2c) — VALID**, with the usual cellular dual graph of a closed oriented surface. Transposing `D₂` and rescaling columns gives the twisted incidence matrix. The dual graph carries the surjective marking. Paper I's cited bridge theorem covers loopless labelled multigraphs, including the `2×2` grid.
- **Theorem 5.4(2d) — VALID.** Independent row phases give the one-column distance formula; the distance to the sign quotient is linear at `1/2`, while the gauge distance is quadratic. The Heisenberg support is a tree and its nonconstant entries give the stated orbit classes and bounds.
- **Theorem 5.4(3,4) — VALID.** Paper II's ray theorem requires a ray not contained in the rank-drop locus, as stated. Along it `δ≈|t|^r`, so no inverse Hölder exponent greater than `1/r` is possible. The Heisenberg example attains `1/2`; the Koszul example supplies the exponent-one sharpness example. This does not establish an inverse Hölder bound at `1/r` in general.
- **Corollary 5.6 — VALID**, conditional on the cited Paper II non-formality theorem and the earlier paper's `8₂₀` calculation. Parts (1) and (3) follow directly from the theorem.
- **Remarks on dependencies, cell structure and character map — VALID**, conditional on the cited homotopy comparison. The local map `y ↦ |y|y` has the claimed radial quadratic behavior.
- **Introduction claims for Sections 4–5 — VALID WITH A FIX.** Replace “any filling-faithful metric is at best Hölder-1/r” by “for any filling-faithful pseudometric, the inverse estimate `d_T(y,y₀) ≤ C δ(y,y₀)^θ` fails for every `θ > 1/r`.” This states the proved obstruction without suggesting that the endpoint estimate exists in general.

## Verification

- `~/mamba/envs/arithscope/bin/python -B papers/information-topology/paper3/scripts/verify_p3_anisotropic.py`: **PASS 75,835**. Exact symbolic identities, Taylor coefficients, norm inequalities, rational grids and finite prime-overlap examples; high-precision local diagnostics. It does not prove the arc criterion, covariance for every prime pair, infinite recurrence, measure or Hausdorff dimension.
- `~/mamba/envs/arithscope/bin/python -B papers/information-topology/paper3/scripts/verify_p3_nogo.py`: **PASS 2,015**. Exact matrix identities for the specified examples, grid sizes 1–3 and Heisenberg characteristic polynomial; seeded floating-point tests of Weyl/SVD, gauge formulas and selected spectra. It does not prove the general gauge, surface, Hölder or dichotomy theorems. In particular the grid checks do not themselves prove all `n≥2`.
- `~/mamba/envs/arithscope/bin/python -B companions/lean/information-topology/verify_lean.py`: **PASS**. Output is on internal `/System/Volumes/Data` at `~/lean-build/information-topology`. Lean 4.34.0, Mathlib `7801e84`; 13 modules, 126 declarations, zero forbidden tokens, permitted axiom audit and coverage inventory pass. This replay checks compilation and inventory, not the fidelity of natural-language summaries.
- The Section 5 conjugation, torus collapse, chain identities and Heisenberg characteristic-root statements match their named Lean source, including the Heisenberg transpose distinction. The `lamMinus_bounds` hypothesis omission is item 1 above. The README correctly limits the formal claim to the named declarations. The theorem inventory comparison does not check every natural-language row against every Lean hypothesis; a complete independent row-by-row audit of the 37 new declarations remains **OPEN**.

## Figures

- Figure 1: caption and `build_p3_extra_figures.py` specify the six base windows, 12 cover singular values and `18×12` direct SVD. Source comparison performed; independent visual and numerical replay **OPEN**.
- Figure 2: grid domain correction above. Known tone-only group distinction remains.
- Figure 3: known 46.0 versus 46.8 cap discrepancy remains.
- Figure 4: source and caption use `N=47240`, `w=(21,−13)`, 15.29 and 46.8; the `608` count is quoted in the builder, not independently asserted there. Independent replay and visual inspection **OPEN**.
- Figure 5: clipped display correction above; known coarse ridge remains. Panel (c) computes the captioned three `σ` levels.
- Figure 6: isotropic cap correction above. Both finite-contact curves and shell derivative agree with the Section 4 formulas in the builder.
- Figure 7: TikZ draws the stated cell structures and pgfplots evaluates the three captioned formulas. A complete rendered visual inspection remains **OPEN**.
- Known build issues remain: PDF creation-date metadata changes three bound hashes; Section 6.4 attributes all Section 3–4 figures to the original builder despite the extra builder. Builders were not run because they overwrite hash-bound figure files.

The unresolved row-by-row Lean audit and visual figure inspection prevent a claim that every requested check is complete. No manuscript files were changed.
