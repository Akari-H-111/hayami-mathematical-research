import Mathlib.LinearAlgebra.Matrix.PosDef
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
import Mathlib.Analysis.Complex.Order
import Mathlib.Analysis.Complex.Basic

/-!
# Green filling and Thomson–Dirichlet duality (finite dimension)

**Minimum-norm filling.** Let `A : Matrix m n ℂ` with `A Aᴴ` invertible, and `z : m → ℂ`.
The Green filler `c₀ = Aᴴ (A Aᴴ)⁻¹ z` solves `A c₀ = z`. Every solution `c` satisfies
`‖c‖² = ‖c₀‖² + ‖c - c₀‖²`, so `c₀` has the least norm, and
`‖c₀‖² = zᴴ (A Aᴴ)⁻¹ z`. In the paper, `A = ∂_y` and `A Aᴴ = Δ_y`, so
`Fill_y(z)² = ⟨z, Δ_y⁻¹ z⟩`.

**Schur / Dirichlet duality.** Let `L` be positive definite and `a` an index. Then
`(L⁻¹)_{aa}` is real and positive, and
`min {fᴴ L f : f(a) = 1} = 1 / (L⁻¹)_{aa}`, attained at `f₀ = L⁻¹ e_a / (L⁻¹)_{aa}`.

Here `‖v‖²` is written `sqNorm v = Σ_i ‖v i‖²`.
-/

namespace InfoTop

open Matrix
open scoped ComplexOrder

variable {m n : Type*} [Fintype m] [Fintype n]

/-- `‖v‖² = Σ_i |v_i|²`. -/
noncomputable def sqNorm (v : n → ℂ) : ℝ := ∑ i, ‖v i‖ ^ 2

