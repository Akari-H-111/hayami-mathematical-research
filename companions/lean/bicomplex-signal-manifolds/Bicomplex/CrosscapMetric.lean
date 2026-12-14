import Bicomplex.Realization
import Mathlib.Analysis.Calculus.Deriv.Prod
import Mathlib.Analysis.Calculus.Deriv.Pow

namespace Bicomplex
noncomputable section

def crosscapTangent (p : ℝ × ℝ) (s t : ℝ) : ℝ × ℝ × ℝ :=
  (s, s*p.2 + p.1*t, 2*p.2*t)

theorem crosscap_tangent_deriv (p : ℝ × ℝ) (s t : ℝ) :
    HasDerivAt (fun r : ℝ => standardCrosscap (p.1 + r*s, p.2 + r*t))
      (crosscapTangent p s t) 0 := by
  have h (x v : ℝ) : HasDerivAt (fun r : ℝ => x + r*v) v 0 := by
    simpa using (((hasDerivAt_id' (0 : ℝ)).mul_const v).const_add x)
  have hx := h p.1 s
  have hy := h p.2 t
  simpa [standardCrosscap, crosscapTangent] using hx.prodMk ((hx.mul hy).prodMk (hy.pow 2))

def crosscapDot (u v : ℝ × ℝ × ℝ) : ℝ :=
  u.1*v.1 + u.2.1*v.2.1 + u.2.2*v.2.2

def crosscapDet (p : ℝ × ℝ) : ℝ := p.1^2 + 4*p.2^2 + 4*p.2^4

theorem crosscap_gram_det (p : ℝ × ℝ) :
    let U := crosscapTangent p 1 0
    let V := crosscapTangent p 0 1
    crosscapDot U U * crosscapDot V V - (crosscapDot U V)^2 = crosscapDet p := by
  dsimp [crosscapTangent, crosscapDot, crosscapDet]
  ring

theorem crosscap_det_pos (p : ℝ × ℝ) (hp : p ≠ 0) : 0 < crosscapDet p := by
  unfold crosscapDet
  by_cases hx : p.1 = 0
  · have hy : p.2 ≠ 0 := fun h => hp (Prod.ext hx h)
    positivity
  · positivity

def crosscapAdjugate (p : ℝ × ℝ) (a b : ℝ) : ℝ × ℝ × ℝ :=
  crosscapTangent p ((p.1^2 + 4*p.2^2)*a - p.1*p.2*b) ((1 + p.2^2)*b - p.1*p.2*a)

theorem crosscap_adjugate_pairing (p : ℝ × ℝ) (a b s t : ℝ) :
    crosscapDot (crosscapAdjugate p a b) (crosscapTangent p s t) =
      crosscapDet p * (s*a + t*b) := by
  dsimp [crosscapAdjugate, crosscapTangent, crosscapDot, crosscapDet]
  ring

theorem crosscap_adjugate_sq (p : ℝ × ℝ) (a b : ℝ) :
    crosscapDot (crosscapAdjugate p a b) (crosscapAdjugate p a b) =
      crosscapDet p * crosscapEnergy p.1 p.2 b (-a) := by
  nth_rw 2 [crosscapAdjugate]
  rw [crosscap_adjugate_pairing]
  unfold crosscapEnergy
  ring

def crosscapGradient (p : ℝ × ℝ) (a b : ℝ) : ℝ × ℝ × ℝ :=
  (crosscapDet p)⁻¹ • crosscapAdjugate p a b

private theorem dot_smul (u v : ℝ × ℝ × ℝ) (s t : ℝ) :
    crosscapDot (s • u) (t • v) = s*t*crosscapDot u v := by
  simp [crosscapDot]
  ring

theorem crosscap_gradient_pairing (p : ℝ × ℝ) (a b s t : ℝ) (hp : p ≠ 0) :
    crosscapDot (crosscapGradient p a b) (crosscapTangent p s t) = s*a + t*b := by
  have h := dot_smul (crosscapAdjugate p a b) (crosscapTangent p s t) (crosscapDet p)⁻¹ 1
  simpa [crosscapGradient, crosscap_adjugate_pairing, (crosscap_det_pos p hp).ne'] using h

def crosscapMetricDensity (p : ℝ × ℝ) (a b : ℝ) : ℝ :=
  crosscapDot (crosscapGradient p a b) (crosscapGradient p a b) * crosscapAreaDensity p

theorem crosscap_metric_density (p : ℝ × ℝ) (a b : ℝ) (hp : p ≠ 0) :
    crosscapMetricDensity p a b =
      crosscapEnergy p.1 p.2 b (-a) / (p.1^2 + 4*p.2^2 + 4*p.2^4) * crosscapAreaDensity p := by
  have hd := crosscap_det_pos p hp
  unfold crosscapMetricDensity crosscapGradient
  rw [dot_smul, crosscap_adjugate_sq, ← crosscapDet]
  field_simp

end
end Bicomplex
