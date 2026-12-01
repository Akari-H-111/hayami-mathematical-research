import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Chebyshev.Basic
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Algebra.BigOperators.Field

/-!
# The wedge row: holonomy, filling cost and Chebyshev form

The wedge `R_d` has one vertex and `d` loops. At the character `qx` the loop `j` has
holonomy `z_{q,j} = exp(2πi q x_j)`, and the degree-one boundary is the row
`∂_{q,x} c = Σ_j (z_{q,j} - 1) c_j`. Put `b_q(x)^2 = Σ_j |z_{q,j} - 1|^2`.

* `normSq_exp_sub_one`: `|exp(iθ) - 1|^2 = 2 - 2 cos θ`.
* `row_filling`, `wedge_filling`: the least squared norm of a filler of `1` is `1 / b_q(x)^2`,
  so `Fill_{q,x}(1) = 1 / b_q(x)`. The minimiser is `c_j = conj(z_{q,j} - 1) / b_q(x)^2`.
* `bSq_eq_chebyshev`: `b_q(x)^2 = 2d - 2 Σ_j T_q(cos 2πx_j)`.
* `bSq_signed_perm`, `bSq_add_int`: `b_q` is invariant under the hyperoctahedral group `B_d`
  (signed permutations of coordinates) and under integer translations.
-/

namespace InfoTop

open Complex Finset

/-- Holonomy of loop `j` of the wedge at the character `q x`: `exp(2πi q x_j)`. -/
noncomputable def holonomy {d : ℕ} (x : Fin d → ℝ) (q : ℕ) (j : Fin d) : ℂ :=
  Complex.exp (((2 * Real.pi * q * x j : ℝ) : ℂ) * Complex.I)

/-- The wedge boundary row `∂_{q,x} c = Σ_j (z_{q,j} - 1) c_j`. -/
noncomputable def wedgeBoundary {d : ℕ} (x : Fin d → ℝ) (q : ℕ) (c : Fin d → ℂ) : ℂ :=
  ∑ j, (holonomy x q j - 1) * c j

/-- `b_q(x)^2 = Σ_j |z_{q,j} - 1|^2`. -/
noncomputable def bSq {d : ℕ} (x : Fin d → ℝ) (q : ℕ) : ℝ :=
  ∑ j, ‖holonomy x q j - 1‖ ^ 2

theorem normSq_exp_sub_one (θ : ℝ) :
    Complex.normSq (Complex.exp ((θ : ℂ) * Complex.I) - 1) = 2 - 2 * Real.cos θ := by
  rw [Complex.normSq_apply]
  simp only [Complex.sub_re, Complex.sub_im, Complex.exp_ofReal_mul_I_re,
    Complex.exp_ofReal_mul_I_im, Complex.one_re, Complex.one_im]
  linear_combination Real.sin_sq_add_cos_sq θ

theorem norm_sq_holonomy_sub_one {d : ℕ} (x : Fin d → ℝ) (q : ℕ) (j : Fin d) :
    ‖holonomy x q j - 1‖ ^ 2 = 2 - 2 * Real.cos (2 * Real.pi * q * x j) := by
  rw [← Complex.normSq_eq_norm_sq, holonomy, normSq_exp_sub_one]

theorem bSq_eq_sum_cos {d : ℕ} (x : Fin d → ℝ) (q : ℕ) :
    bSq x q = ∑ j, (2 - 2 * Real.cos (2 * Real.pi * q * x j)) := by
  simp only [bSq, norm_sq_holonomy_sub_one]

/-- `b_q(x)^2 = 2d - 2 Σ_j T_q(cos 2πx_j)`. -/
theorem bSq_eq_chebyshev {d : ℕ} (x : Fin d → ℝ) (q : ℕ) :
    bSq x q = 2 * d - 2 * ∑ j, (Polynomial.Chebyshev.T ℝ (q : ℤ)).eval
      (Real.cos (2 * Real.pi * x j)) := by
  rw [bSq_eq_sum_cos, Finset.sum_sub_distrib, ← Finset.mul_sum]
  simp only [Polynomial.Chebyshev.T_real_cos, Finset.sum_const, Finset.card_univ,
    Fintype.card_fin, nsmul_eq_mul, Int.cast_natCast]
  congr 1
  · ring
  · congr 1
    refine Finset.sum_congr rfl fun j _ => ?_
    congr 1
    ring

