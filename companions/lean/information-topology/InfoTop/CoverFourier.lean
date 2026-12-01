import InfoTop.HigherDegreeCore
import Mathlib.Analysis.Fourier.FiniteAbelian.PontryaginDuality
import Mathlib.Analysis.Normed.Lp.PiLp
import Mathlib.Data.ZMod.Basic

/-!
# Finite covers and the discrete Fourier transform (algebraic core of `lem:p2-fourier`)

For a finite abelian group `G`, for example `G = (ZMod N)^d`, the deck group of the level-`N`
cover of `𝕋^d`, we prove:

* `char_orthogonality`, `zmodPi_char_orthogonality`: orthogonality of characters.
* `char_dual_orthogonality`: `∑_ψ ψ(a) conj ψ(b) = |G|` if `a = b`, and `0` otherwise.
* `dft_parseval`, `dft_norm_sq`: Parseval's identity for the discrete Fourier transform
  `f̂(ψ) = ∑_a conj ψ(a) f(a)`. So `|G|^{-1/2} f̂` preserves the `ℓ²` norm.
* `dft_translate`, `dft_conv`: translation becomes multiplication by a character value, and a
  matrix-valued group-ring operator `f ↦ ∑_g C_g f(· - g)` becomes multiplication by the matrix
  `Ĉ(ψ) = ∑_g conj ψ(g) C_g` on each Fourier mode.
* `fillsWith_blockDiag_iff`: an orthogonal block-diagonal operator has filling constant `M ≥ 0`
  if and only if every block has filling constant `M`.

What is *not* formalised here: the identification of the cellular chain complex of the cover
with `ℂ[G] ⊗ C_*(X)`, and the assembly of the three facts into the statement
`Fill_k(Y_N) = max_y M_{X,k}(y)`.
-/

namespace InfoTop

open ComplexConjugate Finset Matrix
open scoped BigOperators

section Characters

variable {G : Type*} [AddCommGroup G] [Fintype G]

/-- Orthogonality of characters, in expectation form. -/
theorem char_orthogonality (ψ φ : AddChar G ℂ) :
    𝔼 a, conj (ψ a) * φ a = if ψ = φ then 1 else 0 := by
  have h := AddChar.wInner_cWeight_eq_boole ψ φ
  simpa [RCLike.wInner_cWeight_eq_expect, RCLike.inner_apply, mul_comm] using h

/-- Orthogonality of characters on the deck group `(ZMod N)^d`, in sum form. -/
theorem zmodPi_char_orthogonality {N d : ℕ} [NeZero N] (ψ φ : AddChar (Fin d → ZMod N) ℂ) :
    ∑ a, conj (ψ a) * φ a = if ψ = φ then ((N : ℂ) ^ d) else 0 := by
  have h := char_orthogonality ψ φ
  rw [Finset.expect_eq_sum_div_card, div_eq_iff (by simp [NeZero.ne N])] at h
  rw [h]
  split_ifs <;> simp [ZMod.card]

/-- The discrete Fourier transform `f̂(ψ) = ∑_a conj ψ(a) f(a)`. -/
def dft (f : G → ℂ) (ψ : AddChar G ℂ) : ℂ := ∑ a, conj (ψ a) * f a

/-- Translation `f ↦ f(· - g)` becomes multiplication by `conj ψ(g)`. -/
theorem dft_translate (f : G → ℂ) (g : G) (ψ : AddChar G ℂ) :
    dft (fun a => f (a - g)) ψ = conj (ψ g) * dft f ψ := by
  simp only [dft, Finset.mul_sum]
  refine Fintype.sum_equiv (Equiv.subRight g) _ _ fun a => ?_
  simp only [Equiv.subRight_apply]
  conv_lhs => rw [show a = (a - g) + g by abel]
  rw [AddChar.map_add_eq_mul, map_mul, add_sub_cancel_right]
  ring

variable {m n : Type*} [Fintype n]

/-- Componentwise Fourier transform of a vector-valued function. -/
def dftVec (f : G → n → ℂ) (ψ : AddChar G ℂ) : n → ℂ := fun j => dft (fun a => f a j) ψ

/-- Fourier symbol of a matrix-valued group-ring element: `Ĉ(ψ) = ∑_g conj ψ(g) C_g`. -/
def symbolAt (C : G → Matrix m n ℂ) (ψ : AddChar G ℂ) : Matrix m n ℂ :=
  ∑ g, conj (ψ g) • C g

