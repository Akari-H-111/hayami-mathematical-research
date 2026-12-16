import Bicomplex.CrosscapIntegralComparison
import Bicomplex.CrosscapCapacity

/-!
# Vanishing of local dyadic energy and mass

The scalar hypotheses follow the adjusted-coordinate setting of Hasegawa et al.,
arXiv:1409.0281, Definition 2.5 and Proposition 2.7. The comparison is on a
single ball for the product max norm inside the Euclidean unit disk. Both
lower integrals use Lebesgue volume, as does the standard reference cost.
-/

namespace Bicomplex

open Filter MeasureTheory Metric
open scoped ENNReal Topology

/-- On one fixed neighborhood the chart energy and mass of the standard
dyadic cutoffs both tend to zero. The scalar bounds are used only off zero. -/
theorem crosscap_local_dyadic_vanishing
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
    let f := fun N : ℕ => smoothLogCutoff (((1 : ℝ) / 2) ^ N) ∘ crosscapRadius
    ∃ r : ℝ, 0 < r ∧
      let U := ball (0 : ℝ × ℝ) r
      MeasurableSet U ∧ 0 ∈ U ∧ (∀ z ∈ U, z.1 ^ 2 + z.2 ^ 2 < 1) ∧
      Tendsto (fun N => ∫⁻ z in U, ENNReal.ofReal (crosscapChartEnergy (E z) (F z) (G z)
        (fderiv ℝ (f N) z (1, 0)) (fderiv ℝ (f N) z (0, 1))) ∂volume) atTop (𝓝 0) ∧
      Tendsto (fun N => ∫⁻ z in U, ENNReal.ofReal
        (f N z ^ 2 * Real.sqrt (E z * G z - F z ^ 2)) ∂volume) atTop (𝓝 0) := by
  intro f
  have hb := crosscap_eventually_normalized_density_bounds hE hF h0 hmin hG hH
    hδmin hδ hHδ hq hne
  let d := (a * c - b ^ 2) / (4 * (a + c))
  let T := |E 0| + 1 + (1 + ‖H‖ / 2)
  obtain ⟨_, hd, hT, _⟩ := hb.exists
  have hc : ContinuousAt (fun z : ℝ × ℝ => z.1 ^ 2 + z.2 ^ 2) 0 := by fun_prop
  have hu : ∀ᶠ z in 𝓝 (0 : ℝ × ℝ), z.1 ^ 2 + z.2 ^ 2 < 1 :=
    hc.tendsto.eventually_lt_const (by norm_num)
  obtain ⟨r, hr, hball⟩ := eventually_nhds_iff_ball.mp
    (hu.and (eventually_nhdsWithin_iff.mp hb))
  let U := ball (0 : ℝ × ℝ) r
  have hU : MeasurableSet U := measurableSet_ball
  have cmp := crosscap_chart_integral_comparison (μ := volume) (E := E) (F := F) (G := G)
    (d := d) (T := T) hU (measure_singleton _) hd hT (by
      intro z hz hn
      obtain ⟨_, _, he, hdet, ht, _⟩ := (hball z hz).2 hn
      exact ⟨(hball z hz).1.le, he, hdet, ht⟩)
  have squeeze {g : ℕ → ℝ≥0∞} (K : ℝ)
      (h : ∀ N, g N ≤ ENNReal.ofReal K * crosscapCost (f N)) :
      Tendsto g atTop (𝓝 0) := by
    have lim := ENNReal.Tendsto.const_mul (a := ENNReal.ofReal K)
      crosscap_dyadic_cost_tendsto_zero (Or.inr ENNReal.ofReal_ne_top)
    rw [mul_zero] at lim
    exact tendsto_of_tendsto_of_tendsto_of_le_of_le tendsto_const_nhds lim (fun _ => bot_le) h
  refine ⟨r, hr, hU, mem_ball_self hr, fun z hz => (hball z hz).1, ?_, ?_⟩
  · refine squeeze (6 * T / Real.sqrt d) fun N => (cmp (f N)).1.trans ?_
    apply mul_le_mul_right
    exact (setLIntegral_le_lintegral U _).trans (le_add_of_nonneg_right bot_le)
  · refine squeeze (T / 2) fun N => (cmp (f N)).2.trans ?_
    apply mul_le_mul_right
    exact (setLIntegral_le_lintegral U _).trans (le_add_of_nonneg_left bot_le)

end Bicomplex
