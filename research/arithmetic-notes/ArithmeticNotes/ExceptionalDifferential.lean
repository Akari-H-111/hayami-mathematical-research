import ArithmeticNotes.ExceptionalFiber
import Mathlib.Analysis.Calculus.ContDiff.Operations
import Mathlib.Analysis.Calculus.Deriv.Pi

/-!
# Total differential of the power Laurent potential

We prove differentiability on the open torus before testing the differential on
the coordinate basis. The coefficients come from `hasDerivAt_coordinate`.

Compare SelfSimilarCY at d0f0e4e6b479e5e7e140af14d547b552dd4b0853,
`CriticalLocus.lean` (`laurentTotalDifferential_apply_single`,
`isLaurentCritical_iff_totalDifferential_eq_zero` for the base potential) and
`TowerRegularity.lean` (`stationaryLaurentPoint_hasStrictFDerivAt` for the
composition at exponent `D ^ n`). Here we give the sum of weighted projections
and transfer the exceptional fiber count to the total differential.
-/

namespace ExceptionalFiber

variable {N : ℕ} {κ c : ℂ} {x : Fin 4 → ℂ}

/-- The product denominator stays nonzero locally at every torus point. -/
theorem differentiableAt_potential (N : ℕ) (κ : ℂ) (hx : ∀ i, x i ≠ 0) :
    DifferentiableAt ℂ (potential N κ) x := by
  have hp : (∏ i, x i ^ N) ≠ 0 := Finset.prod_ne_zero_iff.mpr fun i _ => pow_ne_zero N (hx i)
  have h : ContDiffAt ℂ 1 (potential N κ) x := by
    unfold potential
    fun_prop
  exact h.differentiableAt one_ne_zero

/-- Each slice determines the value of the total derivative on one basis vector. -/
theorem fderiv_potential_eq_iff (N : ℕ) (κ : ℂ) (hx : ∀ i, x i ≠ 0)
    (L : (Fin 4 → ℂ) →L[ℂ] ℂ) :
    fderiv ℂ (potential N κ) x = L ↔ ∀ i,
      HasDerivAt (fun t => potential N κ (Function.update x i t)) (L (Pi.single i 1)) (x i) := by
  have h := (differentiableAt_potential N κ hx).hasFDerivAt
  have hs (i : Fin 4) := h.comp_hasDerivAt_of_eq (x i) (hasDerivAt_update x i (x i))
    (Function.update_eq_self i x).symm
  constructor
  · rintro rfl
    exact hs
  · intro hL
    apply ContinuousLinearMap.coe_injective
    apply (Pi.basisFun ℂ (Fin 4)).ext
    intro i
    rw [Pi.basisFun_apply]
    exact (hs i).unique (hL i)

/-- The complex Fréchet derivative written as a sum of coordinate projections. -/
theorem hasFDerivAt_potential (N : ℕ) (κ : ℂ) (hx : ∀ i, x i ≠ 0) :
    HasFDerivAt (potential N κ)
      (∑ i, ((N : ℂ) * x i ^ (N - 1) / x i ^ N * (x i ^ N - κ / ∏ j, x j ^ N)) •
        (ContinuousLinearMap.proj i : (Fin 4 → ℂ) →L[ℂ] ℂ)) x := by
  have hd := (differentiableAt_potential N κ hx).hasFDerivAt
  suffices fderiv ℂ (potential N κ) x = _ by rwa [this] at hd
  apply (fderiv_potential_eq_iff N κ hx _).mpr
  intro i
  simpa [sum_apply, Pi.single_apply] using
    hasDerivAt_coordinate N κ (fun j => Units.mk0 (x j) (hx j)) i

/-- No positivity assumption on the exponent is needed for the slice test. -/
theorem fderiv_potential_eq_zero_iff (N : ℕ) (κ : ℂ) (hx : ∀ i, x i ≠ 0) :
    fderiv ℂ (potential N κ) x = 0 ↔
      ∀ i, HasDerivAt (fun t => potential N κ (Function.update x i t)) 0 (x i) :=
  fderiv_potential_eq_iff N κ hx 0

theorem criticalOnLevel_iff_fderiv (N : ℕ) (κ c : ℂ) (z : Torus) :
    CriticalOnLevel N κ c z ↔ potential N κ (fun i => z i) = c ∧
      fderiv ℂ (potential N κ) (fun i => z i) = 0 :=
  and_congr_right fun _ => (fderiv_potential_eq_zero_iff N κ (fun i => (z i).ne_zero)).symm

/-- For positive exponents the critical level is the same diagonal power fiber. -/
theorem level_and_fderiv_eq_zero_iff (hN : 0 < N) (κ c : ℂ) (z : Torus) :
    potential N κ (fun i => z i) = c ∧ fderiv ℂ (potential N κ) (fun i => z i) = 0 ↔
      c ^ 5 = 5 ^ 5 * κ ∧ ∀ i, (z i : ℂ) ^ N = c / 5 :=
  (criticalOnLevel_iff_fderiv N κ c z).symm.trans (criticalOnLevel_iff hN κ c z)

/-- Count the points of the exceptional level where the total derivative vanishes. -/
theorem card_fderiv_eq_zero_on_level (hN : 0 < N) (hκ : κ ≠ 0) (hc : c ^ 5 = 5 ^ 5 * κ) :
    Nat.card {z : Torus // potential N κ (fun i => z i) = c ∧
      fderiv ℂ (potential N κ) (fun i => z i) = 0} = N ^ 4 := by
  rw [← Nat.card_congr (Equiv.subtypeEquivRight (criticalOnLevel_iff_fderiv N κ c))]
  exact card_criticalOnLevel hN hκ hc

end ExceptionalFiber
