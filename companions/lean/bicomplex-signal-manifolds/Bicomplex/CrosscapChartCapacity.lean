import Bicomplex.CrosscapLocalVanishing
import Bicomplex.CrosscapNeighborhood

namespace Bicomplex

open Filter MeasureTheory Metric
open scoped ENNReal Topology ContDiff

/-- The energy and mass are integrated over B. The neighborhood V further
restricts the support of the smooth compact cutoffs equal to one near zero. -/
noncomputable def crosscapChartCapacity (E F G : ℝ × ℝ → ℝ) (B V : Set (ℝ × ℝ)) : ℝ≥0∞ :=
  ⨅ u, ⨅ _ : crosscapTest (B ∩ V) u,
    (∫⁻ z in B, ENNReal.ofReal (crosscapChartEnergy (E z) (F z) (G z)
      (fderiv ℝ u z (1, 0)) (fderiv ℝ u z (0, 1))) ∂volume) +
    ∫⁻ z in B, ENNReal.ofReal (u z ^ 2 * Real.sqrt (E z * G z - F z ^ 2)) ∂volume

/-- Under the scalar hypotheses of `crosscap_local_dyadic_vanishing`, a single
comparison ball works for every open neighborhood of the origin. -/
theorem crosscap_chart_capacity_eq_zero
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
    ∃ r : ℝ, 0 < r ∧
      let B := ball (0 : ℝ × ℝ) r
      MeasurableSet B ∧ 0 ∈ B ∧ (∀ z ∈ B, z.1 ^ 2 + z.2 ^ 2 < 1) ∧
      ∀ V : Set (ℝ × ℝ), IsOpen V → 0 ∈ V → crosscapChartCapacity E F G B V = 0 := by
  obtain ⟨r, hr, hB, hzero, hdisk, he, hm⟩ :=
    crosscap_local_dyadic_vanishing hE hF h0 hmin hG hH hδmin hδ hHδ hq hne
  refine ⟨r, hr, hB, hzero, hdisk, ?_⟩
  intro V hV hv
  have hlim := he.add hm
  rw [add_zero] at hlim
  refine le_antisymm (ge_of_tendsto hlim ?_) bot_le
  have hsub := crosscap_dyadic_tsupport_subset (inter_mem (ball_mem_nhds _ hr) (hV.mem_nhds hv))
  filter_upwards [eventually_gt_atTop (0 : ℕ), hsub] with N hN hs
  have hp : 0 < ((1 : ℝ) / 2) ^ N := by positivity
  have hl : ((1 : ℝ) / 2) ^ N < 1 := pow_lt_one₀ (by norm_num) (by norm_num) hN.ne'
  have hu : crosscapTest (ball (0 : ℝ × ℝ) r ∩ V)
      (smoothLogCutoff (((1 : ℝ) / 2) ^ N) ∘ crosscapRadius) :=
    ⟨contDiff_infty.mpr (crosscap_cutoff_contDiff hp hl), crosscap_cutoff_compact hp hl,
      hs, crosscap_cutoff_near_origin hp hl⟩
  exact iInf_le_of_le _ (iInf_le _ hu)

end Bicomplex