/-- The group-ring operator `(C ⋆ f)(a) = ∑_g C_g f(a - g)` on `ℂ[G] ⊗ ℂⁿ`. -/
def groupRingApply (C : G → Matrix m n ℂ) (f : G → n → ℂ) : G → m → ℂ :=
  fun a => ∑ g, C g *ᵥ f (a - g)

/-- The Fourier transform block-diagonalises the group-ring operator:
`(C ⋆ f)^(ψ) = Ĉ(ψ) f̂(ψ)` for every character `ψ`. -/
theorem dft_conv (C : G → Matrix m n ℂ) (f : G → n → ℂ) (ψ : AddChar G ℂ) :
    dftVec (groupRingApply C f) ψ = symbolAt C ψ *ᵥ dftVec f ψ := by
  ext i
  have step : ∀ g j, dft (fun a => C g i j * f (a - g) j) ψ
      = C g i j * (conj (ψ g) * dft (fun a => f a j) ψ) := by
    intro g j
    rw [← dft_translate (fun a => f a j) g ψ]
    simp only [dft, Finset.mul_sum]
    refine Finset.sum_congr rfl fun a _ => ?_
    ring
  have lhs : dftVec (groupRingApply C f) ψ i
      = ∑ g, ∑ j, dft (fun a => C g i j * f (a - g) j) ψ := by
    simp only [dftVec, groupRingApply, dft, Matrix.mulVec, dotProduct, Finset.sum_apply,
      Finset.mul_sum]
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun g _ => ?_
    rw [Finset.sum_comm]
  rw [lhs]
  simp_rw [step]
  simp only [symbolAt, Matrix.mulVec, dotProduct, Matrix.sum_apply, Matrix.smul_apply,
    smul_eq_mul, Finset.sum_mul, dftVec]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun j _ => Finset.sum_congr rfl fun g _ => ?_
  ring

variable [DecidableEq G]

/-- Dual orthogonality: summing over characters detects equality of group elements. -/
theorem char_dual_orthogonality (a b : G) :
    ∑ ψ : AddChar G ℂ, ψ a * conj (ψ b) = if a = b then (Fintype.card G : ℂ) else 0 := by
  have h := AddChar.sum_apply_eq_ite (a - b)
  simp_rw [sub_eq_zero] at h
  rw [← h]
  refine Finset.sum_congr rfl fun ψ _ => ?_
  rw [sub_eq_add_neg, AddChar.map_add_eq_mul, AddChar.map_neg_eq_conj]

/-- Parseval's identity: `∑_ψ |f̂(ψ)|² = |G| ∑_a |f(a)|²`, written with `conj z * z`. -/
theorem dft_parseval (f : G → ℂ) :
    ∑ ψ : AddChar G ℂ, conj (dft f ψ) * dft f ψ = Fintype.card G * ∑ a, conj (f a) * f a := by
  have expand : ∀ ψ : AddChar G ℂ, conj (dft f ψ) * dft f ψ
      = ∑ a, ∑ b, conj (f a) * f b * (ψ a * conj (ψ b)) := by
    intro ψ
    simp only [dft, map_sum, map_mul, Complex.conj_conj, Finset.sum_mul, Finset.mul_sum]
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun a _ => Finset.sum_congr rfl fun b _ => ?_
    ring
  calc ∑ ψ : AddChar G ℂ, conj (dft f ψ) * dft f ψ
      = ∑ a, ∑ b, ∑ ψ : AddChar G ℂ, conj (f a) * f b * (ψ a * conj (ψ b)) := by
        simp_rw [expand]
        rw [Finset.sum_comm]
        exact Finset.sum_congr rfl fun a _ => Finset.sum_comm
    _ = ∑ a, ∑ b, conj (f a) * f b * (if a = b then (Fintype.card G : ℂ) else 0) := by
        simp_rw [← Finset.mul_sum, char_dual_orthogonality]
    _ = ∑ a, Fintype.card G * (conj (f a) * f a) := by
        refine Finset.sum_congr rfl fun a _ => ?_
        simp_rw [mul_ite, mul_zero]
        rw [Finset.sum_ite_eq]
        simp only [Finset.mem_univ, ite_true]
        ring
    _ = Fintype.card G * ∑ a, conj (f a) * f a := (Finset.mul_sum _ _ _).symm

