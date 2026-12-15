import Mathlib.Analysis.Real.Sqrt
import Mathlib.Tactic.Ring

/-!
# Pointwise comparison for a normalized cross-cap metric

Write H = [[a,b],[b,c]], τ = a+c, δ = ac-b² and A = adj(H).
The numerator of the energy density is the quadratic form of A.
All bounds are scalar. The last theorem assumes uniform bounds at the
point in question and allows a common nonnegative weight R.

For the geometric setting see *Pseudo-Laplacians at Whitney Cross-Caps*,
the adapted form and arclength lemmas and the zero capacity proposition.
No coordinate construction or integral comparison is used here.
-/

namespace Bicomplex

variable {a b c : ℝ}

theorem crosscap_normalized_right_pos (ha : 0 < a) (hδ : 0 < a * c - b ^ 2) :
    0 < c :=
  pos_of_mul_pos_right ((sq_nonneg b).trans_lt (sub_pos.mp hδ)) ha.le

theorem crosscap_normalized_trace_pos (ha : 0 < a) (hδ : 0 < a * c - b ^ 2) :
    0 < a + c :=
  add_pos ha (crosscap_normalized_right_pos ha hδ)

/-- The remainder is the squared norm of A applied to (u,v), even for indefinite H. -/
theorem crosscap_det_mul_sq_le_trace_mul_adjugate (a b c u v : ℝ) :
    (a * c - b ^ 2) * (u ^ 2 + v ^ 2) ≤
      (a + c) * (c * u ^ 2 - 2 * b * u * v + a * v ^ 2) := by
  apply sub_nonneg.mp
  calc
    0 ≤ (c * u - b * v) ^ 2 + (a * v - b * u) ^ 2 :=
      add_nonneg (sq_nonneg _) (sq_nonneg _)
    _ = _ := by ring

/-- The gap is the quadratic form of H. Multiply by a to complete the square. -/
theorem crosscap_adjugate_le_trace_mul_sq (ha : 0 < a) (hδ : 0 < a * c - b ^ 2)
    (u v : ℝ) :
    c * u ^ 2 - 2 * b * u * v + a * v ^ 2 ≤ (a + c) * (u ^ 2 + v ^ 2) := by
  apply sub_nonneg.mp
  apply nonneg_of_mul_nonneg_right _ ha
  calc
    0 ≤ (a * u + b * v) ^ 2 + (a * c - b ^ 2) * v ^ 2 :=
      add_nonneg (sq_nonneg _) (mul_nonneg hδ.le (sq_nonneg v))
    _ = _ := by ring

/-- The positive trace bounds twice the square root of the determinant. -/
theorem crosscap_two_mul_sqrt_det_le_trace (ha : 0 < a) (hδ : 0 < a * c - b ^ 2) :
    2 * Real.sqrt (a * c - b ^ 2) ≤ a + c := by
  apply (sq_le_sq₀ (mul_nonneg zero_le_two (Real.sqrt_nonneg _))
    (crosscap_normalized_trace_pos ha hδ).le).mp
  rw [mul_pow, Real.sq_sqrt hδ.le]
  apply sub_nonneg.mp
  calc
    0 ≤ (a - c) ^ 2 + (2 * b) ^ 2 := add_nonneg (sq_nonneg _) (sq_nonneg _)
    _ = _ := by ring

/-- A lower determinant bound d and an upper trace bound T give reciprocal
energy comparison constants and two-sided mass bounds with the same weight. -/
theorem crosscap_normalized_density_bounds {d T R : ℝ} (ha : 0 < a) (hd : 0 < d)
    (hdet : d ≤ a * c - b ^ 2) (htrace : a + c ≤ T) (hR : 0 ≤ R) (u v : ℝ) :
    let m := Real.sqrt (a * c - b ^ 2)
    let q := (c * u ^ 2 - 2 * b * u * v + a * v ^ 2) / m
    let s := u ^ 2 + v ^ 2
    (Real.sqrt d / T * s * R ≤ q * R ∧ q * R ≤ T / Real.sqrt d * s * R) ∧
      (Real.sqrt d * R ≤ m * R ∧ m * R ≤ T / 2 * R) := by
  intro m q s
  have hδ := hd.trans_le hdet
  have ht := crosscap_normalized_trace_pos ha hδ
  have hm : 0 < m := Real.sqrt_pos.mpr hδ
  have hdm : Real.sqrt d ≤ m := Real.sqrt_le_sqrt hdet
  have hs : 0 ≤ s := add_nonneg (sq_nonneg u) (sq_nonneg v)
  have hlow : m * s ≤ (a + c) * q := by
    unfold q
    rw [← mul_div_assoc, le_div_iff₀ hm, mul_right_comm, show m * m = a * c - b ^ 2 from
      Real.mul_self_sqrt hδ.le]
    exact crosscap_det_mul_sq_le_trace_mul_adjugate a b c u v
  refine ⟨⟨mul_le_mul_of_nonneg_right ?_ hR, mul_le_mul_of_nonneg_right ?_ hR⟩,
    mul_le_mul_of_nonneg_right hdm hR, mul_le_mul_of_nonneg_right ?_ hR⟩
  · rw [div_mul_eq_mul_div]
    exact (div_le_div₀ (mul_nonneg hm.le hs) (mul_le_mul_of_nonneg_right hdm hs) ht
      htrace).trans ((div_le_iff₀' ht).mpr hlow)
  · rw [div_mul_eq_mul_div]
    exact div_le_div₀ (mul_nonneg (ht.le.trans htrace) hs)
      ((crosscap_adjugate_le_trace_mul_sq ha hδ u v).trans
        (mul_le_mul_of_nonneg_right htrace hs)) (Real.sqrt_pos.mpr hd) hdm
  · exact (le_div_iff₀' zero_lt_two).mpr ((crosscap_two_mul_sqrt_det_le_trace ha hδ).trans htrace)

end Bicomplex
