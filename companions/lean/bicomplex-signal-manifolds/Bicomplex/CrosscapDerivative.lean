import Bicomplex.CrosscapCutoff

namespace Bicomplex
noncomputable section

theorem crosscap_radius_hasFDerivAt (p : ℝ × ℝ) (hp : p ≠ 0) :
    HasFDerivAt crosscapRadius ((crosscapRadius p)⁻¹ •
      (p.1 • ContinuousLinearMap.fst ℝ ℝ ℝ +
       (2 * p.2^3) • ContinuousLinearMap.snd ℝ ℝ ℝ)) p := by
  have hn : p.1^2 + p.2^4 ≠ 0 := by
    by_cases hx : p.1 = 0
    · have hy : p.2 ≠ 0 := fun h => hp (Prod.ext hx h)
      positivity
    · positivity
  have hx := (hasFDerivAt_fst (𝕜 := ℝ) (p := p)).pow 2
  have hy := (hasFDerivAt_snd (𝕜 := ℝ) (p := p)).pow 4
  apply ((hx.add hy).sqrt hn).congr_fderiv
  apply ContinuousLinearMap.ext
  intro v
  norm_num [crosscapRadius, nsmul_eq_mul, mul_inv_rev]
  ring

theorem crosscap_radius_fderiv_apply (p v : ℝ × ℝ) (hp : p ≠ 0) :
    fderiv ℝ crosscapRadius p v =
      (p.1 * v.1 + 2 * p.2^3 * v.2) / crosscapRadius p := by
  rw [(crosscap_radius_hasFDerivAt p hp).fderiv]
  simp [div_eq_inv_mul, mul_add]

theorem crosscap_cutoff_fderiv_apply {ε : ℝ} (he : 0 < ε) (he1 : ε < 1) (p v : ℝ × ℝ) :
    fderiv ℝ (smoothLogCutoff ε ∘ crosscapRadius) p v =
      deriv (smoothLogCutoff ε) (crosscapRadius p) *
        ((p.1 * v.1 + 2 * p.2^3 * v.2) / crosscapRadius p) := by
  by_cases hp : p = 0
  · subst p
    have h : HasFDerivAt (smoothLogCutoff ε ∘ crosscapRadius) (0 : (ℝ × ℝ) →L[ℝ] ℝ) 0 :=
      (hasFDerivAt_const 1 _).congr_of_eventuallyEq (crosscap_cutoff_near_origin he he1)
    simp [h.fderiv]
  · have hh := ((smooth_log_cutoff_contDiff he he1 1).differentiable (by simp)
      (crosscapRadius p)).hasDerivAt
    have hr := (crosscap_radius_hasFDerivAt p hp).differentiableAt.hasFDerivAt
    rw [(hh.comp_hasFDerivAt p hr).fderiv, smul_apply,
      crosscap_radius_fderiv_apply p v hp, smul_eq_mul]

end
end Bicomplex
