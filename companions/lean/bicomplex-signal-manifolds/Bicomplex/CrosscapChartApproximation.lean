import Bicomplex.CrosscapLocalVanishing
import Bicomplex.CrosscapNeighborhood
import Mathlib.MeasureTheory.Integral.Lebesgue.DominatedConvergence

namespace Bicomplex

open Filter MeasureTheory Metric
open scoped ENNReal Topology ContDiff

noncomputable section

/-- The nonnegative chart energy density with the same totalized quotient
and Fréchet derivative as in the local dyadic comparison. -/
def crosscapChartEnergyDensity (E F G u : ℝ × ℝ → ℝ) (z : ℝ × ℝ) : ℝ≥0∞ :=
  ENNReal.ofReal (crosscapChartEnergy (E z) (F z) (G z)
    (fderiv ℝ u z (1, 0)) (fderiv ℝ u z (0, 1)))

private theorem chart_energy_sum (E F G p q r s a b : ℝ) :
    ENNReal.ofReal (crosscapChartEnergy E F G (a * p + b * r) (a * q + b * s)) ≤
      ENNReal.ofReal (2 * a ^ 2) * ENNReal.ofReal (crosscapChartEnergy E F G p q) +
      ENNReal.ofReal (2 * b ^ 2) * ENNReal.ofReal (crosscapChartEnergy E F G r s) := by
  by_cases hd : 0 < E * G - F ^ 2
  · let Q := crosscapChartEnergy E F G
    have h (x y : ℝ) : 0 ≤ E * Q x y := by
      unfold Q crosscapChartEnergy
      rw [← mul_div_assoc, show E * (G * x ^ 2 - 2 * F * x * y + E * y ^ 2) =
        (F * x - E * y) ^ 2 + (E * G - F ^ 2) * x ^ 2 by ring]
      positivity
    by_cases hp : 0 < Q (a * p + b * r) (a * q + b * s)
    · have he : 0 < E := by
        have he' := nonneg_of_mul_nonneg_left (h _ _) hp
        exact lt_of_le_of_ne he' (by intro e; rw [← e, zero_mul] at hd; nlinarith [sq_nonneg F])
      have hdiff := nonneg_of_mul_nonneg_right (h (a * p - b * r) (a * q - b * s)) he
      rw [← ENNReal.ofReal_mul (by positivity : (0 : ℝ) ≤ 2 * a ^ 2),
        ← ENNReal.ofReal_mul (by positivity : (0 : ℝ) ≤ 2 * b ^ 2)]
      refine le_trans (ENNReal.ofReal_le_ofReal ?_) ENNReal.ofReal_add_le
      apply le_of_sub_nonneg
      convert! hdiff using 1
      unfold Q crosscapChartEnergy
      ring
    · rw [ENNReal.ofReal_of_nonpos (not_lt.mp hp)]
      exact bot_le
  · simp [crosscapChartEnergy, Real.sqrt_eq_zero_of_nonpos (not_lt.mp hd)]

/-- Product estimate for the clipped chart density. At nonpositive determinant
the totalized quotient is zero. No inverse metric is asserted there. -/
theorem crosscap_chart_energy_mul_le (E F G : ℝ × ℝ → ℝ)
    {f u : ℝ × ℝ → ℝ} {z : ℝ × ℝ} (hf : DifferentiableAt ℝ f z)
    (hu : DifferentiableAt ℝ u z) :
    crosscapChartEnergyDensity E F G (f * u) z ≤
      ENNReal.ofReal (2 * f z ^ 2) * crosscapChartEnergyDensity E F G u z +
      ENNReal.ofReal (2 * u z ^ 2) * crosscapChartEnergyDensity E F G f z := by
  unfold crosscapChartEnergyDensity
  rw [fderiv_mul hf hu]
  exact chart_energy_sum (E z) (F z) (G z) (fderiv ℝ u z (1, 0)) (fderiv ℝ u z (0, 1))
    (fderiv ℝ f z (1, 0)) (fderiv ℝ f z (0, 1)) (f z) (u z)

