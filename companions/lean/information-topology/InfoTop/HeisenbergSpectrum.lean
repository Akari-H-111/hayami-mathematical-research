import InfoTop.HigherDegreeCore
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic

/-!
# Heisenberg spectrum in the paper orientation

`HigherDegreeCore` works with `heisD2 u v`, whose rows are the Fox-derivative columns of the
paper. Here `heisPaperD2 u v` is the paper's `D₂` (columns `(1-v, u-1, -1)ᵀ`, `(0, 0, u-1)ᵀ`,
`(0, 0, v-1)ᵀ`), and we prove:

* `heisD2_eq_transpose`: `heisD2 = D₂ᵀ`.
* `heisGram_eq_map_conj`: `heisGram = conj(D₂ᴴ D₂)` entrywise.
* `heisPaperGram_charDet_eq_zero_iff`: for real `t`, `det(t - D₂ᴴ D₂) = 0` exactly when
  `t ∈ {0, λ₊, λ₋}`.
* `lamMinus_pos`, `lamMinus_lt_lamPlus`: for `s² > 0`, `0 < λ₋ < λ₊`.

So the squared singular values of the paper's `D₂` at `(u, v) ≠ (1, 1)` are `0`, `λ₋` and `λ₊`,
and `λ₋` is the smallest positive one. The link to `LinearMap.singularValues` and the
minimum-norm filler is not formalised.
-/

namespace InfoTop

open Matrix ComplexConjugate

/-- The paper's degree-two boundary of the Heisenberg presentation complex. -/
def heisPaperD2 (u v : ℂ) : Matrix (Fin 3) (Fin 3) ℂ :=
  !![1 - v, 0, 0; u - 1, 0, 0; -1, u - 1, v - 1]

theorem heisD2_eq_transpose (u v : ℂ) : heisD2 u v = (heisPaperD2 u v)ᵀ := by
  ext i j; fin_cases i <;> fin_cases j <;> rfl

theorem heisGram_eq_map_conj (u v : ℂ) :
    heisGram u v = ((heisPaperD2 u v)ᴴ * heisPaperD2 u v).map conj := by
  rw [heisGram, heisD2_eq_transpose,
    Matrix.map_mul (f := (starRingEnd ℂ : ℂ →+* ℂ))]
  congr 1
  ext i j; simp [conjTranspose_apply]

/-- For real `t`, the characteristic determinant of the paper's Gram matrix `D₂ᴴ D₂` vanishes
exactly at `0`, `λ₊` and `λ₋`. -/
theorem heisPaperGram_charDet_eq_zero_iff (u v : ℂ) (t : ℝ) :
    ((t : ℂ) • (1 : Matrix (Fin 3) (Fin 3) ℂ) - (heisPaperD2 u v)ᴴ * heisPaperD2 u v).det = 0 ↔
      t = 0 ∨ t = lamPlus (heisS2 u v) ∨ t = lamMinus (heisS2 u v) := by
  set A := (heisPaperD2 u v)ᴴ * heisPaperD2 u v
  have hconj : ((t : ℂ) • (1 : Matrix (Fin 3) (Fin 3) ℂ) - heisGram u v)
      = ((t : ℂ) • (1 : Matrix (Fin 3) (Fin 3) ℂ) - A).map conj := by
    rw [heisGram_eq_map_conj]
    ext i j
    simp only [Matrix.map_apply, Matrix.sub_apply, Matrix.smul_apply, Matrix.one_apply,
      smul_eq_mul, map_sub, map_mul, Complex.conj_ofReal, apply_ite, map_one, map_zero]
    rfl
  have hdet : (((t : ℂ) • (1 : Matrix (Fin 3) (Fin 3) ℂ) - heisGram u v)).det
      = conj (((t : ℂ) • (1 : Matrix (Fin 3) (Fin 3) ℂ) - A).det) := by
    rw [hconj, RingHom.map_det]
    rfl
  have key := heisGram_charDet_eq_zero_iff u v (t : ℂ)
  rw [hdet, map_eq_zero] at key
  rw [key]
  simp only [Complex.ofReal_eq_zero, Complex.ofReal_inj]

theorem lamMinus_pos {s2 : ℝ} (hs : 0 < s2) : 0 < lamMinus s2 := by
  rw [lamMinus_eq hs.le]
  exact div_pos (by positivity) (lamPlus_pos hs.le)

theorem lamMinus_lt_lamPlus {s2 : ℝ} (hs : 0 ≤ s2) : lamMinus s2 < lamPlus s2 := by
  have : 0 < Real.sqrt (1 + 4 * s2) := Real.sqrt_pos.mpr (by linarith)
  simp only [lamMinus, lamPlus]
  linarith

end InfoTop
