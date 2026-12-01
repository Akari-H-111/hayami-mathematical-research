import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecialFunctions.Sqrt

/-!
# The curved locus `G = 2cos 2πy₁ + 2cos 2πy₂ - 1 = 0` (Paper III)

Exact trigonometric identities for the curved rank-drop locus of Paper III.

* `curve_slice`: on the vertical line `y₁ = 1/3`, `G = -4 sin²(π y₂)`.
* `G_sub_H`: with `H = 2cos 2πy₁ + 1`, the identity `G - H = -4 sin²(π y₂)` holds on all of `𝕋²`.
* Three torsion zeros of `G`: `(1/10, 3/10)`, `(1/6, 1/4)` and `(1/3, 0)`.
* `curvature_bracket_pos`: the bracket `(c/2)(1 - u v)` in the curvature of the level curve
  `2u + 2v = c` (with `u = cos 2πy₁`, `v = cos 2πy₂`) is at least `(c/2)(1 - c²/16) > 0`
  for `0 < c < 4`.
* `curved_slice_witness_bound`: for `N = 3a`, the lattice point `(a/N, 1/N) = (1/3, 1/N)`
  gives `|G| = 4 sin²(π/N) ≤ 4π²/N²`.
* `bulge_row_norm_sq`: the squared norm of the row `(G², G H)` equals `G² (G² + H²)`, and
  `G² (G² + (G + 4 sin² π v)²)` on the torus; `bulge_comparison` compares
  `√(g² + (g + K)²)` with `|g| + K` up to the constants `1/(1+√2)` and `2`.
-/

namespace InfoTop

open Real

