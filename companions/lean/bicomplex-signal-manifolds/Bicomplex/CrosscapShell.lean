import Bicomplex.Realization
import Bicomplex.CapacityModel

namespace Bicomplex
noncomputable section
open MeasureTheory Real

def crosscapRadialEnergy (f : ℝ → ℝ) (p : ℝ × ℝ) : ℝ :=
  (deriv f (crosscapRadius p))^2 *
    (crosscapEnergy p.1 p.2 (2*p.2^3) (-p.1) /
      ((p.1^2+p.2^4)*(p.1^2+4*p.2^2+4*p.2^4))) * crosscapAreaDensity p

theorem crosscap_smooth_shell_energy_bound :
    ∃ M : ℝ, ∀ ε δ r : ℝ, 0 < ε → ε < 1 → ε^2 ≤ δ → δ ≤ r → r ≤ ε →
      (∫⁻ p in {p | crosscapRadius p ∈ Set.Icc δ r},
        ENNReal.ofReal (crosscapRadialEnergy (smoothLogCutoff ε) p)) ≤
          ENNReal.ofReal ((M / (δ * log (1/ε)))^2 * (12*r^2)) := by
  have hs : ContDiff ℝ 1 smoothTransition := smoothTransition.contDiff
  obtain ⟨M, hM⟩ := (isCompact_Icc (a := (0 : ℝ)) (b := 1)).exists_bound_of_continuousOn
    (hs.continuous_deriv le_rfl).continuousOn
  refine ⟨M, fun ε δ r he he1 hi hdr ho => ?_⟩
  have hδ := (sq_pos_of_pos he).trans_le hi
  have hl := log_pos ((one_lt_div he).mpr he1)
  let K := (M / (δ * log (1/ε)))^2
  have hK : 0 ≤ K := sq_nonneg _
  have hd : ∀ x ∈ Set.Icc δ r, (deriv (smoothLogCutoff ε) x)^2 ≤ K := by
    intro x hx
    have hx0 := hδ.trans_le hx.1
    have hm : logarithmicCutoff ε x ∈ Set.Icc (0:ℝ) 1 := by
      refine ⟨div_nonneg (log_nonneg ((one_le_div hx0).mpr (hx.2.trans ho))) hl.le, ?_⟩
      apply (div_le_one hl).mpr
      apply log_le_log (div_pos he hx0)
      rw [div_le_div_iff₀ hx0 he, one_mul, ← sq]
      exact hi.trans hx.1
    have hb := hM _ hm
    rw [Real.norm_eq_abs] at hb
    have hc := ((hs.differentiable one_ne_zero _).hasDerivAt.comp x
      (logarithmic_cutoff_derivative he hx0)).congr_of_eventuallyEq
        (smooth_log_cutoff_agrees hx0)
    rw [hc.deriv, ← sq_abs]
    apply pow_le_pow_left₀ (abs_nonneg _)
    rw [abs_mul, abs_div, abs_neg, abs_one, abs_of_pos (mul_pos hx0 hl), ← mul_div_assoc, mul_one]
    exact div_le_div₀ ((abs_nonneg _).trans hb) hb (mul_pos hδ hl)
      (mul_le_mul_of_nonneg_right hx.1 hl.le)
  have hm : Measurable (fun p => ENNReal.ofReal (crosscapAreaDensity p)) := by
    unfold crosscapAreaDensity
    fun_prop
  calc
    _ ≤ ∫⁻ p in {p | crosscapRadius p ∈ Set.Icc δ r},
        ENNReal.ofReal K * ENNReal.ofReal (crosscapAreaDensity p) := by
      apply setLIntegral_mono (measurable_const.mul hm)
      intro p hp
      simp only [Pi.mul_apply]
      rw [← ENNReal.ofReal_mul hK]
      apply ENNReal.ofReal_le_ofReal
      exact mul_le_mul_of_nonneg_right
        ((mul_le_of_le_one_right (sq_nonneg _) (crosscap_radial_bound p.1 p.2)).trans
          (hd _ hp)) (Real.sqrt_nonneg _)
    _ ≤ ∫⁻ p in {p | crosscapRadius p ≤ r},
        ENNReal.ofReal K * ENNReal.ofReal (crosscapAreaDensity p) :=
      lintegral_mono_set fun p hp => hp.2
    _ ≤ _ := by
      rw [lintegral_const_mul _ hm, ENNReal.ofReal_mul hK]
      exact mul_le_mul_right (crosscap_sublevel_area_bound (hδ.le.trans hdr) (ho.trans he1.le)) _
end
end Bicomplex
