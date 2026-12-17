import Bicomplex.CrosscapChartApproximation
import Mathlib.Analysis.SpecialFunctions.Pow.Integral

namespace Bicomplex

open Filter MeasureTheory Metric
open scoped ENNReal Topology

/-- The normalized determinant and trace control every covector on the
punctured unit disk. The norm on the right is the product max norm. -/
theorem crosscap_chart_energy_norm_le_inv_norm {z : ℝ × ℝ} (hz : z ≠ 0)
    (hunit : z.1 ^ 2 + z.2 ^ 2 ≤ 1) {E F G d T : ℝ}
    (he : 0 < E) (hd : 0 < d) (hT : 0 < T)
    (hdet : d ≤ (E * G - F ^ 2) / (z.1 ^ 2 + z.2 ^ 2))
    (ht : E + G / (z.1 ^ 2 + z.2 ^ 2) ≤ T) (p q : ℝ) :
    ‖crosscapChartEnergy E F G p q‖ ≤ T / Real.sqrt d * (p ^ 2 + q ^ 2) * ‖z‖⁻¹ := by
  have hn := norm_pos_iff.mpr hz
  have hs := (sq_pos_of_pos hn).trans_le (crosscap_prod_norm_sq_le z)
  let R := Real.sqrt (z.1 ^ 2 + z.2 ^ 2)
  have hr : 0 < R := Real.sqrt_pos.mpr hs
  have hnr : ‖z‖ ≤ R := Real.le_sqrt_of_sq_le (crosscap_prod_norm_sq_le z)
  have hr2 : R ^ 2 ≤ 1 := (Real.sq_sqrt hs.le).trans_le hunit
  have hb := (crosscap_scaled_density_bounds hs he hd hdet ht p q).1
  have hq : 0 ≤ crosscapChartEnergy E F G p q := le_trans (by positivity) hb.1
  rw [Real.norm_eq_abs, abs_of_nonneg hq]
  refine hb.2.trans ?_
  rw [mul_assoc (T / Real.sqrt d), ← div_eq_mul_inv]
  apply mul_le_mul_of_nonneg_left _ (by positivity)
  refine le_trans ?_ (div_le_div_of_nonneg_left (by positivity) hn hnr)
  apply (le_div_iff₀ hr).mpr
  calc
    (p ^ 2 + (q / R) ^ 2) * R * R = p ^ 2 * R ^ 2 + q ^ 2 := by field_simp
    _ ≤ p ^ 2 + q ^ 2 := add_le_add (mul_le_of_le_one_right (sq_nonneg p) hr2) le_rfl

/-- A fixed ball only needs a.e. measurable coefficients and punctured
comparison bounds. The derivative bound may depend on the test function. -/
theorem crosscap_chart_energy_finite_on_ball {E F G : ℝ × ℝ → ℝ} {r d T : ℝ}
    (hd : 0 < d) (hT : 0 < T)
    (hE : AEMeasurable E (volume.restrict (ball 0 r)))
    (hF : AEMeasurable F (volume.restrict (ball 0 r)))
    (hG : AEMeasurable G (volume.restrict (ball 0 r)))
    (hb : ∀ z ∈ ball (0 : ℝ × ℝ) r, z ≠ 0 →
      let s := z.1 ^ 2 + z.2 ^ 2
      s ≤ 1 ∧ 0 < E z ∧ d ≤ (E z * G z - F z ^ 2) / s ∧ E z + G z / s ≤ T)
    {u : ℝ × ℝ → ℝ} (hu : ContDiff ℝ 1 u) :
    AEMeasurable (crosscapChartEnergyDensity E F G u) (volume.restrict (ball 0 r)) ∧
      (∫⁻ z in ball 0 r, crosscapChartEnergyDensity E F G u z ∂volume) ≠ ∞ := by
  let B := ball (0 : ℝ × ℝ) r
  let p := fun z => fderiv ℝ u z (1, 0)
  let q := fun z => fderiv ℝ u z (0, 1)
  let e := fun z => crosscapChartEnergy (E z) (F z) (G z) (p z) (q z)
  have hp : Continuous p := (hu.continuous_fderiv one_ne_zero).clm_apply continuous_const
  have hq : Continuous q := (hu.continuous_fderiv one_ne_zero).clm_apply continuous_const
  have hm : AEMeasurable e (volume.restrict B) := by
    unfold e crosscapChartEnergy
    fun_prop
  obtain ⟨M, hM⟩ := (isCompact_closedBall (0 : ℝ × ℝ) r).exists_bound_of_continuousOn
    ((hp.pow 2).add (hq.pow 2)).continuousOn
  have hr : IntegrableOn (fun z : ℝ × ℝ => ‖z‖⁻¹) B volume := by
    refine integrableOn_ball_of_norm_le_rpow (C := 1) (α := 1)
      (by norm_num [Module.finrank_prod]) (by norm_num [Module.finrank_prod]) ?_ ?_
    · exact Eventually.of_forall fun z => by simp [Real.rpow_neg_one]
    · fun_prop
  have hi : Integrable e (volume.restrict B) := by
    refine (hr.integrable.const_mul (T / Real.sqrt d * M)).mono' hm.aestronglyMeasurable ?_
    have hn : ∀ᵐ z : ℝ × ℝ ∂volume, z ≠ 0 := by
      rw [ae_iff]
      simp only [not_not]
      exact measure_singleton _
    filter_upwards [ae_restrict_mem (show MeasurableSet B from measurableSet_ball),
      ae_restrict_of_ae hn] with z hz hne
    obtain ⟨hs, he, hdet, ht⟩ := hb z hz hne
    refine (crosscap_chart_energy_norm_le_inv_norm hne hs he hd hT hdet ht (p z) (q z)).trans ?_
    have hbound : p z ^ 2 + q z ^ 2 ≤ M :=
      (le_abs_self _).trans (hM z (ball_subset_closedBall hz))
    exact mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left hbound (by positivity))
      (by positivity)
  exact ⟨hm.ennreal_ofReal, ((lintegral_ofReal_le_lintegral_enorm e).trans_lt
    (hasFiniteIntegral_iff_enorm.mp hi.hasFiniteIntegral)).ne⟩

