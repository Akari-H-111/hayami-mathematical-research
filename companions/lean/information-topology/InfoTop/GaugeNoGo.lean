import InfoTop.HigherDegreeCore
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.LinearAlgebra.Matrix.IsDiag
import Mathlib.LinearAlgebra.UnitaryGroup

/-!
# Gauge no-go: algebraic inputs (Paper III, Section 5)

* `norm_one_sub_conj`: `‖1 - z̄‖ = ‖1 - z‖`.
* `heis_D1_mul_D2`, `torus_D1_mul_D2`: `D₁ D₂ = 0` for the Heisenberg and torus presentation
  complexes, in the paper orientation, over any commutative ring. Here `D₂` is postulated in its
  Fox-calculus form; the Fox derivatives themselves are not formalised.
* `one_face_torus_diag_collapse`: for the one-face cell structure of `T²` the boundary
  `D₂ = (1 - v, u - 1)ᵀ` at `(ū, v̄)` equals `U D₂(u, v) Vᴴ` with `U` diagonal unitary and
  `V = 1`. So `y` and `-y` have diagonal-gauge distance `0`.
* `fillsWith_of_isometric_intertwine`: filling constants transfer along isometric involutions
  that intertwine two boundary maps.
* `conj_matrix_gram_equiv`: entrywise conjugation `A ↦ Ā` gives `Āᴴ Ā = conj(Aᴴ A)`, and
  `Ā` has exactly the same filling constants as `A` on Euclidean space. With
  `heis_fillsWith_conj_iff` and `torus_fillsWith_conj_iff` this shows that `y` and `-y` give the
  same filling constants, in the sense of `FillsWith`, for the one-face torus boundary and for
  `heisD2`, which is the transpose of the Heisenberg `D₂` of Paper III. Lean does not define
  `M_{X,k}`, so `M_{X,k}(-y) = M_{X,k}(y)` itself is not stated here.
-/

namespace InfoTop

open Matrix ComplexConjugate

/-! ## Entry moduli and Fox closure -/

/-- Sign-flip invariance of an entry modulus. -/
theorem norm_one_sub_conj (z : ℂ) : ‖1 - conj z‖ = ‖1 - z‖ := by
  rw [← Complex.norm_conj, map_sub, map_one, Complex.conj_conj]

/-- Heisenberg presentation complex, paper orientation: `D₁ = (u-1, v-1, 0)` and `D₂` with
columns `(1-v, u-1, -1)ᵀ`, `(0, 0, u-1)ᵀ`, `(0, 0, v-1)ᵀ`. -/
theorem heis_D1_mul_D2 {R : Type*} [CommRing R] (u v : R) :
    !![u - 1, v - 1, 0] * !![1 - v, 0, 0; u - 1, 0, 0; -1, u - 1, v - 1] = 0 := by
  ext i j; fin_cases i; fin_cases j <;> simp [Matrix.mul_apply, Fin.sum_univ_three]
  all_goals ring

/-- Torus presentation complex: `D₁ D₂ = 0` with `D₁ = (u-1, v-1)` and `D₂ = (1-v, u-1)ᵀ`. -/
theorem torus_D1_mul_D2 {R : Type*} [CommRing R] (u v : R) :
    !![u - 1, v - 1] * !![1 - v; u - 1] = 0 := by
  ext i j; fin_cases i; fin_cases j; simp [Matrix.mul_apply]; ring

/-! ## The one-face torus: a cell-structure artifact -/

/-- The degree-two boundary of the one-face cell structure of `T²`. -/
def torusCol (u v : ℂ) : Matrix (Fin 2) (Fin 1) ℂ := !![1 - v; u - 1]

/-- Every complex number is a unimodular multiple of its conjugate. -/
theorem exists_phase_conj (w : ℂ) : ∃ a : ℂ, ‖a‖ = 1 ∧ conj w = a * w := by
  by_cases hw : w = 0
  · exact ⟨1, by simp, by simp [hw]⟩
  · refine ⟨conj w / w, ?_, ?_⟩
    · rw [norm_div, Complex.norm_conj, div_self (norm_ne_zero_iff.mpr hw)]
    · rw [div_mul_cancel₀ _ hw]

