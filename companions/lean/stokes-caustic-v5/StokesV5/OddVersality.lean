import Mathlib.Algebra.Polynomial.Coeff
import Mathlib.Algebra.Ring.GeomSum
import Mathlib.Analysis.Calculus.Deriv.Add
import Mathlib.Analysis.Calculus.Deriv.Comp
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

namespace StokesV5

noncomputable section

def oddSecond (H : ℝ → ℝ → ℝ) (x y : ℝ) : ℝ :=
  x * y ^ 2 + y ^ 4 + y ^ 5 * H x (y ^ 2)

theorem oddSecond_hasDerivAt_y {H : ℝ → ℝ → ℝ} {x y Hv : ℝ}
    (hH : HasDerivAt (H x) Hv (y ^ 2)) :
    HasDerivAt (oddSecond H x)
      (y * (2 * x + 4 * y ^ 2 + y ^ 3 * (5 * H x (y ^ 2) + 2 * y ^ 2 * Hv))) y := by
  have hy := hasDerivAt_id y
  have hHy := hH.comp (h := fun t : ℝ => t ^ 2) y (hy.fun_pow 2)
  convert (((hy.pow 2).const_mul x).add (hy.pow 4)).add ((hy.pow 5).mul hHy) using 1 <;>
    first | rfl | (norm_num [id_eq]; ring)

theorem oddSecond_hasDerivAt_x {H : ℝ → ℝ → ℝ} {x y Hx : ℝ}
    (hH : HasDerivAt (fun p => H p (y ^ 2)) Hx x) :
    HasDerivAt (fun p => oddSecond H p y) (y ^ 2 * (1 + y ^ 3 * Hx)) x := by
  have hx := hasDerivAt_id x
  convert ((hx.mul_const (y ^ 2)).add_const (y ^ 4)).add (hH.const_mul (y ^ 5))
    using 1 <;> first | rfl | ring

def oddCriticalX (y : ℝ) : ℝ := -2 * y ^ 2 - (5 / 2) * y ^ 3

def oddCriticalZ (y : ℝ) : ℝ := -y ^ 4 - (3 / 2) * y ^ 5

theorem oddCritical_base_derivative (x y : ℝ) :
    HasDerivAt (oddSecond (fun _ _ => 1) x) (2 * y * (x - oddCriticalX y)) y := by
  convert oddSecond_hasDerivAt_y (H := fun _ _ => 1) (x := x) (y := y)
    (hasDerivAt_const (y ^ 2) (1 : ℝ)) using 1
  unfold oddCriticalX
  ring

theorem oddCritical_base_value (y : ℝ) :
    oddSecond (fun _ _ => 1) (oddCriticalX y) y = oddCriticalZ y := by
  unfold oddSecond oddCriticalX oddCriticalZ
  ring

theorem oddCritical_trace_generators (y : ℝ) :
    y ^ 4 = -3 * oddCriticalX y * y ^ 2 + 5 * oddCriticalZ y ∧
    y ^ 5 = 2 * oddCriticalX y * y ^ 2 - 4 * oddCriticalZ y := by
  unfold oddCriticalX oddCriticalZ
  constructor <;> ring

theorem oddCritical_perturbed_value {x y H Hv : ℝ}
    (h : 2 * x + 4 * y ^ 2 + y ^ 3 * (5 * H + 2 * y ^ 2 * Hv) = 0) :
    x * y ^ 2 + y ^ 4 + y ^ 5 * H = -y ^ 4 - (3 / 2) * y ^ 5 * H - y ^ 7 * Hv := by
  linear_combination (y ^ 2 / 2) * h

theorem oddCritical_ratio_identity (y H Hx Hv : ℝ) :
    let tSq := y ^ 2 * (1 + y / 4 * (5 * H + 2 * y ^ 2 * Hv))
    let U := 1 + y ^ 3 * Hx
    (-y ^ 2 - (3 / 2) * y ^ 3 * H - y ^ 5 * Hv) + tSq * U =
      y ^ 3 * (-(1 / 4) * H - (1 / 2) * y ^ 2 * Hv + tSq * Hx) := by
  dsimp
  ring

theorem oddPower_pivot {R : Type*} [CommRing R] (u y : R) (k : ℕ) :
    let x := -2 * u
    let m : R := 2 * k + 1
    let h := x * y ^ 2 + y ^ 4 + y ^ (2 * k + 1)
    let hy := 2 * x * y + 4 * y ^ 3 + m * y ^ (2 * k)
    let Q := ∑ i ∈ Finset.range k, (y ^ 2) ^ i * u ^ (k - 1 - i)
    16 * h = 8 * x * y ^ 2 + (4 * y + (4 - m) * Q) * hy +
      4 * (4 - m) * u ^ k * y - (4 - m) * m * y ^ (2 * k) * Q := by
  dsimp only
  rw [pow_succ y (2 * k), pow_mul y 2 k]
  linear_combination -4 * (4 - (2 * (k : R) + 1)) * y * geom_sum₂_mul (y ^ 2) u k

open Polynomial

theorem oddCritical_target_trace_factor (A₀ : ℝ) (A₁ A₂ B₁ : ℝ[X]) :
    let Y : ℝ[X] := X
    let xC := -(2 * Y ^ 2) - C (5 / 2) * Y ^ 3
    let zC := -(Y ^ 4) - C (3 / 2) * Y ^ 5
    ∃ Q : ℝ[X], zC * B₁ - Y ^ 2 * (C A₀ + xC * A₁ + zC * A₂) =
      -(C A₀ * Y ^ 2) + Y ^ 4 * Q := by
  dsimp
  refine ⟨-(1 + C (3 / 2) * X) * B₁ + (2 + C (5 / 2) * X) * A₁ +
    (X ^ 2 + C (3 / 2) * X ^ 3) * A₂, ?_⟩
  ring

theorem oddCritical_trace_jet (a b c : ℝ) (Q : ℝ[X]) :
    let P := C a * X + C b * X ^ 3 + C c * X ^ 2 + X ^ 4 * Q
    P.coeff 1 = a ∧ P.coeff 3 = b := by
  constructor <;>
    norm_num [coeff_add, coeff_X_pow_mul', coeff_C_mul, coeff_X_pow, coeff_X]

theorem oddCritical_restricted_trace_jet (Q : ℝ[X]) :
    ((X ^ 5 : ℝ[X]) * Q).coeff 1 = 0 ∧ ((X ^ 5 : ℝ[X]) * Q).coeff 3 = 0 := by
  constructor <;> norm_num [coeff_X_pow_mul']

end

end StokesV5
