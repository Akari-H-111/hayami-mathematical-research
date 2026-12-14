import Bicomplex.CrosscapCutoff

namespace Bicomplex
open Filter
open scoped Topology

theorem crosscap_dyadic_tsupport_subset {U : Set (ℝ × ℝ)} (hU : U ∈ 𝓝 (0 : ℝ × ℝ)) :
    ∀ᶠ N : ℕ in atTop, tsupport (smoothLogCutoff (((1:ℝ)/2)^N) ∘ crosscapRadius) ⊆ U := by
  obtain ⟨r, hr, hball⟩ := Metric.mem_nhds_iff.mp hU
  have ht := tendsto_pow_atTop_nhds_zero_of_lt_one (show 0 ≤ (1:ℝ)/2 by norm_num)
    (by norm_num)
  filter_upwards [ht (Iio_mem_nhds hr), ht (Iio_mem_nhds (sq_pos_of_pos hr)),
    ht (Iio_mem_nhds zero_lt_one)] with N hr₁ hr₂ he₁
  let ε := ((1:ℝ)/2)^N
  have he : 0 < ε := by unfold ε; positivity
  have hc : Continuous crosscapRadius := by unfold crosscapRadius; fun_prop
  refine Set.Subset.trans (closure_minimal ?_ (isClosed_le hc (continuous_const (y := ε)))) ?_
  · intro p hp
    exact le_of_not_gt fun h => hp (smooth_log_cutoff_outer he he₁ h.le)
  rintro ⟨x,y⟩ hp
  apply hball
  change Real.sqrt (x^2 + y^4) ≤ ε at hp
  have hs := (Real.sqrt_le_iff.mp hp).2
  have hx : |x| ≤ ε := (sq_le_sq₀ (abs_nonneg x) he.le).mp (by
    rw [sq_abs]; nlinarith [sq_nonneg (y^2)])
  have hy : y^2 ≤ ε := (sq_le_sq₀ (sq_nonneg y) he.le).mp (by
    nlinarith [sq_nonneg x])
  have hy' : |y| < r := (sq_lt_sq₀ (abs_nonneg y) hr.le).mp (by
    rw [sq_abs]; exact hy.trans_lt hr₂)
  simpa [Metric.mem_ball, Prod.dist_eq, Real.dist_eq] using
    (max_lt (hx.trans_lt (show ε < r from hr₁)) hy')

end Bicomplex