/-- `G(1/3, y) = -4 sin²(π y)`. -/
theorem curve_slice (y : ℝ) :
    2 * cos (2 * π / 3) + 2 * cos (2 * π * y) - 1 = -4 * sin (π * y) ^ 2 := by
  have h3 : cos (2 * π / 3) = -1 / 2 := by
    have : 2 * π / 3 = π - π / 3 := by ring
    rw [this, cos_pi_sub, cos_pi_div_three]; norm_num
  have h2 : cos (2 * π * y) = 1 - 2 * sin (π * y) ^ 2 := by
    rw [show 2 * π * y = 2 * (π * y) by ring, cos_two_mul, cos_sq']; ring
  rw [h3, h2]; ring

/-- `G - H = -4 sin²(π y₂)` for `G = 2cos 2πy₁ + 2cos 2πy₂ - 1` and `H = 2cos 2πy₁ + 1`. -/
theorem G_sub_H (y₁ y₂ : ℝ) :
    (2 * cos (2 * π * y₁) + 2 * cos (2 * π * y₂) - 1) - (2 * cos (2 * π * y₁) + 1)
      = -4 * sin (π * y₂) ^ 2 := by
  rw [show 2 * π * y₂ = 2 * (π * y₂) by ring, cos_two_mul, cos_sq']; ring

/-- The golden torsion zero `(1/10, 3/10)`: `2cos(π/5) + 2cos(3π/5) - 1 = 0`. -/
theorem golden_zero : 2 * cos (π / 5) + 2 * cos (3 * π / 5) - 1 = 0 := by
  have h35 : cos (3 * π / 5) = -cos (2 * π / 5) := by
    rw [show 3 * π / 5 = π - 2 * π / 5 by ring, cos_pi_sub]
  have h25 : cos (2 * π / 5) = 2 * cos (π / 5) ^ 2 - 1 := by
    rw [show 2 * π / 5 = 2 * (π / 5) by ring, cos_two_mul]
  have h5 : (√5) ^ 2 = 5 := Real.sq_sqrt (by norm_num)
  rw [h35, h25, cos_pi_div_five]; nlinarith [h5]

/-- The torsion zero `(1/6, 1/4)`. -/
theorem sixth_quarter_zero : 2 * cos (2 * π / 6) + 2 * cos (2 * π / 4) - 1 = 0 := by
  rw [show 2 * π / 6 = π / 3 by ring, show 2 * π / 4 = π / 2 by ring, cos_pi_div_three,
    cos_pi_div_two]; norm_num

/-- The torsion zero `(1/3, 0)` of order three. -/
theorem order_three_zero : 2 * cos (2 * π / 3) + 2 * cos 0 - 1 = 0 := by
  have h := curve_slice 0
  rw [mul_zero, mul_zero, sin_zero] at h
  rw [h]; ring

/-- The curvature bracket of the level curve `2u + 2v = c`: for `0 < c < 4` and real `u`, `v`
with `u + v = c/2` (in particular `u = cos 2πy₁`, `v = cos 2πy₂` on the curve),
`(c/2)(1 - u v) ≥ (c/2)(1 - c²/16) > 0`. No bound `|u|, |v| ≤ 1` is needed. -/
theorem curvature_bracket_pos {c u v : ℝ} (hc0 : 0 < c) (hc4 : c < 4) (huv : u + v = c / 2) :
    c / 2 * (1 - c ^ 2 / 16) ≤ c / 2 * (1 - u * v) ∧ 0 < c / 2 * (1 - c ^ 2 / 16) := by
  have hamgm : u * v ≤ c ^ 2 / 16 := by
    have hv : v = c / 2 - u := by linarith
    subst hv
    nlinarith [sq_nonneg (u - c / 4)]
  constructor
  · exact mul_le_mul_of_nonneg_left (by linarith) (by linarith)
  · apply mul_pos (by linarith)
    nlinarith

/-- The witness `(a/N, 1/N) = (1/3, 1/N)` on the level-`N` lattice when `N = 3a`:
`|G| = 4 sin²(π/N) ≤ 4π²/N²`. -/
theorem curved_slice_witness_bound {N a : ℕ} (hN : 0 < N) (ha : N = 3 * a) :
    |2 * cos (2 * π * a / N) + 2 * cos (2 * π * 1 / N) - 1| = 4 * sin (π / N) ^ 2 ∧
      4 * sin (π / N) ^ 2 ≤ 4 * π ^ 2 / (N : ℝ) ^ 2 := by
  have hNr : (0 : ℝ) < N := by exact_mod_cast hN
  have haN : 2 * π * a / N = 2 * π / 3 := by
    rw [div_eq_div_iff hNr.ne' (by norm_num)]
    rw [ha]; push_cast; ring
  have h1 : 2 * π * 1 / N = 2 * π * (1 / N) := by ring
  refine ⟨?_, ?_⟩
  · rw [haN, h1, curve_slice, show π * (1 / (N : ℝ)) = π / N by ring,
      show -4 * sin (π / N) ^ 2 = -(4 * sin (π / N) ^ 2) by ring, abs_neg,
      abs_of_nonneg (by positivity)]
  · have h := sin_sq_le_sq (x := π / N)
    rw [div_pow] at h
    rw [mul_div_assoc]
    linarith

/-- The squared norm of the bulge row `(G², G H)` and its form on the torus,
where `G - H = -4 sin²(π v)`. -/
theorem bulge_row_norm_sq (G H : ℝ) :
    |G ^ 2| ^ 2 + |G * H| ^ 2 = G ^ 2 * (G ^ 2 + H ^ 2) ∧
      ∀ v : ℝ, G - H = -4 * sin (π * v) ^ 2 →
        |G ^ 2| ^ 2 + |G * H| ^ 2 = G ^ 2 * (G ^ 2 + (G + 4 * sin (π * v) ^ 2) ^ 2) := by
  have base : |G ^ 2| ^ 2 + |G * H| ^ 2 = G ^ 2 * (G ^ 2 + H ^ 2) := by
    rw [sq_abs, sq_abs]; ring
  refine ⟨base, fun v hv => ?_⟩
  rw [base, show H = G + 4 * sin (π * v) ^ 2 by linarith]

/-- Uniform comparison: for `K ≥ 0`,
`(|g| + K)/(1 + √2) ≤ √(g² + (g + K)²) ≤ 2(|g| + K)`. -/
theorem bulge_comparison (g : ℝ) {K : ℝ} (hK : 0 ≤ K) :
    1 / (1 + √2) * (|g| + K) ≤ √(g ^ 2 + (g + K) ^ 2) ∧
      √(g ^ 2 + (g + K) ^ 2) ≤ 2 * (|g| + K) := by
  have hA : 0 ≤ |g| + K := by positivity
  have h2 : (√2) ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  have h2' : 1 ≤ √2 := by
    rw [show (1 : ℝ) = √1 by simp]; exact Real.sqrt_le_sqrt (by norm_num)
  have hfive : (|g| + K) ^ 2 ≤ 5 * (g ^ 2 + (g + K) ^ 2) := by
    rcases le_or_gt 0 g with hg | hg
    · rw [abs_of_nonneg hg]; nlinarith
    · rw [abs_of_neg hg]; nlinarith [sq_nonneg (3 * g + 2 * K)]
  have hupper : g ^ 2 + (g + K) ^ 2 ≤ (2 * (|g| + K)) ^ 2 := by
    have : (g + K) ^ 2 ≤ (|g| + K) ^ 2 := by
      rw [sq_le_sq, abs_of_nonneg hA]
      exact (abs_add_le g K).trans (by rw [abs_of_nonneg hK])
    nlinarith [sq_abs g, abs_nonneg g]
  constructor
  · apply Real.le_sqrt_of_sq_le
    have hpos : 0 < 1 + √2 := by linarith
    rw [div_mul_eq_mul_div, one_mul, div_pow, div_le_iff₀ (by positivity)]
    have hsq : 5 ≤ (1 + √2) ^ 2 := by nlinarith
    calc (|g| + K) ^ 2 ≤ 5 * (g ^ 2 + (g + K) ^ 2) := hfive
      _ ≤ (g ^ 2 + (g + K) ^ 2) * (1 + √2) ^ 2 := by
        rw [mul_comm]; exact mul_le_mul_of_nonneg_left hsq (by positivity)
  · exact Real.sqrt_le_iff.mpr ⟨by positivity, hupper⟩

end InfoTop
