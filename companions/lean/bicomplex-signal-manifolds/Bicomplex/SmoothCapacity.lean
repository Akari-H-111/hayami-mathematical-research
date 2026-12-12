import Mathlib.Analysis.Calculus.BumpFunction.InnerProduct
import Mathlib.MeasureTheory.Integral.DominatedConvergence

noncomputable section
open Filter MeasureTheory
open scoped Topology

namespace Bicomplex

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [FiniteDimensional ℝ E]

def shrinkingBump (r : ℕ → ℝ) (hr : ∀ n, 0 < r n) (n : ℕ) : ContDiffBump (0 : E) :=
  ⟨r n / 2, r n, half_pos (hr n), half_lt_self (hr n)⟩

theorem shrinkingBump_smooth (r : ℕ → ℝ) (hr : ∀ n, 0 < r n) (n : ℕ) :
    ∀ k : ℕ, ContDiff ℝ k (shrinkingBump (E := E) r hr n) :=
  fun _ => (shrinkingBump r hr n).contDiff

theorem shrinkingBump_compact (r : ℕ → ℝ) (hr : ∀ n, 0 < r n) (n : ℕ) :
    HasCompactSupport (shrinkingBump (E := E) r hr n) :=
  (shrinkingBump r hr n).hasCompactSupport

theorem shrinkingBump_one_near_zero (r : ℕ → ℝ) (hr : ∀ n, 0 < r n) (n : ℕ) :
    (shrinkingBump (E := E) r hr n : E → ℝ) =ᶠ[𝓝 0] 1 :=
  (shrinkingBump r hr n).eventuallyEq_one

theorem shrinkingBump_tendsto_zero (r : ℕ → ℝ) (hr : ∀ n, 0 < r n)
    (hlim : Tendsto r atTop (𝓝 0)) {x : E} (hx : x ≠ 0) :
    Tendsto (fun n => shrinkingBump (E := E) r hr n x) atTop (𝓝 0) := by
  have hd : 0 < dist x 0 := dist_pos.mpr hx
  have h : ∀ᶠ n in atTop, r n < dist x 0 := hlim (Iio_mem_nhds hd)
  apply (tendsto_congr' ?_).2 tendsto_const_nhds
  filter_upwards [h] with n hn
  exact (shrinkingBump (E := E) r hr n).zero_of_le_dist hn.le

end Bicomplex

namespace Bicomplex
variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [FiniteDimensional ℝ E] [MeasurableSpace E] [BorelSpace E]

theorem shrinkingBump_sq_integral_tendsto_zero (μ : Measure E) [IsFiniteMeasure μ]
    (hzero : μ {0} = 0) (r : ℕ → ℝ) (hr : ∀ n, 0 < r n)
    (hlim : Tendsto r atTop (𝓝 0)) :
    Tendsto (fun n => ∫ x, (shrinkingBump (E := E) r hr n x)^2 ∂μ) atTop (𝓝 0) := by
  have h := tendsto_integral_of_dominated_convergence (μ := μ)
    (F := fun n x => (shrinkingBump (E := E) r hr n x)^2)
    (f := fun _ => (0 : ℝ)) (fun _ => 1)
  simp only [integral_zero] at h
  apply h
  · intro n
    exact (((shrinkingBump (E := E) r hr n).continuous.pow 2).aestronglyMeasurable)
  · exact integrable_const 1
  · intro n
    filter_upwards [] with x
    have hn := (shrinkingBump (E := E) r hr n).nonneg' x
    have hl := (shrinkingBump (E := E) r hr n).le_one (x := x)
    rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _)]
    nlinarith
  · have hae : ∀ᵐ x ∂μ, x ≠ 0 := by
      rw [ae_iff]
      simpa using hzero
    filter_upwards [hae] with x hx
    simpa using (shrinkingBump_tendsto_zero r hr hlim hx).pow 2

end Bicomplex