/-- Minimum-norm filling for a single complex row `c ↦ Σ_j u_j c_j`: the least squared
norm of a filler of `1` is `1 / Σ_j |u_j|^2`. -/
theorem row_filling {ι : Type*} [Fintype ι] (u : ι → ℂ) (hu : ∑ j, ‖u j‖ ^ 2 ≠ 0) :
    IsLeast {r : ℝ | ∃ c : ι → ℂ, ∑ j, u j * c j = 1 ∧ r = ∑ j, ‖c j‖ ^ 2}
      (1 / ∑ j, ‖u j‖ ^ 2) := by
  set s := ∑ j, ‖u j‖ ^ 2 with hs
  have spos : 0 < s := lt_of_le_of_ne (Finset.sum_nonneg fun j _ => by positivity) (Ne.symm hu)
  constructor
  · refine ⟨fun j => (starRingEnd ℂ) (u j) / (s : ℂ), ?_, ?_⟩
    · have h : ∀ j, u j * ((starRingEnd ℂ) (u j) / (s : ℂ)) = ((‖u j‖ ^ 2 : ℝ) : ℂ) / s := by
        intro j
        rw [mul_div_assoc', Complex.mul_conj, Complex.normSq_eq_norm_sq]
      simp only [h, ← Finset.sum_div]
      rw [← Complex.ofReal_sum, ← hs]
      exact div_self (by exact_mod_cast spos.ne')
    · have h : ∀ j, ‖(starRingEnd ℂ) (u j) / (s : ℂ)‖ ^ 2 = ‖u j‖ ^ 2 / s ^ 2 := by
        intro j
        rw [norm_div, Complex.norm_conj, Complex.norm_real, Real.norm_of_nonneg spos.le, div_pow]
      simp only [h]
      rw [← Finset.sum_div, ← hs, sq, div_mul_eq_div_div, div_self spos.ne']
  · rintro r ⟨c, hc, rfl⟩
    have h1 : (1 : ℝ) ≤ ∑ j, ‖u j‖ * ‖c j‖ := by
      calc (1 : ℝ) = ‖∑ j, u j * c j‖ := by rw [hc, norm_one]
        _ ≤ ∑ j, ‖u j * c j‖ := norm_sum_le _ _
        _ = ∑ j, ‖u j‖ * ‖c j‖ := by simp only [norm_mul]
    have h2 := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ (fun j => ‖u j‖) (fun j => ‖c j‖)
    have h3 : (1 : ℝ) ≤ s * ∑ j, ‖c j‖ ^ 2 := by nlinarith
    rw [div_le_iff₀ spos]
    linarith

/-- The wedge filling formula: `Fill_{q,x}(1)^2 = 1 / b_q(x)^2` whenever `b_q(x) ≠ 0`. -/
theorem wedge_filling {d : ℕ} (x : Fin d → ℝ) (q : ℕ) (hb : bSq x q ≠ 0) :
    IsLeast {r : ℝ | ∃ c : Fin d → ℂ, wedgeBoundary x q c = 1 ∧ r = ∑ j, ‖c j‖ ^ 2}
      (1 / bSq x q) :=
  row_filling (fun j => holonomy x q j - 1) hb

/-- `B_d` invariance: signed permutations of the coordinates do not change `b_q`. -/
theorem bSq_signed_perm {d : ℕ} (x : Fin d → ℝ) (q : ℕ) (σ : Equiv.Perm (Fin d))
    (ε : Fin d → ℤˣ) : bSq (fun j => ((ε j : ℤ) : ℝ) * x (σ j)) q = bSq x q := by
  rw [bSq_eq_sum_cos, bSq_eq_sum_cos]
  have h : ∀ j, Real.cos (2 * Real.pi * q * (((ε j : ℤ) : ℝ) * x (σ j)))
      = Real.cos (2 * Real.pi * q * x (σ j)) := by
    intro j
    rcases Int.units_eq_one_or (ε j) with h | h
    · simp [h]
    · rw [h, show 2 * Real.pi * q * ((((-1 : ℤˣ) : ℤ) : ℝ) * x (σ j)) =
          -(2 * Real.pi * q * x (σ j)) by push_cast; ring, Real.cos_neg]
  simp only [h]
  exact Equiv.sum_comp σ (fun j => 2 - 2 * Real.cos (2 * Real.pi * q * x j))

/-- Integer translations of `x` do not change `b_q`, so `b_q` is a function on the torus. -/
theorem bSq_add_int {d : ℕ} (x : Fin d → ℝ) (q : ℕ) (n : Fin d → ℤ) :
    bSq (fun j => x j + n j) q = bSq x q := by
  rw [bSq_eq_sum_cos, bSq_eq_sum_cos]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [show 2 * Real.pi * q * (x j + n j) = 2 * Real.pi * q * x j + ((q * n j : ℤ) : ℝ) * (2 * Real.pi)
    by push_cast; ring, Real.cos_add_int_mul_two_pi]

end InfoTop
