import Bicomplex.CrosscapShell
import Mathlib.Analysis.SpecialFunctions.Sqrt

namespace Bicomplex
noncomputable section
open MeasureTheory Filter
open scoped Topology

theorem smooth_log_cutoff_deriv_off_band {ε ρ : ℝ} (he : 0 < ε) (he1 : ε < 1)
    (hρ : ρ ∉ Set.Icc (ε^2) ε) : deriv (smoothLogCutoff ε) ρ = 0 := by
  rcases lt_or_ge ρ (ε^2) with hi | hi
  · apply ((hasDerivAt_const ρ (1 : ℝ)).congr_of_eventuallyEq _).deriv
    filter_upwards [Iio_mem_nhds hi] with x hx
    exact smooth_log_cutoff_inner he he1 (le_of_lt hx)
  · have ho : ε < ρ := lt_of_not_ge fun h => hρ ⟨hi, h⟩
    apply ((hasDerivAt_const ρ (0 : ℝ)).congr_of_eventuallyEq _).deriv
    filter_upwards [Ioi_mem_nhds ho] with x hx
    exact smooth_log_cutoff_outer he he1 (le_of_lt hx)

theorem crosscap_radial_energy_off_band {ε : ℝ} (he : 0 < ε) (he1 : ε < 1)
    {p : ℝ × ℝ} (hp : crosscapRadius p ∉ Set.Icc (ε^2) ε) :
    crosscapRadialEnergy (smoothLogCutoff ε) p = 0 := by
  simp [crosscapRadialEnergy, smooth_log_cutoff_deriv_off_band he he1 hp]

theorem crosscap_radial_energy_eq_band {ε : ℝ} (he : 0 < ε) (he1 : ε < 1) :
    (∫⁻ p, ENNReal.ofReal (crosscapRadialEnergy (smoothLogCutoff ε) p)) =
      ∫⁻ p in {p | crosscapRadius p ∈ Set.Icc (ε^2) ε},
        ENNReal.ofReal (crosscapRadialEnergy (smoothLogCutoff ε) p) := by
  have hm : Measurable crosscapRadius := by unfold crosscapRadius; fun_prop
  have hband : MeasurableSet {p | crosscapRadius p ∈ Set.Icc (ε^2) ε} :=
    hm measurableSet_Icc
  rw [← lintegral_indicator hband]
  apply lintegral_congr
  intro p
  by_cases hp : crosscapRadius p ∈ Set.Icc (ε^2) ε
  · rw [Set.indicator_of_mem (show p ∈ {p | crosscapRadius p ∈ Set.Icc (ε^2) ε} from hp)]
  · rw [Set.indicator_of_notMem (show p ∉ {p | crosscapRadius p ∈ Set.Icc (ε^2) ε} from hp)]
    simp [crosscap_radial_energy_off_band he he1 hp]

theorem crosscap_cutoff_contDiff {ε : ℝ} (he : 0 < ε) (he1 : ε < 1) (k : ℕ) :
    ContDiff ℝ k (smoothLogCutoff ε ∘ crosscapRadius) := by
  apply contDiff_iff_contDiffAt.mpr
  intro p
  by_cases hp : p.1^2 + p.2^4 = 0
  · have hr : crosscapRadius p < ε^2 := by
      simpa [crosscapRadius, hp] using sq_pos_of_pos he
    have hc : Continuous crosscapRadius := by unfold crosscapRadius; fun_prop
    apply (contDiffAt_const (c := (1 : ℝ))).congr_of_eventuallyEq
    filter_upwards [hc.continuousAt (Iio_mem_nhds hr)] with q hq
    exact smooth_log_cutoff_inner he he1 (le_of_lt hq)
  · apply (smooth_log_cutoff_contDiff he he1 k).contDiffAt.comp
    have h : ContDiffAt ℝ k (fun q : ℝ × ℝ => q.1^2 + q.2^4) p := by fun_prop
    exact h.sqrt hp

theorem crosscap_cutoff_compact {ε : ℝ} (he : 0 < ε) (he1 : ε < 1) :
    HasCompactSupport (smoothLogCutoff ε ∘ crosscapRadius) := by
  apply HasCompactSupport.intro
    ((isCompact_Icc (a := (-1 : ℝ)) (b := 1)).prod (isCompact_Icc (a := (-1 : ℝ)) (b := 1)))
  rintro ⟨x,y⟩ hp
  apply smooth_log_cutoff_outer he he1
  by_contra! h
  change Real.sqrt (x^2+y^4) < ε at h
  have hs := (Real.sqrt_le_iff.mp h.le).2
  apply hp
  change x ∈ Set.Icc (-1 : ℝ) 1 ∧ y ∈ Set.Icc (-1 : ℝ) 1
  have hx : x^2 < 1 := by nlinarith [sq_nonneg (y^2)]
  have hy : y^2 < 1 := by nlinarith [sq_nonneg x, sq_nonneg (y^2-1)]
  exact ⟨⟨by nlinarith, by nlinarith⟩, ⟨by nlinarith, by nlinarith⟩⟩

theorem crosscap_cutoff_near_origin {ε : ℝ} (he : 0 < ε) (he1 : ε < 1) :
    ∀ᶠ p in 𝓝 ((0,0) : ℝ × ℝ), smoothLogCutoff ε (crosscapRadius p) = 1 := by
  have hr : crosscapRadius (0,0) < ε^2 := by
    simpa [crosscapRadius] using sq_pos_of_pos he
  have hc : Continuous crosscapRadius := by unfold crosscapRadius; fun_prop
  filter_upwards [hc.continuousAt (Iio_mem_nhds hr)] with p hp
  exact smooth_log_cutoff_inner he he1 (le_of_lt hp)

theorem crosscap_cutoff_mass_bound {ε : ℝ} (he : 0 < ε) (he1 : ε < 1) :
    (∫⁻ p, ENNReal.ofReal ((smoothLogCutoff ε (crosscapRadius p))^2 * crosscapAreaDensity p)) ≤
      ENNReal.ofReal (12*ε^2) := by
  refine le_trans ?_ (crosscap_sublevel_area_bound he.le he1.le)
  have hm : Measurable crosscapRadius := by unfold crosscapRadius; fun_prop
  have hs : MeasurableSet {p | crosscapRadius p ≤ ε} := hm measurableSet_Iic
  rw [← lintegral_indicator hs]
  apply lintegral_mono
  intro p
  by_cases hp : crosscapRadius p ≤ ε
  · rw [Set.indicator_of_mem (show p ∈ {p | crosscapRadius p ≤ ε} from hp)]
    apply ENNReal.ofReal_le_ofReal
    apply mul_le_of_le_one_left (show 0 ≤ crosscapAreaDensity p from Real.sqrt_nonneg _)
    unfold smoothLogCutoff
    split
    · exact pow_le_one₀ (Real.smoothTransition.nonneg _) (Real.smoothTransition.le_one _)
    · simp
  · simp [smooth_log_cutoff_outer he he1 (le_of_not_ge hp)]

end
end Bicomplex
