import Bicomplex.CrosscapMetricBridge

namespace Bicomplex
noncomputable section
open MeasureTheory Filter
open scoped Topology ENNReal ContDiff

def crosscapTest (U : Set (ℝ × ℝ)) (u : ℝ × ℝ → ℝ) : Prop :=
  ContDiff ℝ ∞ u ∧ HasCompactSupport u ∧ tsupport u ⊆ U ∧
    ∀ᶠ p in 𝓝 (0 : ℝ × ℝ), u p = 1

def crosscapCost (u : ℝ × ℝ → ℝ) : ℝ≥0∞ :=
  (∫⁻ p, ENNReal.ofReal (crosscapPullbackEnergy u p)) +
    ∫⁻ p, ENNReal.ofReal (u p ^ 2 * crosscapAreaDensity p)

def crosscapCapacity (U : Set (ℝ × ℝ)) : ℝ≥0∞ :=
  ⨅ u, ⨅ _ : crosscapTest U u, crosscapCost u

theorem crosscap_dyadic_cost_tendsto_zero :
    Tendsto (fun N : ℕ => crosscapCost (smoothLogCutoff (((1:ℝ)/2)^N) ∘ crosscapRadius))
      atTop (𝓝 0) := by
  have ht : Tendsto (fun N : ℕ => ((1:ℝ)/2)^N) atTop (𝓝 0) :=
    tendsto_pow_atTop_nhds_zero_of_lt_one (by norm_num) (by norm_num)
  have hm := ENNReal.tendsto_ofReal ((ht.pow 2).const_mul 12)
  simp only [zero_pow (by decide : (2:ℕ) ≠ 0), mul_zero, ENNReal.ofReal_zero] at hm
  have hs := crosscap_dyadic_pullback_tendsto_zero.add hm
  rw [add_zero] at hs
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds hs
    (Eventually.of_forall fun _ => bot_le) ?_
  filter_upwards [eventually_gt_atTop (0 : ℕ)] with N hN
  exact add_le_add le_rfl (crosscap_cutoff_mass_bound (by positivity)
    (pow_lt_one₀ (by norm_num) (by norm_num) hN.ne'))

theorem crosscap_capacity_eq_zero_of_support {U : Set (ℝ × ℝ)}
    (hU : ∀ᶠ N : ℕ in atTop, tsupport (smoothLogCutoff (((1:ℝ)/2)^N) ∘ crosscapRadius) ⊆ U) :
    crosscapCapacity U = 0 := by
  refine le_antisymm (ge_of_tendsto crosscap_dyadic_cost_tendsto_zero ?_) bot_le
  filter_upwards [eventually_gt_atTop (0 : ℕ), hU] with N hN hsub
  have he : 0 < ((1:ℝ)/2)^N := by positivity
  have he1 : ((1:ℝ)/2)^N < 1 := pow_lt_one₀ (by norm_num) (by norm_num) hN.ne'
  have hu : crosscapTest U (smoothLogCutoff (((1:ℝ)/2)^N) ∘ crosscapRadius) :=
    ⟨contDiff_infty.mpr (crosscap_cutoff_contDiff he he1), crosscap_cutoff_compact he he1,
      hsub, crosscap_cutoff_near_origin he he1⟩
  exact iInf_le_of_le _ (iInf_le _ hu)

theorem crosscap_capacity_univ_eq_zero : crosscapCapacity Set.univ = 0 :=
  crosscap_capacity_eq_zero_of_support (Eventually.of_forall fun _ => Set.subset_univ _)

end
end Bicomplex