/-- Parseval's identity with norms: `∑_ψ ‖f̂(ψ)‖² = |G| ∑_a ‖f(a)‖²`. -/
theorem dft_norm_sq (f : G → ℂ) :
    ∑ ψ : AddChar G ℂ, ‖dft f ψ‖ ^ 2 = Fintype.card G * ∑ a, ‖f a‖ ^ 2 := by
  have h := dft_parseval f
  have key : ∀ z : ℂ, conj z * z = ((‖z‖ ^ 2 : ℝ) : ℂ) := fun z => by
    rw [mul_comm, Complex.mul_conj, Complex.normSq_eq_norm_sq]
  simp_rw [key] at h
  exact_mod_cast h

end Characters

/-! ## Orthogonal block-diagonal operators -/

section BlockDiag

variable {𝕜 : Type*} [NontriviallyNormedField 𝕜] {Y : Type*} [Fintype Y]
  {E F : Y → Type*} [∀ y, NormedAddCommGroup (E y)] [∀ y, NormedSpace 𝕜 (E y)]
  [∀ y, NormedAddCommGroup (F y)] [∀ y, NormedSpace 𝕜 (F y)]

/-- The orthogonal direct sum `⊕_y B_y : ⊕_y E_y → ⊕_y F_y`, with `ℓ²` norms. -/
noncomputable def blockDiag (B : ∀ y, E y →L[𝕜] F y) : PiLp 2 E →L[𝕜] PiLp 2 F :=
  (PiLp.continuousLinearEquiv 2 𝕜 F).symm.toContinuousLinearMap.comp
    ((ContinuousLinearMap.pi fun y => (B y).comp (ContinuousLinearMap.proj y)).comp
      (PiLp.continuousLinearEquiv 2 𝕜 E).toContinuousLinearMap)

omit [Fintype Y] in
theorem blockDiag_apply (B : ∀ y, E y →L[𝕜] F y) (x : PiLp 2 E) (y : Y) :
    blockDiag B x y = B y (x y) := rfl

/-- A block-diagonal operator has filling constant `M ≥ 0` exactly when every block has. -/
theorem fillsWith_blockDiag_iff [DecidableEq Y] (B : ∀ y, E y →L[𝕜] F y) {M : ℝ} (hM : 0 ≤ M) :
    FillsWith (blockDiag B) M ↔ ∀ y, FillsWith (B y) M := by
  constructor
  · rintro h y z ⟨w, rfl⟩
    obtain ⟨b, hb, hbn⟩ := h (PiLp.single 2 y (B y w)) ⟨PiLp.single 2 y w, by
      ext y'
      simp only [ContinuousLinearMap.coe_coe, blockDiag_apply]
      by_cases hy : y' = y
      · subst hy; rw [PiLp.single_eq_same, PiLp.single_eq_same]
      · rw [PiLp.single_eq_of_ne (p := 2) hy, PiLp.single_eq_of_ne (p := 2) hy, map_zero]⟩
    refine ⟨b y, ?_, ?_⟩
    · have := congrArg (fun v : PiLp 2 F => v y) hb
      simpa [blockDiag_apply, PiLp.single_eq_same] using this
    · rw [PiLp.norm_single] at hbn
      exact (PiLp.norm_apply_le b y).trans hbn
  · rintro h z ⟨w, rfl⟩
    have hy : ∀ y, ∃ b : E y, B y b = B y (w y) ∧ ‖b‖ ≤ M * ‖B y (w y)‖ :=
      fun y => h y _ ⟨w y, rfl⟩
    choose b hb hbn using hy
    refine ⟨WithLp.toLp 2 b, ?_, ?_⟩
    · ext y
      simp [blockDiag_apply, hb]
    · have hsq : ‖WithLp.toLp 2 b‖ ^ 2 ≤ (M * ‖blockDiag B w‖) ^ 2 := by
        rw [mul_pow, PiLp.norm_sq_eq_of_L2, PiLp.norm_sq_eq_of_L2, Finset.mul_sum]
        refine Finset.sum_le_sum fun y _ => ?_
        rw [← mul_pow]
        exact pow_le_pow_left₀ (norm_nonneg _) (by simpa [blockDiag_apply] using hbn y) 2
      exact (sq_le_sq₀ (norm_nonneg _) (by positivity)).1 hsq

end BlockDiag

end InfoTop