theorem diagonal_mem_unitaryGroup {a b : ℂ} (ha : ‖a‖ = 1) (hb : ‖b‖ = 1) :
    diagonal ![a, b] ∈ unitaryGroup (Fin 2) ℂ := by
  have key : ∀ z : ℂ, ‖z‖ = 1 → z * star z = 1 := by
    intro z hz
    rw [Complex.star_def, Complex.mul_conj, Complex.normSq_eq_norm_sq, hz]; norm_num
  rw [mem_unitaryGroup_iff, star_eq_conjTranspose, diagonal_conjTranspose,
    diagonal_mul_diagonal, ← diagonal_one]
  congr 1
  ext i; fin_cases i
  · exact key a ha
  · exact key b hb

/-- One-face `T²`: the sign flip `(u, v) ↦ (ū, v̄)`, that is `y ↦ -y`, has diagonal-gauge
distance `0`. The diagonal unitary `U` and `V = 1` give `D₂(ū, v̄) = U D₂(u, v) Vᴴ`. -/
theorem one_face_torus_diag_collapse (u v : ℂ) :
    ∃ U ∈ unitaryGroup (Fin 2) ℂ, ∃ V ∈ unitaryGroup (Fin 1) ℂ, U.IsDiag ∧ V.IsDiag ∧
      torusCol (conj u) (conj v) = U * torusCol u v * Vᴴ := by
  obtain ⟨a, ha, ha'⟩ := exists_phase_conj (1 - v)
  obtain ⟨b, hb, hb'⟩ := exists_phase_conj (u - 1)
  refine ⟨diagonal ![a, b], diagonal_mem_unitaryGroup ha hb, 1, one_mem _,
    isDiag_diagonal _, isDiag_one, ?_⟩
  rw [conjTranspose_one, Matrix.mul_one]
  ext i j; fin_cases i <;> fin_cases j
  · simp only [torusCol, diagonal_mul]
    simpa using ha'
  · simp only [torusCol, diagonal_mul]
    simpa using hb'

/-! ## Filling constants under conjugation -/

section Transfer

variable {𝕜 : Type*} [NontriviallyNormedField 𝕜] {E F : Type*}
  [NormedAddCommGroup E] [NormedSpace 𝕜 E] [NormedAddCommGroup F] [NormedSpace 𝕜 F]

