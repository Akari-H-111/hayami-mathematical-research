import Bicomplex.Realization

namespace Bicomplex
noncomputable section

def explicitQuadratureLift (t u : ℝ) : ℝ × ℝ × ℝ × ℝ :=
  (Real.sqrt (1-u) * Real.cos (t/2), Real.sqrt (1-u) * Real.sin (t/2),
   Real.sqrt u * Real.sqrt (1-Real.cos t/2),
   Real.sqrt u * Real.sqrt (Real.cos t/2))

theorem explicit_quadrature_realization (t u : ℝ)
    (ht : t ∈ Set.Icc (-(Real.pi/2)) (Real.pi/2)) (hu : u ∈ Set.Icc (0 : ℝ) 1) :
    let z := explicitQuadratureLift t u
    z.1^2 + z.2.1^2 = 1-u ∧
    z.2.2.1^2 + z.2.2.2^2 = u ∧
    quadratureReadout z = StokesV5.ruledSurface (t,u) := by
  have hc : 0 ≤ Real.cos t := Real.cos_nonneg_of_mem_Icc ht
  have hc1 : Real.cos t ≤ 1 := Real.cos_le_one t
  have h0 : 0 ≤ 1-u := by linarith [hu.2]
  have h1 : 0 ≤ 1-Real.cos t/2 := by linarith
  have h2 : 0 ≤ Real.cos t/2 := by positivity
  have ha := Real.sq_sqrt h0
  have hb := Real.sq_sqrt hu.1
  have hd := Real.sq_sqrt h1
  have he := Real.sq_sqrt h2
  have hs := Real.sin_sq_add_cos_sq (t/2)
  have htcos : Real.cos (t/2)^2 - Real.sin (t/2)^2 = Real.cos t := by
    have h := Real.cos_two_mul (t/2)
    rw [show 2*(t/2)=t by ring] at h
    nlinarith
  have htsin : 2*Real.cos (t/2)*Real.sin (t/2) = Real.sin t := by
    have h := Real.sin_two_mul (t/2)
    rw [show 2*(t/2)=t by ring] at h
    nlinarith
  have hq : 2 * Real.sqrt (1-Real.cos t/2) * Real.sqrt (Real.cos t/2) =
      StokesV5.qChart t := by
    have hqnon : 0 ≤ StokesV5.qChart t := Real.sqrt_nonneg _
    have hq2 : StokesV5.qChart t ^ 2 = Real.cos t * (2-Real.cos t) := by
      exact Real.sq_sqrt (mul_nonneg hc (by linarith))
    have hp := Real.sqrt_nonneg (1-Real.cos t/2)
    have hr := Real.sqrt_nonneg (Real.cos t/2)
    have hsquare : (2 * Real.sqrt (1-Real.cos t/2) * Real.sqrt (Real.cos t/2))^2 =
        Real.cos t * (2-Real.cos t) := by
      calc
        _ = 4 * (Real.sqrt (1-Real.cos t/2))^2 * (Real.sqrt (Real.cos t/2))^2 := by ring
        _ = _ := by rw [hd, he]; ring
    have hpos : 0 ≤ 2 * Real.sqrt (1-Real.cos t/2) * Real.sqrt (Real.cos t/2) := by positivity
    nlinarith only [hqnon, hq2, hpos, hsquare]
  dsimp [explicitQuadratureLift, quadratureReadout, StokesV5.ruledSurface]
  constructor
  · calc
      _ = (Real.sqrt (1-u))^2 * (Real.cos (t/2)^2 + Real.sin (t/2)^2) := by ring
      _ = _ := by
        rw [ha, show Real.cos (t/2)^2 + Real.sin (t/2)^2 = 1 by linarith only [hs]]
        ring
  constructor
  · calc
      _ = (Real.sqrt u)^2 * ((Real.sqrt (1-Real.cos t/2))^2 +
        (Real.sqrt (Real.cos t/2))^2) := by ring
      _ = _ := by rw [hb, hd, he]; ring
  · apply Prod.ext
    · calc
        _ = (Real.sqrt (1-u))^2 * (Real.cos (t/2)^2 - Real.sin (t/2)^2) +
            2 * (Real.sqrt u)^2 * (Real.sqrt (1-Real.cos t/2))^2 := by ring
        _ = _ := by rw [ha, hb, hd, htcos]; ring
    · apply Prod.ext
      · calc
          _ = (Real.sqrt (1-u))^2 * (2 * Real.cos (t/2) * Real.sin (t/2)) := by ring
          _ = _ := by rw [ha, htsin]
      · calc
          _ = (Real.sqrt u)^2 * (2 * Real.sqrt (1-Real.cos t/2) * Real.sqrt (Real.cos t/2)) := by ring
          _ = _ := by rw [hb, hq]

end
end Bicomplex
