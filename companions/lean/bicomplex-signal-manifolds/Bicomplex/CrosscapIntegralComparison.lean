import Bicomplex.CrosscapMetricBridge
import Bicomplex.CrosscapNormalizedTrace

/-!
# Restricted integral comparison for cross-cap densities

Use s = x² + y² and R = √s to normalize a covector (p,q) as (p,q/R).
This R differs from the cutoff radius `crosscapRadius`. The standard
reference density is the one already used by `crosscapPullbackEnergy`.

For the geometric context see Hasegawa et al., arXiv:1409.0281,
Definition 2.5 and Proposition 2.7. We assume bounds on scalar coefficients
on the punctured set. No chart construction is required for the comparison.
-/

namespace Bicomplex

noncomputable section
open MeasureTheory
open scoped ENNReal

/-- A finite nonnegative factor can be pulled out of the lower integral
without assuming measurability of either function. -/
theorem crosscap_setLIntegral_le_mul {α : Type*} [MeasurableSpace α] [Zero α]
    {μ : Measure α} {U : Set α} (hU : MeasurableSet U) (h0 : μ {0} = 0)
    {f g : α → ℝ} {K : ℝ} (hK : 0 ≤ K)
    (h : ∀ z ∈ U, z ≠ 0 → f z ≤ K * g z) :
    (∫⁻ z in U, ENNReal.ofReal (f z) ∂μ) ≤
      ENNReal.ofReal K * ∫⁻ z in U, ENNReal.ofReal (g z) ∂μ := by
  have hn : ∀ᵐ z ∂μ, z ≠ 0 := by
    rw [ae_iff]
    simp only [not_not]
    exact h0
  rw [← lintegral_const_mul' _ _ ENNReal.ofReal_ne_top]
  apply setLIntegral_mono_ae' hU
  filter_upwards [hn] with z hz
  intro hu
  rw [← ENNReal.ofReal_mul hK]
  exact ENNReal.ofReal_le_ofReal (h z hu hz)

/-- Scalar adjugate expression in the original coordinates. -/
def crosscapChartEnergy (E F G p q : ℝ) : ℝ :=
  (G * p ^ 2 - 2 * F * p * q + E * q ^ 2) / Real.sqrt (E * G - F ^ 2)

/-- Undo normalization of both the coefficients and the covector. -/
theorem crosscap_scaled_density_bounds {E F G s d T : ℝ} (hs : 0 < s) (he : 0 < E)
    (hd : 0 < d) (hdet : d ≤ (E * G - F ^ 2) / s) (ht : E + G / s ≤ T) (p q : ℝ) :
    let R := Real.sqrt s
    let w := (p ^ 2 + (q / R) ^ 2) * R
    (Real.sqrt d / T * w ≤ crosscapChartEnergy E F G p q ∧
      crosscapChartEnergy E F G p q ≤ T / Real.sqrt d * w) ∧
    (Real.sqrt d * R ≤ Real.sqrt (E * G - F ^ 2) ∧
      Real.sqrt (E * G - F ^ 2) ≤ T / 2 * R) := by
  have hR := Real.sqrt_pos.mpr hs
  have hD : E * (G / s) - (F / Real.sqrt s) ^ 2 = (E * G - F ^ 2) / s := by
    rw [div_pow, Real.sq_sqrt hs.le, ← mul_div_assoc, ← sub_div]
  have h := crosscap_normalized_density_bounds he hd (hdet.trans_eq hD.symm) ht hR.le
    p (q / Real.sqrt s)
  have hN : G / s * p ^ 2 - 2 * (F / Real.sqrt s) * p * (q / Real.sqrt s) +
      E * (q / Real.sqrt s) ^ 2 = (G * p ^ 2 - 2 * F * p * q + E * q ^ 2) / s := by
    field_simp
    rw [Real.sq_sqrt hs.le]
    ring
  have heq (x y : ℝ) : x / s / (y / Real.sqrt s) * Real.sqrt s = x / y := by
    rw [div_div_div_comm, show s / Real.sqrt s = Real.sqrt s from
      (div_eq_iff hR.ne').mpr (Real.mul_self_sqrt hs.le).symm, div_mul_cancel₀ _ hR.ne']
  dsimp only at h ⊢
  rw [hD, Real.sqrt_div' _ hs.le, hN, heq, div_mul_cancel₀ _ hR.ne'] at h
  simpa only [crosscapChartEnergy, mul_assoc] using h

/-- On the unit disk the normalized standard trace is at most six and the normalized
determinant is at least one. The resulting bounds use the actual metric density. -/
theorem crosscap_standard_density_lower (z : ℝ × ℝ) (hz : z ≠ 0)
    (hunit : z.1 ^ 2 + z.2 ^ 2 ≤ 1) (p q : ℝ) :
    let R := Real.sqrt (z.1 ^ 2 + z.2 ^ 2)
    (p ^ 2 + (q / R) ^ 2) * R ≤ 6 * crosscapMetricDensity z p q ∧
      R ≤ crosscapAreaDensity z := by
  let s := z.1 ^ 2 + z.2 ^ 2
  let E := 1 + z.2 ^ 2
  let F := z.1 * z.2
  let G := z.1 ^ 2 + 4 * z.2 ^ 2
  have hs : 0 < s := (sq_pos_of_pos (norm_pos_iff.mpr hz)).trans_le (crosscap_prod_norm_sq_le z)
  have hD : E * G - F ^ 2 = crosscapDet z := by unfold E F G crosscapDet; ring
  have hd : 1 ≤ (E * G - F ^ 2) / s := by
    rw [hD, le_div_iff₀ hs]
    unfold s crosscapDet
    linarith only [sq_nonneg z.2, sq_nonneg (z.2 ^ 2)]
  have ht : E + G / s ≤ 6 := by
    have hG : G / s ≤ 4 := by
      rw [div_le_iff₀ hs]
      unfold G s
      linarith only [sq_nonneg z.1]
    unfold E
    linarith only [hG, hunit, sq_nonneg z.1]
  have hQ : crosscapChartEnergy E F G p q = crosscapMetricDensity z p q := by
    rw [crosscap_metric_density z p q hz, crosscapChartEnergy, hD]
    have hN : G * p ^ 2 - 2 * F * p * q + E * q ^ 2 = crosscapEnergy z.1 z.2 q (-p) := by
      unfold G F E crosscapEnergy
      ring
    rw [hN]
    change _ = _ / crosscapDet z * Real.sqrt (crosscapDet z)
    have hpos := crosscap_det_pos z hz
    have hr := Real.sqrt_pos.mpr hpos
    field_simp
    rw [Real.sq_sqrt hpos.le]
  have h := crosscap_scaled_density_bounds hs (by unfold E; positivity) zero_lt_one hd ht p q
  dsimp only at h ⊢
  rw [Real.sqrt_one, hD, hQ, one_mul] at h
  refine ⟨?_, h.2.1⟩
  linarith only [h.1.1]

/-- Uniform comparison on the same measurable patch for every test function.
The bounds concern scalar densities with the coordinate derivatives supplied
by `fderiv`. No regularity of the test function is needed for this inequality. -/
theorem crosscap_chart_integral_comparison {μ : Measure (ℝ × ℝ)} {U : Set (ℝ × ℝ)}
    (hU : MeasurableSet U) (h0 : μ {0} = 0) {E F G : ℝ × ℝ → ℝ} {d T : ℝ}
    (hd : 0 < d) (hT : 0 < T)
    (h : ∀ z ∈ U, z ≠ 0 →
      let s := z.1 ^ 2 + z.2 ^ 2
      s ≤ 1 ∧ 0 < E z ∧ d ≤ E z * (G z / s) - (F z / Real.sqrt s) ^ 2 ∧ E z + G z / s ≤ T)
    (f : ℝ × ℝ → ℝ) :
    (∫⁻ z in U, ENNReal.ofReal (crosscapChartEnergy (E z) (F z) (G z)
      (fderiv ℝ f z (1, 0)) (fderiv ℝ f z (0, 1))) ∂μ) ≤
        ENNReal.ofReal (6 * T / Real.sqrt d) *
          ∫⁻ z in U, ENNReal.ofReal (crosscapPullbackEnergy f z) ∂μ ∧
    (∫⁻ z in U, ENNReal.ofReal (f z ^ 2 * Real.sqrt (E z * G z - F z ^ 2)) ∂μ) ≤
        ENNReal.ofReal (T / 2) *
          ∫⁻ z in U, ENNReal.ofReal (f z ^ 2 * crosscapAreaDensity z) ∂μ := by
  have hp (z : ℝ × ℝ) (hu : z ∈ U) (hz : z ≠ 0) (p q : ℝ) :
      crosscapChartEnergy (E z) (F z) (G z) p q ≤
        6 * T / Real.sqrt d * crosscapMetricDensity z p q ∧
      Real.sqrt (E z * G z - F z ^ 2) ≤ T / 2 * crosscapAreaDensity z := by
    obtain ⟨hunit, he, hdet, ht⟩ := h z hu hz
    have hs := (sq_pos_of_pos (norm_pos_iff.mpr hz)).trans_le (crosscap_prod_norm_sq_le z)
    rw [div_pow, Real.sq_sqrt hs.le, ← mul_div_assoc, ← sub_div] at hdet
    have harr := crosscap_scaled_density_bounds hs he hd hdet ht p q
    have hstd := crosscap_standard_density_lower z hz hunit p q
    refine ⟨harr.1.2.trans ?_, harr.2.2.trans (mul_le_mul_of_nonneg_left hstd.2 (by positivity))⟩
    exact (mul_le_mul_of_nonneg_left hstd.1 (show 0 ≤ T / Real.sqrt d by positivity)).trans_eq
      (by ring)
  constructor
  · apply crosscap_setLIntegral_le_mul hU h0 (by positivity)
    exact fun z hu hz => (hp z hu hz (fderiv ℝ f z (1, 0)) (fderiv ℝ f z (0, 1))).1
  · apply crosscap_setLIntegral_le_mul hU h0 (by positivity)
    intro z hu hz
    rw [mul_left_comm (T / 2)]
    exact mul_le_mul_of_nonneg_left (hp z hu hz 0 0).2 (sq_nonneg _)

end
end Bicomplex