/-- Filling constants transfer along isometries `σ_E`, `σ_F` with `σ_F` involutive and
`∂ σ_E = σ_F ∂'`, `∂' σ_E = σ_F ∂`. The maps `σ` need not be linear. -/
theorem fillsWith_of_isometric_intertwine (bd bd' : E →L[𝕜] F) (σE : E → E) (σF : F → F)
    (hE : ∀ x, ‖σE x‖ = ‖x‖) (hF : ∀ z, ‖σF z‖ = ‖z‖) (hFF : ∀ z, σF (σF z) = z)
    (h1 : ∀ x, bd (σE x) = σF (bd' x)) (h2 : ∀ x, bd' (σE x) = σF (bd x))
    {M : ℝ} (h : FillsWith bd M) : FillsWith bd' M := by
  rintro z ⟨w, rfl⟩
  obtain ⟨b, hb, hbn⟩ := h (σF (bd' w)) ⟨σE w, by simp [h1]⟩
  refine ⟨σE b, ?_, ?_⟩
  · simp only [ContinuousLinearMap.coe_coe]
    rw [h2, hb, hFF]
  · rw [hE]
    simpa [hF] using hbn

end Transfer

section Conj

variable {m n : Type*} [Fintype m] [Fintype n] [DecidableEq n]

/-- A complex matrix as a continuous linear map between Euclidean spaces. -/
noncomputable def matCLM (A : Matrix m n ℂ) : EuclideanSpace ℂ n →L[ℂ] EuclideanSpace ℂ m :=
  LinearMap.toContinuousLinearMap (Matrix.toEuclideanLin A)

/-- Coordinatewise conjugation on Euclidean space. -/
noncomputable def euclConj {ι : Type*} (x : EuclideanSpace ℂ ι) : EuclideanSpace ℂ ι :=
  WithLp.toLp 2 fun i => conj (x i)

theorem norm_euclConj {ι : Type*} [Fintype ι] (x : EuclideanSpace ℂ ι) :
    ‖euclConj x‖ = ‖x‖ := by
  simp [EuclideanSpace.norm_eq, euclConj]

theorem euclConj_euclConj {ι : Type*} (x : EuclideanSpace ℂ ι) : euclConj (euclConj x) = x := by
  simp [euclConj, PiLp.toLp_apply]

theorem matCLM_map_conj (A : Matrix m n ℂ) (x : EuclideanSpace ℂ n) :
    matCLM (A.map conj) (euclConj x) = euclConj (matCLM A x) := by
  ext i
  simp [matCLM, euclConj, Matrix.toLpLin_apply, mulVec, dotProduct, map_sum, PiLp.toLp_apply]

theorem matCLM_map_conj_symm (A : Matrix m n ℂ) (x : EuclideanSpace ℂ n) :
    matCLM A (euclConj x) = euclConj (matCLM (A.map conj) x) := by
  have h := matCLM_map_conj A (euclConj x)
  rw [euclConj_euclConj] at h
  rw [h, euclConj_euclConj]

/-- Entrywise conjugation conjugates the Gram matrix and preserves every filling constant.
So for an integral Laurent-polynomial boundary, where `D(-y)` is the entrywise conjugate of
`D(y)`, the filling profile satisfies `M(-y) = M(y)`. -/
theorem conj_matrix_gram_equiv (A : Matrix m n ℂ) :
    (A.map conj)ᴴ * A.map conj = (Aᴴ * A).map conj ∧
      ∀ M : ℝ, FillsWith (matCLM (A.map conj)) M ↔ FillsWith (matCLM A) M := by
  refine ⟨?_, fun M => ⟨fun h => ?_, fun h => ?_⟩⟩
  · rw [Matrix.map_mul (f := (starRingEnd ℂ : ℂ →+* ℂ))]
    congr 1
  · exact fillsWith_of_isometric_intertwine _ _ euclConj euclConj norm_euclConj norm_euclConj
      euclConj_euclConj (matCLM_map_conj A) (matCLM_map_conj_symm A) h
  · exact fillsWith_of_isometric_intertwine _ _ euclConj euclConj norm_euclConj norm_euclConj
      euclConj_euclConj (matCLM_map_conj_symm A) (matCLM_map_conj A) h

end Conj

/-- Heisenberg: the boundary at `(ū, v̄)` has the same filling constants as at `(u, v)`. -/
theorem heis_fillsWith_conj_iff (u v : ℂ) (M : ℝ) :
    FillsWith (matCLM (heisD2 (conj u) (conj v))) M ↔ FillsWith (matCLM (heisD2 u v)) M := by
  have h : heisD2 (conj u) (conj v) = (heisD2 u v).map conj := by
    ext i j; fin_cases i <;> fin_cases j <;> simp [heisD2]
  rw [h]
  exact (conj_matrix_gram_equiv _).2 M

/-- One-face torus: the boundary at `(ū, v̄)` has the same filling constants as at `(u, v)`. -/
theorem torus_fillsWith_conj_iff (u v : ℂ) (M : ℝ) :
    FillsWith (matCLM (torusCol (conj u) (conj v))) M ↔ FillsWith (matCLM (torusCol u v)) M := by
  have h : torusCol (conj u) (conj v) = (torusCol u v).map conj := by
    ext i j; fin_cases i <;> fin_cases j <;> simp [torusCol]
  rw [h]
  exact (conj_matrix_gram_equiv _).2 M

end InfoTop
