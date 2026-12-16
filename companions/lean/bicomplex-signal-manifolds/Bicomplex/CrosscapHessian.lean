import Mathlib.Analysis.Calculus.FDeriv.CompCLM
import Mathlib.Analysis.Calculus.FDeriv.Symmetric
import Mathlib.Analysis.Calculus.LocalExtr.Basic
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
# A lower bound from the Hessian of a scalar determinant

For the intrinsic cross-cap context see Hasegawa et al., arXiv:1409.0281,
Definition 4.1 and Proposition 4.3. Here δ is a real function and the
symmetric Hessian has entries a, b, c. Its determinant Δ = ac - b²
is distinct from the function δ. All hypotheses are local.
-/

namespace Bicomplex

open Filter Metric
open scoped Topology

variable {a b c : ℝ}

theorem crosscap_hessian_identity (a b c x y : ℝ) :
    (a + c) * (a * x ^ 2 + 2 * b * x * y + c * y ^ 2) -
      (a * c - b ^ 2) * (x ^ 2 + y ^ 2) =
    (a * x + b * y) ^ 2 + (b * x + c * y) ^ 2 := by
  ring

/-- Positive semidefiniteness and nonsingularity give both signs needed for division. -/
theorem crosscap_hessian_det_trace_pos
    (hpsd : ∀ x y : ℝ, 0 ≤ a * x ^ 2 + 2 * b * x * y + c * y ^ 2)
    (hne : a * c - b ^ 2 ≠ 0) : 0 < a * c - b ^ 2 ∧ 0 < a + c := by
  have ha : 0 ≤ a := by simpa using hpsd 1 0
  have hc : 0 ≤ c := by simpa using hpsd 0 1
  have hap : 0 < a := by
    refine ha.lt_of_ne fun h => ?_
    subst a
    have hb : b ≠ 0 := by intro hb; simp [hb] at hne
    have hneg := mul_pos (show 0 < c + 2 by linarith) (sq_pos_of_ne_zero hb)
    linarith only [hneg, hpsd (-(c + 1)) b]
  have h : 0 ≤ a * (a * c - b ^ 2) := by linarith only [hpsd (-b) a]
  exact ⟨(nonneg_of_mul_nonneg_right h hap).lt_of_ne hne.symm, add_pos_of_pos_of_nonneg hap hc⟩

/-- An error of at most Δ/(4τ) times the squared radius leaves the same
positive lower bound for the normalized function. -/
theorem crosscap_taylor_lower {x y δ : ℝ}
    (ht : 0 < a + c) (hr : 0 < x ^ 2 + y ^ 2)
    (herr : |δ - (a * x ^ 2 + 2 * b * x * y + c * y ^ 2) / 2| ≤
      (a * c - b ^ 2) / (4 * (a + c)) * (x ^ 2 + y ^ 2)) :
    (a * c - b ^ 2) / (4 * (a + c)) ≤ δ / (x ^ 2 + y ^ 2) := by
  have hq : (a * c - b ^ 2) / (4 * (a + c)) * (x ^ 2 + y ^ 2) ≤
      (a * x ^ 2 + 2 * b * x * y + c * y ^ 2) / 4 := by
    rw [div_mul_eq_mul_div, div_le_iff₀ (by positivity)]
    linarith only [crosscap_hessian_identity a b c x y, sq_nonneg (a * x + b * y),
      sq_nonneg (b * x + c * y)]
  apply (le_div_iff₀ hr).mpr
  linarith only [hq, (abs_le.mp herr).1]

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

