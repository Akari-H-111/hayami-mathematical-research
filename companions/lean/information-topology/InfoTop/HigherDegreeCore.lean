import InfoTop.WedgeRow
import Mathlib.Analysis.Normed.Operator.Basic
import Mathlib.Analysis.Real.Sqrt
import Mathlib.LinearAlgebra.CliffordAlgebra.Contraction
import Mathlib.LinearAlgebra.ExteriorAlgebra.Basic
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.LinearAlgebra.Matrix.Notation
import Mathlib.LinearAlgebra.Matrix.ConjTranspose

/-!
# Higher-degree core: chain-homotopy comparison, Koszul identity, Heisenberg Gram matrix

**Chain-homotopy comparison (pointwise, one character).** Take two normed chain complexes
`C₂ → C₁ → C₀` and `D₂ → D₁ → D₀`, chain maps `f`, `g` and a homotopy `H` with
`g₁ f₁ - id = ∂₂ H₁ + H₀ ∂₁`. If `z = ∂₂ w` and `∂'₂ b = f₁ z`, then `b' = g₂ b - H₁ z`
fills `z`, and `‖b'‖ ≤ (‖g₂‖ ‖f₁‖ M' + ‖H₁‖) ‖z‖` when `‖b‖ ≤ M' ‖f₁ z‖`.
So a filling constant `M'` for `D` gives the filling constant `‖g₂‖ ‖f₁‖ M' + ‖H₁‖` for `C`.

**Koszul identity.** In the exterior algebra, `ι_φ(u ∧ ω) + u ∧ ι_φ(ω) = φ(u) ω`.
For `φ = ⟨u, ·⟩` and `u_j = z_j - 1` this is `b_1(x)^2 ω`.

**Heisenberg Gram matrix (Opus A).** For the boundary `∂₂` of the Heisenberg presentation
complex, with rows `(1-v, u-1, -1)`, `(0, 0, u-1)`, `(0, 0, v-1)`, the Gram matrix
`G = ∂₂ ∂₂ᴴ` has trace `1 + 2s²`, sum of `2×2` principal minors `s⁴`, determinant `0`, and
`det(λ - G) = λ (λ - λ₊)(λ - λ₋)` with `λ₊ λ₋ = s⁴`. Here `s² = |1-u|² + |1-v|²`.
-/

namespace InfoTop

open Matrix

/-! ## Chain-homotopy comparison -/

section ChainHomotopy

variable {𝕜 : Type*} [NontriviallyNormedField 𝕜]
  {C₂ C₁ C₀ D₂ D₁ : Type*}
  [NormedAddCommGroup C₂] [NormedSpace 𝕜 C₂] [NormedAddCommGroup C₁] [NormedSpace 𝕜 C₁]
  [NormedAddCommGroup C₀] [NormedSpace 𝕜 C₀]
  [NormedAddCommGroup D₂] [NormedSpace 𝕜 D₂] [NormedAddCommGroup D₁] [NormedSpace 𝕜 D₁]

/-- `M` is a filling constant for `∂`: every boundary `z` has a filler of norm `≤ M ‖z‖`. -/
def FillsWith (bd : C₂ →L[𝕜] C₁) (M : ℝ) : Prop :=
  ∀ z ∈ LinearMap.range (bd : C₂ →ₗ[𝕜] C₁), ∃ b, bd b = z ∧ ‖b‖ ≤ M * ‖z‖

