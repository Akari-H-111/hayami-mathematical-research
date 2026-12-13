import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Mathlib.Analysis.SpecialFunctions.Log.InvLog
import Mathlib.Analysis.SpecialFunctions.SmoothTransition

namespace Bicomplex
noncomputable section
open MeasureTheory Filter
open scoped Topology

/-- The unsmoothed radial model on the annulus, not a zero-capacity theorem. -/
def logarithmicCutoff (ε ρ : ℝ) : ℝ := Real.log (ε/ρ) / Real.log (1/ε)

theorem logarithmic_cutoff_derivative {ε ρ : ℝ} (hε : 0 < ε) (hρ : 0 < ρ) :
    HasDerivAt (logarithmicCutoff ε) (-1 / (ρ * Real.log (1/ε))) ρ := by
  have h := ((hasDerivAt_const ρ (Real.log ε)).sub
    (Real.hasDerivAt_log hρ.ne')).div_const (Real.log (1/ε))
  have he : logarithmicCutoff ε =ᶠ[𝓝 ρ]
      (fun x => (Real.log ε - Real.log x) / Real.log (1/ε)) := by
    filter_upwards [Ioi_mem_nhds hρ] with x hx
    simp [logarithmicCutoff, Real.log_div hε.ne' hx.ne']
  apply (h.congr_of_eventuallyEq he).congr_deriv
  ring

theorem logarithmic_cutoff_energy {ε : ℝ} (hε : 0 < ε) (hε1 : ε < 1) :
    (∫ ρ in ε^2..ε, (deriv (logarithmicCutoff ε) ρ)^2 * (2*Real.pi*ρ)) =
      2*Real.pi / Real.log (1/ε) := by
  have hlog : Real.log (1/ε) ≠ 0 := ne_of_gt (Real.log_pos (by
    rw [one_lt_div hε]; exact hε1))
  have hε2 : 0 < ε^2 := sq_pos_of_pos hε
  have hle : ε^2 ≤ ε := by nlinarith
  calc
    _ = ∫ ρ in ε^2..ε, (2*Real.pi / Real.log (1/ε)^2) * ρ⁻¹ := by
      apply intervalIntegral.integral_congr
      intro ρ hρ
      rw [Set.uIcc_of_le hle] at hρ
      have hρ' : 0 < ρ := lt_of_lt_of_le hε2 hρ.1
      dsimp only
      rw [(logarithmic_cutoff_derivative hε hρ').deriv]
      field_simp
      <;> ring
    _ = (2*Real.pi / Real.log (1/ε)^2) * Real.log (ε/(ε^2)) := by
      rw [intervalIntegral.integral_const_mul, integral_inv_of_pos hε2 hε]
    _ = 2*Real.pi / Real.log (1/ε) := by
      rw [show ε/(ε^2) = 1/ε by field_simp]
      field_simp

theorem logarithmic_cutoff_energy_tends_to_zero :
    Tendsto (fun ε : ℝ => 2*Real.pi / Real.log (1/ε)) (𝓝[>] 0) (𝓝 0) := by
  have hlog : Tendsto (fun ε : ℝ => Real.log (1/ε)) (𝓝[>] 0) atTop := by
    simp_rw [one_div, Real.log_inv]
    exact tendsto_neg_atBot_atTop.comp Real.tendsto_log_nhdsGT_zero
  simpa [div_eq_mul_inv] using tendsto_const_nhds.mul (tendsto_inv_atTop_zero.comp hlog)

open Real

/-- The positive-radius profile extended through the center by its inner value. -/
def smoothLogCutoff (ε ρ : ℝ) : ℝ :=
  if 0 < ρ then smoothTransition (logarithmicCutoff ε ρ) else 1

theorem smooth_log_cutoff_agrees {ε ρ : ℝ} (hρ : 0 < ρ) :
    smoothLogCutoff ε =ᶠ[𝓝 ρ] smoothTransition ∘ logarithmicCutoff ε := by
  filter_upwards [Ioi_mem_nhds hρ] with x hx
  exact if_pos (show 0 < x from hx)

theorem smooth_log_cutoff_inner {ε ρ : ℝ} (he : 0 < ε) (he1 : ε < 1) (hi : ρ ≤ ε^2) :
    smoothLogCutoff ε ρ = 1 := by
  unfold smoothLogCutoff
  split
  · rename_i hp
    apply smoothTransition.one_of_one_le
    apply (one_le_div (log_pos ((one_lt_div he).mpr he1))).mpr
    apply log_le_log (one_div_pos.mpr he)
    rw [div_le_div_iff₀ he hp, one_mul, ← sq]
    exact hi
  · rfl

theorem smooth_log_cutoff_outer {ε ρ : ℝ} (he : 0 < ε) (he1 : ε < 1) (ho : ε ≤ ρ) :
    smoothLogCutoff ε ρ = 0 := by
  have hp := he.trans_le ho
  rw [smoothLogCutoff, if_pos hp]
  exact smoothTransition.zero_of_nonpos (div_nonpos_of_nonpos_of_nonneg
    (log_nonpos (div_pos he hp).le ((div_le_one hp).mpr ho))
    (log_pos ((one_lt_div he).mpr he1)).le)

theorem smooth_log_cutoff_contDiff {ε : ℝ} (he : 0 < ε) (he1 : ε < 1) :
    ∀ k : ℕ, ContDiff ℝ k (smoothLogCutoff ε) := by
  intro k
  apply contDiff_iff_contDiffAt.mpr
  intro ρ
  by_cases hp : 0 < ρ
  · apply ContDiffAt.congr_of_eventuallyEq _ (smooth_log_cutoff_agrees hp)
    apply smoothTransition.contDiffAt.comp
    exact ((contDiffAt_const.div contDiffAt_id hp.ne').log
      (div_pos he hp).ne').div_const _
  · apply (contDiffAt_const (c := (1 : ℝ))).congr_of_eventuallyEq
    filter_upwards [Iio_mem_nhds ((not_lt.mp hp).trans_lt (sq_pos_of_pos he))] with x hx
    exact smooth_log_cutoff_inner he he1 (le_of_lt hx)

theorem smooth_model_energy_bound : ∃ C : ℝ, ∀ ε : ℝ, 0 < ε → ε < 1 →
    (∫ ρ in ε^2..ε, (deriv (smoothTransition ∘ logarithmicCutoff ε) ρ)^2 * (2*Real.pi*ρ)) ≤
      C * (2*Real.pi / log (1/ε)) := by
  have hs : ContDiff ℝ 1 smoothTransition := smoothTransition.contDiff
  have hd := hs.continuous_deriv le_rfl
  obtain ⟨M, hM⟩ :=
    (isCompact_Icc (a := (0 : ℝ)) (b := 1)).exists_bound_of_continuousOn hd.continuousOn
  refine ⟨M^2, fun ε he he1 => ?_⟩
  have hle : ε^2 ≤ ε := by nlinarith
  have hl : 0 < log (1/ε) := log_pos ((one_lt_div he).mpr he1)
  have hp : ∀ x ∈ Set.Icc (ε^2) ε, 0 < x := fun x hx => lt_of_lt_of_le (sq_pos_of_pos he) hx.1
  have hf : ContinuousOn (logarithmicCutoff ε) (Set.Icc (ε^2) ε) :=
    fun x hx => (logarithmic_cutoff_derivative he (hp x hx)).continuousAt.continuousWithinAt
  have hg : ContinuousOn (deriv (logarithmicCutoff ε)) (Set.Icc (ε^2) ε) := by
    apply (show ContinuousOn (fun x : ℝ => -1 / (x * log (1/ε))) (Set.Icc (ε^2) ε) from
      continuousOn_const.div (continuousOn_id.mul continuousOn_const)
        (fun x hx => (mul_pos (hp x hx) hl).ne')).congr
    exact fun x hx => (logarithmic_cutoff_derivative he (hp x hx)).deriv
  have hc : Set.EqOn (deriv (smoothTransition ∘ logarithmicCutoff ε))
      (fun x => deriv smoothTransition (logarithmicCutoff ε x) * deriv (logarithmicCutoff ε) x)
        (Set.Icc (ε^2) ε) :=
    fun x hx => ((hs.differentiable one_ne_zero _).hasDerivAt.comp x
      (logarithmic_cutoff_derivative he (hp x hx)).differentiableAt.hasDerivAt).deriv
  have hw : ContinuousOn (fun x : ℝ => 2*Real.pi*x) (Set.Icc (ε^2) ε) :=
    continuousOn_const.mul continuousOn_id
  rw [← logarithmic_cutoff_energy he he1, ← intervalIntegral.integral_const_mul]
  apply intervalIntegral.integral_mono_on hle
  · apply ContinuousOn.intervalIntegrable
    rw [Set.uIcc_of_le hle]
    exact ((((hd.comp_continuousOn hf).mul hg).congr hc).pow 2).mul hw
  · apply ContinuousOn.intervalIntegrable
    rw [Set.uIcc_of_le hle]
    exact continuousOn_const.mul ((hg.pow 2).mul hw)
  intro x hx
  have hx0 := hp x hx
  have hm : logarithmicCutoff ε x ∈ Set.Icc (0:ℝ) 1 := by
    refine ⟨div_nonneg (log_nonneg ((one_le_div hx0).mpr hx.2)) hl.le, ?_⟩
    apply (div_le_one hl).mpr
    apply log_le_log (div_pos he hx0)
    rw [div_le_div_iff₀ hx0 he, one_mul, ← sq]
    exact hx.1
  have hb := hM _ hm
  rw [Real.norm_eq_abs] at hb
  have hb2 := pow_le_pow_left₀ (abs_nonneg _) hb 2
  rw [sq_abs] at hb2
  rw [hc hx, mul_pow, ← mul_assoc (M^2)]
  exact mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right hb2 (sq_nonneg _)) (by positivity)

theorem smooth_model_energy_tends_to_zero :
    Tendsto (fun ε : ℝ => ∫ ρ in ε^2..ε,
      (deriv (smoothTransition ∘ logarithmicCutoff ε) ρ)^2 * (2*Real.pi*ρ))
        (𝓝[>] 0) (𝓝 0) := by
  obtain ⟨C, hC⟩ := smooth_model_energy_bound
  have hu := logarithmic_cutoff_energy_tends_to_zero.const_mul C
  rw [mul_zero] at hu
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds hu ?_ ?_
  · filter_upwards [self_mem_nhdsWithin, mem_nhdsWithin_of_mem_nhds (gt_mem_nhds zero_lt_one)]
      with ε (he : 0 < ε) (he1 : ε < 1)
    apply intervalIntegral.integral_nonneg (by nlinarith : ε^2 ≤ ε)
    intro ρ hρ
    have hρ' := lt_of_lt_of_le (sq_pos_of_pos he) hρ.1
    positivity
  · filter_upwards [self_mem_nhdsWithin, mem_nhdsWithin_of_mem_nhds (gt_mem_nhds zero_lt_one)]
      with ε he he1 using hC ε he he1

end
end Bicomplex