/-- A derivative bound on a single closed ball gives a quadratic remainder there. -/
theorem crosscap_residual_bound {r : E → ℝ} {D : E → E →L[ℝ] ℝ} {ε : ℝ} (hε : 0 ≤ ε)
    (z : E) (hr : ∀ u ∈ closedBall 0 ‖z‖, HasFDerivAt r (D u) u)
    (hD : ∀ u ∈ closedBall 0 ‖z‖, ‖D u‖ ≤ ε * ‖u‖) :
    |r z - r 0| ≤ ε * ‖z‖ ^ 2 := by
  have hb (u : E) (hu : u ∈ closedBall 0 ‖z‖) : ‖D u‖ ≤ ε * ‖z‖ :=
    (hD u hu).trans (mul_le_mul_of_nonneg_left (by simpa [mem_closedBall] using hu) hε)
  have h := (convex_closedBall (0 : E) ‖z‖).norm_image_sub_le_of_norm_hasFDerivWithin_le
    (fun u hu => (hr u hu).hasFDerivWithinAt) hb (mem_closedBall_self (norm_nonneg z))
    (show z ∈ closedBall 0 ‖z‖ by simp [mem_closedBall])
  simpa [Real.norm_eq_abs, pow_two, mul_assoc] using h

/-- Taylor estimate at a local minimum using symmetry of the second derivative. -/
theorem crosscap_half_hessian_remainder {f : E → ℝ} {D : E → E →L[ℝ] ℝ}
    {H : E →L[ℝ] E →L[ℝ] ℝ} (hmin : IsLocalMin f 0)
    (hf : ∀ᶠ u in 𝓝 0, HasFDerivAt f (D u) u) (hH : HasFDerivAt D H 0)
    {ε : ℝ} (hε : 0 < ε) :
    ∀ᶠ z in 𝓝 0, |f z - f 0 - H z z / 2| ≤ ε * ‖z‖ ^ 2 := by
  have hsym : H.flip = H := by
    ext v w
    exact second_derivative_symmetric_of_eventually_of_real hf hH w v
  have h0 := hmin.hasFDerivAt_eq_zero hf.self_of_nhds
  have hb : ∀ᶠ u in 𝓝 0, ‖D u - H u‖ ≤ ε * ‖u‖ := by
    simpa only [h0, sub_zero] using hH.isLittleO.def hε
  obtain ⟨ρ, hρ, hball⟩ := Metric.mem_nhds_iff.mp (hf.and hb)
  filter_upwards [Metric.ball_mem_nhds (0 : E) hρ] with z hz
  have hsub : closedBall (0 : E) ‖z‖ ⊆ ball 0 ρ :=
    closedBall_subset_ball (by simpa [mem_ball] using hz)
  have hr (u : E) (hu : u ∈ closedBall 0 ‖z‖) :
      HasFDerivAt (fun v => f v - H v v / 2) (D u - H u) u := by
    apply (hball (hsub hu)).1.fun_sub
    have h := ((H.hasFDerivAt (x := u)).clm_apply (hasFDerivAt_id u)).const_smul ((2 : ℝ)⁻¹)
    simpa [hsym, smul_eq_mul, div_eq_inv_mul, ← two_smul ℝ, inv_smul_smul₀] using! h
  have h := crosscap_residual_bound hε.le z hr (fun u hu => (hball (hsub hu)).2)
  simpa [sub_right_comm (f z) (f 0)] using h