private theorem dyadic_weight_tendsto_zero {B : Set (ℝ × ℝ)} {w : ℝ × ℝ → ℝ≥0∞}
    (hm : AEMeasurable w (volume.restrict B)) (hi : (∫⁻ z in B, w z ∂volume) ≠ ⊤) :
    let χ := fun N : ℕ => smoothLogCutoff (((1 : ℝ) / 2) ^ N) ∘ crosscapRadius
    Tendsto (fun N => ∫⁻ z in B, ENNReal.ofReal (2 * χ N z ^ 2) * w z ∂volume)
      atTop (𝓝 0) := by
  intro χ
  have hz : ∀ᵐ z : ℝ × ℝ ∂volume, z ≠ 0 := by
    rw [ae_iff]
    simp only [not_not]
    exact measure_singleton _
  rw [← lintegral_zero (μ := volume.restrict B)]
  refine tendsto_lintegral_filter_of_dominated_convergence'
    (fun z => ENNReal.ofReal 2 * w z) ?_ ?_ ?_ ?_
  · filter_upwards [eventually_gt_atTop (0 : ℕ)] with N hN
    have hc : Continuous (χ N) := (crosscap_cutoff_contDiff (ε := ((1 : ℝ) / 2) ^ N) (by positivity)
      (pow_lt_one₀ (by norm_num) (by norm_num) hN.ne') 0).continuous
    exact (show Continuous (fun z => 2 * χ N z ^ 2) by
      fun_prop).measurable.ennreal_ofReal.aemeasurable.mul hm
  · refine Eventually.of_forall fun N => Eventually.of_forall fun z => ?_
    apply mul_le_mul_left
    apply ENNReal.ofReal_le_ofReal
    have hs : χ N z ^ 2 ≤ 1 := by
      simp only [χ, Function.comp_apply, smoothLogCutoff]
      split
      · exact pow_le_one₀ (Real.smoothTransition.nonneg _) (Real.smoothTransition.le_one _)
      · simp
    linarith
  · rw [lintegral_const_mul' _ _ ENNReal.ofReal_ne_top]
    exact ENNReal.mul_ne_top ENNReal.ofReal_ne_top hi
  · filter_upwards [ae_restrict_of_ae hz] with z hne
    refine (tendsto_const_nhds (x := (0 : ℝ≥0∞))).congr' ?_
    have hsub := crosscap_dyadic_tsupport_subset (isOpen_compl_singleton.mem_nhds
      (show (0 : ℝ × ℝ) ∈ ({z} : Set (ℝ × ℝ))ᶜ from Ne.symm hne))
    filter_upwards [hsub] with N hN
    have he : χ N z = 0 := by
      by_contra hn
      exact hN (subset_closure (show z ∈ Function.support (χ N) from hn)) rfl
    simp [he]

/-- A single comparison ball works for every smooth bounded test function
whose chart energy density is a.e. measurable and has finite integral there.
The approximants vanish near zero and the error is measured on this ball. -/
theorem crosscap_chart_punctured_approximation
    {E F G : ℝ × ℝ → ℝ} {D Dδ : ℝ × ℝ → (ℝ × ℝ) →L[ℝ] ℝ}
    {H Hδ : (ℝ × ℝ) →L[ℝ] (ℝ × ℝ) →L[ℝ] ℝ}
    {a b c : ℝ} (hE : ContinuousAt E 0) (hF : F 0 = 0)
    (h0 : G 0 = 0) (hmin : IsLocalMin G 0)
    (hG : ∀ᶠ u in 𝓝 0, HasFDerivAt G (D u) u) (hH : HasFDerivAt D H 0)
    (hδmin : IsLocalMin (fun z => E z * G z - F z ^ 2) 0)
    (hδ : ∀ᶠ u in 𝓝 0, HasFDerivAt (fun z => E z * G z - F z ^ 2) (Dδ u) u)
    (hHδ : HasFDerivAt Dδ Hδ 0)
    (hq : ∀ x y, Hδ (x, y) (x, y) = a * x ^ 2 + 2 * b * x * y + c * y ^ 2)
    (hne : a * c - b ^ 2 ≠ 0) :
    let χ := fun N : ℕ => smoothLogCutoff (((1 : ℝ) / 2) ^ N) ∘ crosscapRadius
    let Q := crosscapChartEnergyDensity E F G
    let mass := fun (u : ℝ × ℝ → ℝ) (z : ℝ × ℝ) =>
      ENNReal.ofReal (u z ^ 2 * Real.sqrt (E z * G z - F z ^ 2))
    ∃ r : ℝ, 0 < r ∧
      let B := ball (0 : ℝ × ℝ) r
      MeasurableSet B ∧ 0 ∈ B ∧ (∀ z ∈ B, z.1 ^ 2 + z.2 ^ 2 < 1) ∧
      ∀ (u : ℝ × ℝ → ℝ) (M : ℝ), ContDiff ℝ ∞ u → (∀ z ∈ B, |u z| ≤ M) →
        AEMeasurable (Q u) (volume.restrict B) → (∫⁻ z in B, Q u z ∂volume) ≠ ⊤ →
        let v := fun N => (1 - χ N) * u
        (∀ᶠ N in atTop, ContDiff ℝ ∞ (v N) ∧ ∀ᶠ z in 𝓝 0, v N z = 0) ∧
        Tendsto (fun N => (∫⁻ z in B, Q (u - v N) z ∂volume) +
          ∫⁻ z in B, mass (u - v N) z ∂volume) atTop (𝓝 0) := by
  intro χ Q mass
  obtain ⟨r, hr, hB, hzero, hdisk, he, hm⟩ :=
    crosscap_local_dyadic_vanishing hE hF h0 hmin hG hH hδmin hδ hHδ hq hne
  let B := ball (0 : ℝ × ℝ) r
  refine ⟨r, hr, hB, hzero, hdisk, ?_⟩
  intro u M hu hM hmeas hfin v
  have hc : ∀ᶠ N in atTop, ContDiff ℝ ∞ (χ N) ∧ ∀ᶠ z in 𝓝 0, χ N z = 1 := by
    filter_upwards [eventually_gt_atTop (0 : ℕ)] with N hN
    have hp : 0 < ((1 : ℝ) / 2) ^ N := by positivity
    have hl : ((1 : ℝ) / 2) ^ N < 1 := pow_lt_one₀ (by norm_num) (by norm_num) hN.ne'
    exact ⟨contDiff_infty.mpr (crosscap_cutoff_contDiff hp hl), crosscap_cutoff_near_origin hp hl⟩
  constructor
  · filter_upwards [hc] with N hN
    refine ⟨((contDiff_const (c := (1 : ℝ))).sub hN.1).mul hu, ?_⟩
    filter_upwards [hN.2] with z hz
    simp [v, hz]
  have limE := ENNReal.Tendsto.const_mul (a := ENNReal.ofReal (2 * M ^ 2)) he
    (Or.inr ENNReal.ofReal_ne_top)
  have limM := ENNReal.Tendsto.const_mul (a := ENNReal.ofReal (M ^ 2)) hm
    (Or.inr ENNReal.ofReal_ne_top)
  have lim := ((dyadic_weight_tendsto_zero hmeas hfin).add limE).add limM
  simp only [mul_zero, add_zero] at lim
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds lim
    (Eventually.of_forall fun _ => bot_le) ?_
  filter_upwards [hc] with N hN
  have herr : u - v N = χ N * u := by simp [v, sub_mul]
  have hsq (z) (hz : z ∈ B) : u z ^ 2 ≤ M ^ 2 := sq_le_sq.mpr ((hM z hz).trans (le_abs_self M))
  rw [herr]
  apply add_le_add
  · have hw : AEMeasurable (fun z => ENNReal.ofReal (2 * χ N z ^ 2) * Q u z)
        (volume.restrict B) :=
      ((continuous_const (y := (2 : ℝ))).mul
        (hN.1.continuous.pow 2)).measurable.ennreal_ofReal.aemeasurable.mul hmeas
    rw [← lintegral_const_mul' _ _ ENNReal.ofReal_ne_top, ← lintegral_add_left' hw]
    apply lintegral_mono_ae
    filter_upwards [ae_restrict_mem hB] with z hz
    refine (crosscap_chart_energy_mul_le E F G
      (hN.1.differentiable (by simp) z) (hu.differentiable (by simp) z)).trans ?_
    exact add_le_add le_rfl (mul_le_mul_left (ENNReal.ofReal_le_ofReal
      (mul_le_mul_of_nonneg_left (hsq z hz) (by norm_num))) _)
  · rw [← lintegral_const_mul' _ _ ENNReal.ofReal_ne_top]
    apply lintegral_mono_ae
    filter_upwards [ae_restrict_mem hB] with z hz
    dsimp only [mass]
    rw [← ENNReal.ofReal_mul (sq_nonneg M)]
    apply ENNReal.ofReal_le_ofReal
    simp only [Pi.mul_apply, mul_pow]
    rw [mul_comm (χ N z ^ 2), mul_assoc]
    exact mul_le_mul_of_nonneg_right (hsq z hz) (mul_nonneg (sq_nonneg _) (Real.sqrt_nonneg _))

end
end Bicomplex
