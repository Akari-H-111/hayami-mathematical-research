import Bicomplex.CrosscapMetric
import Bicomplex.CrosscapDerivative
import Bicomplex.CrosscapDyadic

namespace Bicomplex
noncomputable section
open MeasureTheory Filter
open scoped Topology

def crosscapPullbackEnergy (u : ℝ × ℝ → ℝ) (p : ℝ × ℝ) : ℝ :=
  crosscapMetricDensity p (fderiv ℝ u p (1, 0)) (fderiv ℝ u p (0, 1))

theorem crosscap_differential_pairing (u : ℝ × ℝ → ℝ) (p : ℝ × ℝ) (s t : ℝ) (hp : p ≠ 0) :
    crosscapDot (crosscapGradient p (fderiv ℝ u p (1, 0)) (fderiv ℝ u p (0, 1)))
      (crosscapTangent p s t) = fderiv ℝ u p (s, t) := by
  rw [crosscap_gradient_pairing _ _ _ _ _ hp]
  have h : (s, t) = s • ((1, 0) : ℝ × ℝ) + t • ((0, 1) : ℝ × ℝ) := by ext <;> simp
  rw [h, map_add, map_smul, map_smul, smul_eq_mul, smul_eq_mul]

theorem crosscap_cutoff_pullback_density {ε : ℝ} (he : 0 < ε) (he1 : ε < 1) (p : ℝ × ℝ) :
    crosscapPullbackEnergy (smoothLogCutoff ε ∘ crosscapRadius) p =
      crosscapRadialEnergy (smoothLogCutoff ε) p := by
  by_cases hp : p = 0
  · simp [hp, crosscapPullbackEnergy, crosscapMetricDensity, crosscapRadialEnergy,
      crosscapAreaDensity]
  have hsq : crosscapRadius p ^ 2 = p.1^2 + p.2^4 := Real.sq_sqrt (by positivity)
  unfold crosscapPullbackEnergy
  rw [crosscap_metric_density _ _ _ hp, crosscap_cutoff_fderiv_apply he he1,
    crosscap_cutoff_fderiv_apply he he1]
  unfold crosscapRadialEnergy crosscapEnergy
  rw [← hsq]
  simp only [div_eq_mul_inv, mul_inv_rev]
  ring

theorem crosscap_cutoff_pullback_integral {ε : ℝ} (he : 0 < ε) (he1 : ε < 1) :
    (∫⁻ p, ENNReal.ofReal (crosscapPullbackEnergy (smoothLogCutoff ε ∘ crosscapRadius) p)) =
      ∫⁻ p, ENNReal.ofReal (crosscapRadialEnergy (smoothLogCutoff ε) p) := by
  simp only [crosscap_cutoff_pullback_density he he1]

theorem crosscap_dyadic_pullback_tendsto_zero :
    Tendsto (fun N : ℕ => ∫⁻ p, ENNReal.ofReal
      (crosscapPullbackEnergy (smoothLogCutoff (((1:ℝ)/2)^N) ∘ crosscapRadius) p))
      atTop (𝓝 0) := by
  apply crosscap_dyadic_energy_tendsto_zero.congr'
  filter_upwards [eventually_gt_atTop (0 : ℕ)] with N hN
  exact (crosscap_cutoff_pullback_integral (by positivity)
    (pow_lt_one₀ (by norm_num) (by norm_num) hN.ne')).symm

end
end Bicomplex