/-- The local minimum forces a nonnegative Hessian in each direction. -/
theorem crosscap_hessian_nonneg {f : E → ℝ} {D : E → E →L[ℝ] ℝ}
    {H : E →L[ℝ] E →L[ℝ] ℝ} (hmin : IsLocalMin f 0)
    (hf : ∀ᶠ u in 𝓝 0, HasFDerivAt f (D u) u) (hH : HasFDerivAt D H 0)
    (v : E) : 0 ≤ H v v := by
  have hid : Tendsto (fun t : ℝ => t) (𝓝[>] 0) (𝓝 0) :=
    tendsto_nhdsWithin_of_tendsto_nhds tendsto_id
  have hlim : Tendsto (fun ε : ℝ => -(ε * ‖v‖ ^ 2)) (𝓝[>] 0) (𝓝 0) := by
    simpa using (hid.mul_const (‖v‖ ^ 2)).neg
  suffices h : 0 ≤ H v v / 2 by linarith
  apply le_of_tendsto hlim
  filter_upwards [self_mem_nhdsWithin] with ε hε
  have ht : Tendsto (fun t : ℝ => t • v) (𝓝[>] 0) (𝓝 0) := by
    simpa using hid.smul_const v
  have hm : ∀ᶠ z in 𝓝 0, f 0 ≤ f z := hmin
  obtain ⟨t, ht0, htv, hrem⟩ := (eventually_mem_nhdsWithin.and (ht.eventually
    (hm.and (crosscap_half_hessian_remainder hmin hf hH hε)))).exists
  have htpos : 0 < t := ht0
  have he := (abs_le.mp hrem).2
  simp only [map_smul, smul_apply, smul_eq_mul, norm_smul,
    Real.norm_eq_abs, abs_of_pos htpos] at he
  apply (mul_le_mul_iff_right₀ (sq_pos_of_pos htpos)).mp
  linarith only [he, htv]

/-- The product norm on ℝ × ℝ is the max norm, so its square costs at most R². -/
theorem crosscap_prod_norm_sq_le (z : ℝ × ℝ) : ‖z‖ ^ 2 ≤ z.1 ^ 2 + z.2 ^ 2 := by
  rw [Prod.norm_def, Real.norm_eq_abs, Real.norm_eq_abs]
  rcases le_total |z.1| |z.2| with h | h
  · rw [max_eq_right h, sq_abs]
    exact le_add_of_nonneg_left (sq_nonneg _)
  · rw [max_eq_left h, sq_abs]
    exact le_add_of_nonneg_right (sq_nonneg _)

/-- A nonsingular Hessian at a zero minimum gives a uniform lower bound
on the punctured neighborhood in the original coordinates. -/
theorem crosscap_hessian_eventually_lower {δ : ℝ × ℝ → ℝ}
    {D : ℝ × ℝ → (ℝ × ℝ) →L[ℝ] ℝ} {H : (ℝ × ℝ) →L[ℝ] (ℝ × ℝ) →L[ℝ] ℝ}
    (h0 : δ 0 = 0) (hmin : IsLocalMin δ 0)
    (hf : ∀ᶠ u in 𝓝 0, HasFDerivAt δ (D u) u) (hH : HasFDerivAt D H 0)
    (hq : ∀ x y, H (x, y) (x, y) = a * x ^ 2 + 2 * b * x * y + c * y ^ 2)
    (hne : a * c - b ^ 2 ≠ 0) :
    ∀ᶠ z in 𝓝[≠] (0 : ℝ × ℝ), 0 < (a * c - b ^ 2) / (4 * (a + c)) ∧
      (a * c - b ^ 2) / (4 * (a + c)) ≤ δ z / (z.1 ^ 2 + z.2 ^ 2) := by
  obtain ⟨hdet, ht⟩ := crosscap_hessian_det_trace_pos (a := a) (b := b) (c := c)
    (fun x y => (hq x y) ▸ crosscap_hessian_nonneg hmin hf hH (x, y)) hne
  have hε := div_pos hdet (mul_pos (by norm_num : (0 : ℝ) < 4) ht)
  have hr := crosscap_half_hessian_remainder hmin hf hH hε
  filter_upwards [hr.filter_mono nhdsWithin_le_nhds, self_mem_nhdsWithin] with z hz hn
  have hs := crosscap_prod_norm_sq_le z
  refine ⟨hε, crosscap_taylor_lower ht ((sq_pos_of_pos (norm_pos_iff.mpr hn)).trans_le hs) ?_⟩
  rw [← hq z.1 z.2]
  simpa only [h0, sub_zero] using hz.trans (mul_le_mul_of_nonneg_left hs hε.le)

end Bicomplex