/-- The algebraic step: `∂₂ (g₂ b - H₁ z) = z` for a cycle `z` with `∂'₂ b = f₁ z`. -/
theorem homotopy_filler_boundary (bd₂ : C₂ →L[𝕜] C₁) (bd₁ : C₁ →L[𝕜] C₀)
    (bd₂' : D₂ →L[𝕜] D₁) (f₁ : C₁ →L[𝕜] D₁) (g₁ : D₁ →L[𝕜] C₁) (g₂ : D₂ →L[𝕜] C₂)
    (H₁ : C₁ →L[𝕜] C₂) (H₀ : C₀ →L[𝕜] C₁)
    (hg : ∀ b, g₁ (bd₂' b) = bd₂ (g₂ b))
    (hH : ∀ c, g₁ (f₁ c) - c = bd₂ (H₁ c) + H₀ (bd₁ c))
    {z : C₁} (hz : bd₁ z = 0) {b : D₂} (hb : bd₂' b = f₁ z) :
    bd₂ (g₂ b - H₁ z) = z := by
  have h := hH z
  rw [hz, map_zero, add_zero, ← hb, hg] at h
  rw [map_sub, sub_eq_iff_eq_add]
  exact (sub_eq_iff_eq_add.mp h).trans (add_comm _ _)

/-- The norm step: `‖g₂ b - H₁ z‖ ≤ (‖g₂‖ ‖f₁‖ M' + ‖H₁‖) ‖z‖` when `‖b‖ ≤ M' ‖f₁ z‖`. -/
theorem homotopy_filler_norm_le (f₁ : C₁ →L[𝕜] D₁) (g₂ : D₂ →L[𝕜] C₂) (H₁ : C₁ →L[𝕜] C₂)
    {M' : ℝ} (hM' : 0 ≤ M') {z : C₁} {b : D₂} (hb : ‖b‖ ≤ M' * ‖f₁ z‖) :
    ‖g₂ b - H₁ z‖ ≤ (‖g₂‖ * ‖f₁‖ * M' + ‖H₁‖) * ‖z‖ := by
  have h1 : ‖g₂ b‖ ≤ ‖g₂‖ * (M' * (‖f₁‖ * ‖z‖)) :=
    (g₂.le_opNorm b).trans (mul_le_mul_of_nonneg_left
      (hb.trans (mul_le_mul_of_nonneg_left (f₁.le_opNorm z) hM')) (norm_nonneg _))
  have h2 : ‖H₁ z‖ ≤ ‖H₁‖ * ‖z‖ := H₁.le_opNorm z
  calc ‖g₂ b - H₁ z‖ ≤ ‖g₂ b‖ + ‖H₁ z‖ := norm_sub_le _ _
    _ ≤ ‖g₂‖ * (M' * (‖f₁‖ * ‖z‖)) + ‖H₁‖ * ‖z‖ := add_le_add h1 h2
    _ = (‖g₂‖ * ‖f₁‖ * M' + ‖H₁‖) * ‖z‖ := by ring

/-- Transfer of filling constants along a chain homotopy equivalence (one direction). -/
theorem fillsWith_of_homotopy (bd₂ : C₂ →L[𝕜] C₁) (bd₁ : C₁ →L[𝕜] C₀)
    (bd₂' : D₂ →L[𝕜] D₁) (f₁ : C₁ →L[𝕜] D₁) (f₂ : C₂ →L[𝕜] D₂) (g₁ : D₁ →L[𝕜] C₁)
    (g₂ : D₂ →L[𝕜] C₂) (H₁ : C₁ →L[𝕜] C₂) (H₀ : C₀ →L[𝕜] C₁)
    (hcomplex : ∀ w, bd₁ (bd₂ w) = 0)
    (hf : ∀ w, f₁ (bd₂ w) = bd₂' (f₂ w))
    (hg : ∀ b, g₁ (bd₂' b) = bd₂ (g₂ b))
    (hH : ∀ c, g₁ (f₁ c) - c = bd₂ (H₁ c) + H₀ (bd₁ c))
    {M' : ℝ} (hM' : 0 ≤ M') (hfill : FillsWith bd₂' M') :
    FillsWith bd₂ (‖g₂‖ * ‖f₁‖ * M' + ‖H₁‖) := by
  rintro z ⟨w, rfl⟩
  obtain ⟨b, hb, hbn⟩ := hfill (f₁ (bd₂ w)) ⟨f₂ w, (hf w).symm⟩
  exact ⟨g₂ b - H₁ (bd₂ w),
    homotopy_filler_boundary bd₂ bd₁ bd₂' f₁ g₁ g₂ H₁ H₀ hg hH (hcomplex w) hb,
    homotopy_filler_norm_le f₁ g₂ H₁ hM' hbn⟩

end ChainHomotopy

/-! ## Koszul identity -/

/-- The anticommutator of wedge with `u` and contraction by `φ` is `φ(u)` times the identity. -/
theorem koszul_anticommutator {R M : Type*} [CommRing R] [AddCommGroup M] [Module R M]
    (φ : Module.Dual R M) (u : M) (ω : ExteriorAlgebra R M) :
    CliffordAlgebra.contractLeft φ (ExteriorAlgebra.ι R u * ω)
      + ExteriorAlgebra.ι R u * CliffordAlgebra.contractLeft φ ω = φ u • ω := by
  rw [ExteriorAlgebra.ι, CliffordAlgebra.contractLeft_ι_mul, sub_add_cancel]

/-- The Hermitian pairing `v ↦ Σ_j conj(u_j) v_j` as a `ℂ`-linear functional. -/
noncomputable def conjPairing {ι : Type*} [Fintype ι] (u : ι → ℂ) : Module.Dual ℂ (ι → ℂ) where
  toFun v := ∑ j, (starRingEnd ℂ) (u j) * v j
  map_add' v w := by simp only [Pi.add_apply, mul_add, Finset.sum_add_distrib]
  map_smul' a v := by
    simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply, Finset.mul_sum]
    exact Finset.sum_congr rfl fun j _ => by ring

theorem conjPairing_self {ι : Type*} [Fintype ι] (u : ι → ℂ) :
    conjPairing u u = ((∑ j, ‖u j‖ ^ 2 : ℝ) : ℂ) := by
  simp only [conjPairing, LinearMap.coe_mk, AddHom.coe_mk, Complex.ofReal_sum]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [mul_comm, Complex.mul_conj, Complex.normSq_eq_norm_sq]

/-- Koszul identity on the torus: with `u_j = exp(2πi x_j) - 1`,
`ι_u(u ∧ ω) + u ∧ ι_u(ω) = b_1(x)^2 ω`. -/
theorem koszul_torus {d : ℕ} (x : Fin d → ℝ) (ω : ExteriorAlgebra ℂ (Fin d → ℂ)) :
    CliffordAlgebra.contractLeft (conjPairing fun j => holonomy x 1 j - 1)
        (ExteriorAlgebra.ι ℂ (fun j => holonomy x 1 j - 1) * ω)
      + ExteriorAlgebra.ι ℂ (fun j => holonomy x 1 j - 1)
        * CliffordAlgebra.contractLeft (conjPairing fun j => holonomy x 1 j - 1) ω
      = ((bSq x 1 : ℝ) : ℂ) • ω := by
  rw [koszul_anticommutator, conjPairing_self, bSq]

/-! ## Heisenberg Gram matrix -/

/-- The degree-two boundary of the Heisenberg presentation complex at `(u, v)`. -/
def heisD2 (u v : ℂ) : Matrix (Fin 3) (Fin 3) ℂ :=
  !![1 - v, u - 1, -1; 0, 0, u - 1; 0, 0, v - 1]

/-- The Gram matrix `G = ∂₂ ∂₂ᴴ`. -/
def heisGram (u v : ℂ) : Matrix (Fin 3) (Fin 3) ℂ :=
  heisD2 u v * (heisD2 u v)ᴴ

/-- `s² = |1-u|² + |1-v|²`. -/
noncomputable def heisS2 (u v : ℂ) : ℝ :=
  Complex.normSq (1 - u) + Complex.normSq (1 - v)

theorem heisGram_trace (u v : ℂ) :
    (heisGram u v).trace = 1 + 2 * (heisS2 u v : ℂ) := by
  simp only [heisGram, heisD2, heisS2, Matrix.trace, Matrix.diag, Matrix.mul_apply,
    Matrix.conjTranspose_apply, Fin.sum_univ_three, Complex.ext_iff, Complex.normSq_apply]
  simp
  constructor <;> ring

theorem heisGram_minor_sum (u v : ℂ) :
    let G := heisGram u v
    G 0 0 * G 1 1 - G 0 1 * G 1 0 + (G 0 0 * G 2 2 - G 0 2 * G 2 0)
      + (G 1 1 * G 2 2 - G 1 2 * G 2 1) = ((heisS2 u v ^ 2 : ℝ) : ℂ) := by
  dsimp only
  rw [Complex.ext_iff, Complex.ofReal_re, Complex.ofReal_im]
  simp only [heisGram, heisD2, heisS2, Matrix.mul_apply, Matrix.conjTranspose_apply,
    Fin.sum_univ_three, Complex.normSq_apply]
  simp
  constructor <;> ring

theorem heisD2_det (u v : ℂ) : (heisD2 u v).det = 0 := by
  simp [heisD2, Matrix.det_fin_three]

theorem heisGram_det (u v : ℂ) : (heisGram u v).det = 0 := by
  rw [heisGram, Matrix.det_mul, heisD2_det, zero_mul]

/-- Characteristic determinant of a `3×3` matrix in terms of trace, minor sum and determinant. -/
theorem charDet_fin_three {R : Type*} [CommRing R] (A : Matrix (Fin 3) (Fin 3) R) (t : R) :
    (t • (1 : Matrix (Fin 3) (Fin 3) R) - A).det
      = t ^ 3 - A.trace * t ^ 2
        + (A 0 0 * A 1 1 - A 0 1 * A 1 0 + (A 0 0 * A 2 2 - A 0 2 * A 2 0)
          + (A 1 1 * A 2 2 - A 1 2 * A 2 1)) * t - A.det := by
  simp only [Matrix.det_fin_three, Matrix.trace, Matrix.diag, Fin.sum_univ_three,
    Matrix.sub_apply, Matrix.smul_apply, Matrix.one_apply]
  simp
  ring

theorem heisGram_charDet (u v : ℂ) (t : ℂ) :
    (t • (1 : Matrix (Fin 3) (Fin 3) ℂ) - heisGram u v).det
      = t * (t ^ 2 - (1 + 2 * (heisS2 u v : ℂ)) * t + (heisS2 u v : ℂ) ^ 2) := by
  rw [charDet_fin_three, heisGram_trace, heisGram_det]
  have h := heisGram_minor_sum u v
  simp only at h
  rw [h]
  push_cast
  ring

/-- `λ₊ = ((1 + 2s²) + √(1 + 4s²)) / 2`. -/
noncomputable def lamPlus (s2 : ℝ) : ℝ := ((1 + 2 * s2) + Real.sqrt (1 + 4 * s2)) / 2

/-- `λ₋ = ((1 + 2s²) - √(1 + 4s²)) / 2`. -/
noncomputable def lamMinus (s2 : ℝ) : ℝ := ((1 + 2 * s2) - Real.sqrt (1 + 4 * s2)) / 2

theorem lam_sum (s2 : ℝ) : lamPlus s2 + lamMinus s2 = 1 + 2 * s2 := by
  simp only [lamPlus, lamMinus]
  ring

theorem lam_prod {s2 : ℝ} (hs : 0 ≤ s2) : lamPlus s2 * lamMinus s2 = s2 ^ 2 := by
  have h := Real.sq_sqrt (show (0 : ℝ) ≤ 1 + 4 * s2 by linarith)
  simp only [lamPlus, lamMinus]
  linear_combination (-1 / 4 : ℝ) * h

theorem lamPlus_pos {s2 : ℝ} (hs : 0 ≤ s2) : 0 < lamPlus s2 := by
  have := Real.sqrt_nonneg (1 + 4 * s2)
  simp only [lamPlus]
  linarith

/-- The algebraic factorization `λ₋ = s⁴ / λ₊`. -/
theorem lamMinus_eq {s2 : ℝ} (hs : 0 ≤ s2) : lamMinus s2 = s2 ^ 2 / lamPlus s2 := by
  rw [eq_div_iff (lamPlus_pos hs).ne', mul_comm, lam_prod hs]

/-- The characteristic determinant of the Heisenberg Gram matrix vanishes exactly at
`0`, `λ₊` and `λ₋`. -/
theorem heisGram_charDet_eq_zero_iff (u v : ℂ) (t : ℂ) :
    (t • (1 : Matrix (Fin 3) (Fin 3) ℂ) - heisGram u v).det = 0 ↔
      t = 0 ∨ t = (lamPlus (heisS2 u v) : ℂ) ∨ t = (lamMinus (heisS2 u v) : ℂ) := by
  have hs : 0 ≤ heisS2 u v := add_nonneg (Complex.normSq_nonneg _) (Complex.normSq_nonneg _)
  have hfac : t ^ 2 - (1 + 2 * (heisS2 u v : ℂ)) * t + (heisS2 u v : ℂ) ^ 2
      = (t - lamPlus (heisS2 u v)) * (t - lamMinus (heisS2 u v)) := by
    have h1 := congrArg (fun r : ℝ => (r : ℂ)) (lam_sum (heisS2 u v))
    have h2 := congrArg (fun r : ℝ => (r : ℂ)) (lam_prod hs)
    push_cast at h1 h2
    linear_combination t * h1 - h2
  rw [heisGram_charDet, hfac, mul_eq_zero, mul_eq_zero, sub_eq_zero, sub_eq_zero]

/-- On the unit torus, `s² ≤ 8`. -/
theorem heisS2_le_eight {u v : ℂ} (hu : ‖u‖ = 1) (hv : ‖v‖ = 1) : heisS2 u v ≤ 8 := by
  have key : ∀ w : ℂ, ‖w‖ = 1 → Complex.normSq (1 - w) ≤ 4 := by
    intro w hw
    rw [Complex.normSq_eq_norm_sq]
    have : ‖1 - w‖ ≤ 2 := (norm_sub_le _ _).trans (by rw [norm_one, hw]; norm_num)
    nlinarith [norm_nonneg (1 - w)]
  have := key u hu
  have := key v hv
  simp only [heisS2]
  linarith

/-- Two-sided bounds `s⁴/17 ≤ λ₋ ≤ s⁴` for `0 ≤ s² ≤ 8`. -/
theorem lamMinus_bounds {s2 : ℝ} (hs : 0 ≤ s2) (hs8 : s2 ≤ 8) :
    s2 ^ 2 / 17 ≤ lamMinus s2 ∧ lamMinus s2 ≤ s2 ^ 2 := by
  have hp := lamPlus_pos hs
  have hsq := Real.sqrt_nonneg (1 + 4 * s2)
  have hsq1 : 1 ≤ Real.sqrt (1 + 4 * s2) := by
    have h : Real.sqrt 1 ≤ Real.sqrt (1 + 4 * s2) := Real.sqrt_le_sqrt (by linarith)
    simpa using h
  have hsq6 : Real.sqrt (1 + 4 * s2) ≤ 6 := by
    have h : Real.sqrt (1 + 4 * s2) ≤ Real.sqrt (6 ^ 2) := Real.sqrt_le_sqrt (by linarith)
    rwa [Real.sqrt_sq (by norm_num)] at h
  have hlo : 1 ≤ lamPlus s2 := by simp only [lamPlus]; linarith
  have hhi : lamPlus s2 ≤ 17 := by simp only [lamPlus]; linarith
  rw [lamMinus_eq hs]
  constructor
  · exact div_le_div_of_nonneg_left (by positivity) hp hhi
  · rw [div_le_iff₀ hp]
    nlinarith [sq_nonneg s2]

end InfoTop