theorem star_dotProduct_self (v : n → ℂ) : star v ⬝ᵥ v = (sqNorm v : ℂ) := by
  simp only [dotProduct, sqNorm, Pi.star_apply, Complex.star_def, Complex.ofReal_sum,
    Complex.conj_mul', Complex.ofReal_pow]

/-- Adjoint identity `⟨v, Aᴴ w⟩ = ⟨A v, w⟩`. -/
theorem star_dotProduct_conjTranspose_mulVec (A : Matrix m n ℂ) (v : n → ℂ) (w : m → ℂ) :
    star v ⬝ᵥ (Aᴴ *ᵥ w) = star (A *ᵥ v) ⬝ᵥ w := by
  rw [dotProduct_mulVec, star_mulVec]

/-- The Green filler `c₀ = Aᴴ (A Aᴴ)⁻¹ z`. -/
noncomputable def greenFiller [DecidableEq m] (A : Matrix m n ℂ) (z : m → ℂ) : n → ℂ :=
  Aᴴ *ᵥ ((A * Aᴴ)⁻¹ *ᵥ z)

variable [DecidableEq m]

theorem greenFiller_fills (A : Matrix m n ℂ) (hA : IsUnit (A * Aᴴ).det) (z : m → ℂ) :
    A *ᵥ greenFiller A z = z := by
  rw [greenFiller, mulVec_mulVec, mulVec_mulVec, mul_nonsing_inv _ hA, one_mulVec]

/-- The Green formula `‖c₀‖² = zᴴ (A Aᴴ)⁻¹ z`. -/
theorem greenFiller_sqNorm (A : Matrix m n ℂ) (hA : IsUnit (A * Aᴴ).det) (z : m → ℂ) :
    (sqNorm (greenFiller A z) : ℂ) = star z ⬝ᵥ ((A * Aᴴ)⁻¹ *ᵥ z) := by
  have hfill : A *ᵥ (Aᴴ *ᵥ ((A * Aᴴ)⁻¹ *ᵥ z)) = z := greenFiller_fills A hA z
  rw [← star_dotProduct_self]
  conv_lhs => rw [show greenFiller A z = Aᴴ *ᵥ ((A * Aᴴ)⁻¹ *ᵥ z) from rfl]
  rw [star_dotProduct_conjTranspose_mulVec, hfill]

/-- Pythagoras: every filler `c` satisfies `‖c‖² = ‖c₀‖² + ‖c - c₀‖²`. -/
theorem sqNorm_filler (A : Matrix m n ℂ) (hA : IsUnit (A * Aᴴ).det) (z : m → ℂ)
    (c : n → ℂ) (hc : A *ᵥ c = z) :
    sqNorm c = sqNorm (greenFiller A z) + sqNorm (c - greenFiller A z) := by
  set c₀ := greenFiller A z
  have hfill : A *ᵥ (Aᴴ *ᵥ ((A * Aᴴ)⁻¹ *ᵥ z)) = z := greenFiller_fills A hA z
  have horth : star (c - c₀) ⬝ᵥ c₀ = 0 := by
    rw [show c₀ = Aᴴ *ᵥ ((A * Aᴴ)⁻¹ *ᵥ z) from rfl, star_dotProduct_conjTranspose_mulVec,
      mulVec_sub, hc, hfill, sub_self, star_zero, zero_dotProduct]
  have horth' : star c₀ ⬝ᵥ (c - c₀) = 0 := by
    rw [star_dotProduct, horth, star_zero]
  apply Complex.ofReal_injective
  push_cast
  rw [← star_dotProduct_self, ← star_dotProduct_self, ← star_dotProduct_self]
  have hc' : c = c₀ + (c - c₀) := by abel
  conv_lhs => rw [hc']
  rw [star_add, add_dotProduct, dotProduct_add, dotProduct_add, horth, horth']
  ring

/-- The Green filler has the least norm among all fillers, and that least squared norm is
`zᴴ (A Aᴴ)⁻¹ z`. -/
theorem green_min_norm (A : Matrix m n ℂ) (hA : IsUnit (A * Aᴴ).det) (z : m → ℂ) :
    IsLeast {r : ℝ | ∃ c : n → ℂ, A *ᵥ c = z ∧ r = sqNorm c}
      (star z ⬝ᵥ ((A * Aᴴ)⁻¹ *ᵥ z)).re := by
  rw [← greenFiller_sqNorm A hA, Complex.ofReal_re]
  refine ⟨⟨greenFiller A z, greenFiller_fills A hA z, rfl⟩, ?_⟩
  rintro r ⟨c, hc, rfl⟩
  rw [sqNorm_filler A hA z c hc]
  exact le_add_of_nonneg_right (Finset.sum_nonneg fun i _ => by positivity)

/-! ## Schur / Dirichlet duality -/

variable [DecidableEq n]

/-- `(L⁻¹)_{aa}` is real and positive for positive definite `L`. -/
theorem inv_diag_pos {L : Matrix n n ℂ} (hL : L.PosDef) (a : n) :
    0 < (L⁻¹ a a).re ∧ (L⁻¹ a a).im = 0 := by
  have h := Complex.pos_iff.mp (hL.inv.diag_pos (i := a))
  exact ⟨h.1, h.2.symm⟩

/-- The Dirichlet minimiser `f₀ = L⁻¹ e_a / (L⁻¹)_{aa}`. -/
noncomputable def dirichletMin (L : Matrix n n ℂ) (a : n) : n → ℂ :=
  (L⁻¹ a a)⁻¹ • (L⁻¹ *ᵥ Pi.single a 1)

theorem dirichletMin_apply_self {L : Matrix n n ℂ} (hL : L.PosDef) (a : n) :
    dirichletMin L a a = 1 := by
  have hne : L⁻¹ a a ≠ 0 := fun h => by
    have := (inv_diag_pos hL a).1
    rw [h, Complex.zero_re] at this
    exact lt_irrefl 0 this
  simp [dirichletMin, mulVec_single, hne]

theorem mulVec_dirichletMin {L : Matrix n n ℂ} (hL : L.PosDef) (a : n) :
    L *ᵥ dirichletMin L a = (L⁻¹ a a)⁻¹ • Pi.single a 1 := by
  have hdet : IsUnit L.det := (Matrix.isUnit_iff_isUnit_det L).mp hL.isUnit
  rw [dirichletMin, mulVec_smul, mulVec_mulVec, mul_nonsing_inv _ hdet, one_mulVec]

/-- For every `f`, `fᴴ L f₀ = conj(f a) / (L⁻¹)_{aa}`. -/
theorem star_dotProduct_mulVec_dirichletMin {L : Matrix n n ℂ} (hL : L.PosDef) (a : n)
    (f : n → ℂ) : star f ⬝ᵥ (L *ᵥ dirichletMin L a) = (L⁻¹ a a)⁻¹ * star (f a) := by
  rw [mulVec_dirichletMin hL, dotProduct_smul, dotProduct_single, mul_one, smul_eq_mul,
    Pi.star_apply]

/-- The minimum value `f₀ᴴ L f₀ = 1 / (L⁻¹)_{aa}`. -/
theorem dirichletMin_value {L : Matrix n n ℂ} (hL : L.PosDef) (a : n) :
    star (dirichletMin L a) ⬝ᵥ (L *ᵥ dirichletMin L a) = (((L⁻¹ a a).re)⁻¹ : ℝ) := by
  rw [star_dotProduct_mulVec_dirichletMin hL, dirichletMin_apply_self hL, star_one, mul_one]
  have him := (inv_diag_pos hL a).2
  conv_lhs => rw [show L⁻¹ a a = ((L⁻¹ a a).re : ℂ) from Complex.ext rfl (by simp [him])]
  push_cast
  rfl

/-- Lower bound: `fᴴ L f ≥ 1 / (L⁻¹)_{aa}` whenever `f(a) = 1`. -/
theorem dirichlet_lower_bound {L : Matrix n n ℂ} (hL : L.PosDef) (a : n) (f : n → ℂ)
    (hf : f a = 1) : ((L⁻¹ a a).re)⁻¹ ≤ (star f ⬝ᵥ (L *ᵥ f)).re := by
  set f₀ := dirichletMin L a
  set γ : ℝ := (L⁻¹ a a).re
  have him := (inv_diag_pos hL a).2
  have hγ : L⁻¹ a a = (γ : ℂ) := Complex.ext rfl (by simp [him, γ])
  have h1 : star f ⬝ᵥ (L *ᵥ f₀) = ((γ⁻¹ : ℝ) : ℂ) := by
    rw [star_dotProduct_mulVec_dirichletMin hL, hf, star_one, mul_one, hγ]
    push_cast
    rfl
  have h2 : star f₀ ⬝ᵥ (L *ᵥ f) = ((γ⁻¹ : ℝ) : ℂ) := by
    have hH : Lᴴ = L := hL.isHermitian
    calc star f₀ ⬝ᵥ (L *ᵥ f) = star f₀ ⬝ᵥ (Lᴴ *ᵥ f) := by rw [hH]
      _ = star (L *ᵥ f₀) ⬝ᵥ f := star_dotProduct_conjTranspose_mulVec L f₀ f
      _ = star (star f ⬝ᵥ (L *ᵥ f₀)) := star_dotProduct _ _
      _ = ((γ⁻¹ : ℝ) : ℂ) := by rw [h1, Complex.star_def, Complex.conj_ofReal]
  have h3 : star f₀ ⬝ᵥ (L *ᵥ f₀) = ((γ⁻¹ : ℝ) : ℂ) := dirichletMin_value hL a
  have hexp : star (f - f₀) ⬝ᵥ (L *ᵥ (f - f₀))
      = star f ⬝ᵥ (L *ᵥ f) - ((γ⁻¹ : ℝ) : ℂ) := by
    rw [mulVec_sub, star_sub, sub_dotProduct, dotProduct_sub, dotProduct_sub, h1, h2, h3]
    ring
  have hnn : 0 ≤ star (f - f₀) ⬝ᵥ (L *ᵥ (f - f₀)) :=
    hL.posSemidef.dotProduct_mulVec_nonneg (f - f₀)
  rw [hexp] at hnn
  have := (Complex.nonneg_iff.mp hnn).1
  rw [Complex.sub_re, Complex.ofReal_re] at this
  linarith

/-- Thomson–Dirichlet duality: `min {fᴴ L f : f(a) = 1} = 1 / (L⁻¹)_{aa}`. -/
theorem dirichlet_duality {L : Matrix n n ℂ} (hL : L.PosDef) (a : n) :
    IsLeast {r : ℝ | ∃ f : n → ℂ, f a = 1 ∧ r = (star f ⬝ᵥ (L *ᵥ f)).re}
      (1 / (L⁻¹ a a).re) := by
  rw [one_div]
  refine ⟨⟨dirichletMin L a, dirichletMin_apply_self hL a, ?_⟩, ?_⟩
  · rw [dirichletMin_value hL a, Complex.ofReal_re]
  · rintro r ⟨f, hf, rfl⟩
    exact dirichlet_lower_bound hL a f hf

end InfoTop
