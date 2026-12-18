import Bicomplex.CrosscapChartIntegrability

namespace Bicomplex

open Filter MeasureTheory Metric
open scoped ENNReal Topology ContDiff

/-- One ball works for all globally smooth functions. Localizing the input
inside the finite-energy ball leaves every sufficiently late dyadic error
unchanged, even if the approximation theorem chose a larger ball. -/
theorem crosscap_local_smooth_punctured_approximation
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
    let χ := fun N : ℕ => smoothLogCutoff (((1 : ℝ) / 2) ^ N) ∘ crosscapRadius
    let Q := crosscapChartEnergyDensity E F G
    let mass := fun (u : ℝ × ℝ → ℝ) (z : ℝ × ℝ) =>
      ENNReal.ofReal (u z ^ 2 * Real.sqrt (E z * G z - F z ^ 2))
    ∃ r : ℝ, 0 < r ∧
      let B := ball (0 : ℝ × ℝ) r
      MeasurableSet B ∧ 0 ∈ B ∧ (∀ z ∈ B, z.1 ^ 2 + z.2 ^ 2 < 1) ∧
      ∀ u : ℝ × ℝ → ℝ, ContDiff ℝ ∞ u →
        let v := fun N => (1 - χ N) * u
        AEMeasurable (Q u) (volume.restrict B) ∧ (∫⁻ z in B, Q u z ∂volume) ≠ ⊤ ∧
        (∀ᶠ N in atTop, ContDiff ℝ ∞ (v N) ∧ tsupport (v N) ⊆ tsupport u ∧
          ∀ᶠ z in 𝓝 0, v N z = 0) ∧
        Tendsto (fun N => (∫⁻ z in B, Q (u - v N) z ∂volume) +
          ∫⁻ z in B, mass (u - v N) z ∂volume) atTop (𝓝 0) := by
  intro χ Q mass
  obtain ⟨s, hs, hS, _, hdisk, hfin⟩ :=
    crosscap_local_chart_energy_finite hE hF h0 hmin hG hH hδmin hδ hHδ hq hne hEF
  obtain ⟨t, ht, _, _, _, happ⟩ :=
    crosscap_chart_punctured_approximation hE hF h0 hmin hG hH hδmin hδ hHδ hq hne
  let B := ball (0 : ℝ × ℝ) (min s t)
  have hBs : B ⊆ ball 0 s := ball_subset_ball (min_le_left _ _)
  have hBt : B ⊆ ball 0 t := ball_subset_ball (min_le_right _ _)
  have hc : ∀ᶠ N in atTop, ContDiff ℝ ∞ (χ N) ∧ ∀ᶠ z in 𝓝 0, χ N z = 1 := by
    filter_upwards [eventually_gt_atTop (0 : ℕ)] with N hN
    have hp : 0 < ((1 : ℝ) / 2) ^ N := by positivity
    have hl : ((1 : ℝ) / 2) ^ N < 1 := pow_lt_one₀ (by norm_num) (by norm_num) hN.ne'
    exact ⟨contDiff_infty.mpr (crosscap_cutoff_contDiff hp hl), crosscap_cutoff_near_origin hp hl⟩
  obtain ⟨k, ⟨hk, hk1⟩, hks⟩ :=
    (hc.and (crosscap_dyadic_tsupport_subset (ball_mem_nhds _ hs))).exists
  have hr := lt_min hs ht
  refine ⟨min s t, hr, measurableSet_ball, mem_ball_self hr, fun z hz => hdisk z (hBs hz), ?_⟩
  intro u hu v
  obtain ⟨hm, hi⟩ := hfin u (hu.of_le (by simp))
  refine ⟨hm.mono_measure (Measure.restrict_mono hBs le_rfl),
    ((lintegral_mono_set hBs).trans_lt (lt_top_iff_ne_top.mpr hi)).ne, ?_, ?_⟩
  · filter_upwards [hc] with N hN
    refine ⟨((contDiff_const (c := (1 : ℝ))).sub hN.1).mul hu, tsupport_mul_subset_right, ?_⟩
    filter_upwards [hN.2] with z hz
    simp [v, hz]
  let w := χ k * u
  have hw : ContDiff ℝ ∞ w := hk.mul hu
  have hsupport : Function.support (Q w) ⊆ ball 0 s := by
    have hsub : tsupport w ⊆ ball 0 s := tsupport_mul_subset_left.trans hks
    apply Function.support_subset_iff'.mpr
    intro z hz
    have hout : z ∉ tsupport w := fun hwz => hz (hsub hwz)
    have hder := fderiv_of_notMem_tsupport ℝ hout
    simp [Q, crosscapChartEnergyDensity, hder, crosscapChartEnergy]
  obtain ⟨hwm, hwi⟩ := hfin w (hw.of_le (by simp))
  have hglobal := (aemeasurable_indicator_iff hS).mpr hwm
  rw [Set.indicator_eq_self.mpr hsupport] at hglobal
  rw [setLIntegral_eq_of_support_subset hsupport] at hwi
  obtain ⟨M, hM⟩ := (isCompact_closedBall (0 : ℝ × ℝ) t).exists_bound_of_continuousOn
    hw.continuous.continuousOn
  have hlim := (happ w M hw (fun z hz => hM z (ball_subset_closedBall hz))
    hglobal.restrict ((setLIntegral_le_lintegral _ _).trans_lt (lt_top_iff_ne_top.mpr hwi)).ne).2
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds hlim
    (Eventually.of_forall fun _ => bot_le) ?_
  filter_upwards [crosscap_dyadic_tsupport_subset (U := {z | χ k z = 1}) hk1] with N hN
  have herr : u - v N = w - (1 - χ N) * w := by
    funext z
    by_cases hz : χ N z = 0
    · simp [v, hz]
    · have hz1 : χ k z = 1 := hN (subset_closure (show z ∈ Function.support (χ N) from hz))
      simp [v, w, hz1]
  rw [herr]
  exact add_le_add (lintegral_mono_set hBt) (lintegral_mono_set hBt)

end Bicomplex