/-- The scalar Hessian hypotheses and punctured continuity of E and F
give a single comparison ball for all C¹ functions. Continuity of G on
this patch follows from its assumed local Fréchet derivatives. -/
theorem crosscap_local_chart_energy_finite
    {E F G : ℝ × ℝ → ℝ} {D Dδ : ℝ × ℝ → (ℝ × ℝ) →L[ℝ] ℝ}
    {H Hδ : (ℝ × ℝ) →L[ℝ] (ℝ × ℝ) →L[ℝ] ℝ}
    {a b c : ℝ} (hE : ContinuousAt E 0) (hF : F 0 = 0)
    (h0 : G 0 = 0) (hmin : IsLocalMin G 0)
    (hG : ∀ᶠ u in 𝓝 0, HasFDerivAt G (D u) u) (hH : HasFDerivAt D H 0)
    (hδmin : IsLocalMin (fun z => E z * G z - F z ^ 2) 0)
    (hδ : ∀ᶠ u in 𝓝 0, HasFDerivAt (fun z => E z * G z - F z ^ 2) (Dδ u) u)
    (hHδ : HasFDerivAt Dδ Hδ 0)
    (hq : ∀ x y, Hδ (x, y) (x, y) = a * x ^ 2 + 2 * b * x * y + c * y ^ 2)
    (hne : a * c - b ^ 2 ≠ 0)
    (hEF : ∀ᶠ z in 𝓝[≠] (0 : ℝ × ℝ), ContinuousAt E z ∧ ContinuousAt F z) :
    ∃ r : ℝ, 0 < r ∧
      let B := ball (0 : ℝ × ℝ) r
      MeasurableSet B ∧ 0 ∈ B ∧ (∀ z ∈ B, z.1 ^ 2 + z.2 ^ 2 < 1) ∧
      ∀ u : ℝ × ℝ → ℝ, ContDiff ℝ 1 u →
        AEMeasurable (crosscapChartEnergyDensity E F G u) (volume.restrict B) ∧
        (∫⁻ z in B, crosscapChartEnergyDensity E F G u z ∂volume) ≠ ∞ := by
  have hb := crosscap_eventually_normalized_density_bounds hE hF h0 hmin hG hH
    hδmin hδ hHδ hq hne
  obtain ⟨_, hd, hT, _⟩ := hb.exists
  have hc : ContinuousAt (fun z : ℝ × ℝ => z.1 ^ 2 + z.2 ^ 2) 0 := by fun_prop
  have hu : ∀ᶠ z in 𝓝 (0 : ℝ × ℝ), z.1 ^ 2 + z.2 ^ 2 < 1 :=
    hc.tendsto.eventually_lt_const (by norm_num)
  obtain ⟨r, hr, hball⟩ := eventually_nhds_iff_ball.mp
    (hu.and (hG.and (eventually_nhdsWithin_iff.mp (hEF.and hb))))
  let B := ball (0 : ℝ × ℝ) r
  have hB : MeasurableSet B := measurableSet_ball
  have hm (f : ℝ × ℝ → ℝ) (hf : ∀ z ∈ B, z ≠ 0 → ContinuousAt f z) :
      AEMeasurable f (volume.restrict B) := by
    have hzero : ∀ᵐ z : ℝ × ℝ ∂volume, z ≠ 0 := by
      rw [ae_iff]
      simp only [not_not]
      exact measure_singleton _
    have hset : B =ᵐ[volume] (B \ {0} : Set (ℝ × ℝ)) := by
      filter_upwards [hzero] with z hz
      exact propext ⟨fun h => ⟨h, hz⟩, fun h => h.1⟩
    rw [Measure.restrict_congr_set hset]
    have hcont : ContinuousOn f (B \ {0}) :=
      fun z hz => (hf z hz.1 hz.2).continuousWithinAt
    exact hcont.aemeasurable (hB.diff (measurableSet_singleton _))
  refine ⟨r, hr, hB, mem_ball_self hr, fun z hz => (hball z hz).1, fun u hu' =>
    crosscap_chart_energy_finite_on_ball hd hT
      (hm E fun z hz hn => ((hball z hz).2.2 hn).1.1)
      (hm F fun z hz hn => ((hball z hz).2.2 hn).1.2)
      (hm G fun z hz _ => (hball z hz).2.1.continuousAt) ?_ hu'⟩
  intro z hz hn
  obtain ⟨_, _, he, hdet, ht, _⟩ := ((hball z hz).2.2 hn).2
  have hs := (sq_pos_of_pos (norm_pos_iff.mpr hn)).trans_le (crosscap_prod_norm_sq_le z)
  rw [div_pow, Real.sq_sqrt hs.le, ← mul_div_assoc, ← sub_div] at hdet
  exact ⟨(hball z hz).1.le, he, hdet, ht⟩

end Bicomplex
