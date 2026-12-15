import ArithmeticNotes.Descent
import Mathlib.Data.ZMod.Defs
import Mathlib.LinearAlgebra.Isomorphisms
import Mathlib.LinearAlgebra.Prod
import Mathlib.SetTheory.Cardinal.Finite

/-!
# Splitting the finite quotient from `Descent`

Retaining the first input coordinate makes the two labels reversible over any
commutative ring. The quotient here is a quotient of modules. No local
conditions or identification with a Selmer group are assumed or proved.
-/

namespace ArithmeticNotes.Descent

variable (R : Type*) [CommRing R]

/-- Record the two labels and the free coordinate, in the archive's triple layout. -/
def qSplit : ((R × R) × R) ≃ₗ[R] (R × R) × R where
  toFun v := ((v.1.1 + v.1.2, v.1.1 + v.2), v.1.1)
  invFun w := ((w.2, w.1.1 - w.2), w.1.2 - w.2)
  left_inv v := by simp
  right_inv w := by simp
  map_add' v w := by simp [add_add_add_comm]
  map_smul' c v := by simp [mul_add]

/-- The map of labels is the first projection in the new coordinates. -/
def qLinear : ((R × R) × R) →ₗ[R] R × R :=
  (LinearMap.fst R (R × R) R).comp (qSplit R).toLinearMap

/-- Choose the representative with first input coordinate zero. -/
def qSection : (R × R) →ₗ[R] (R × R) × R :=
  (qSplit R).symm.toLinearMap.comp (LinearMap.inl R (R × R) R)

/-- Vary only the free coordinate. -/
def qShift : R →ₗ[R] (R × R) × R :=
  (qSplit R).symm.toLinearMap.comp (LinearMap.inr R (R × R) R)

theorem qSection_rightInverse : Function.RightInverse (qSection R) (qLinear R) :=
  fun p => congrArg Prod.fst ((qSplit R).apply_symm_apply (p, 0))

theorem qLinear_surjective : Function.Surjective (qLinear R) :=
  (qSection_rightInverse R).surjective

theorem ker_qLinear : (qLinear R).ker = (qShift R).range := by
  rw [qLinear, qShift, LinearMap.ker_comp, LinearMap.ker_fst,
    Submodule.comap_equiv_eq_map_symm, LinearMap.range_comp]

/-- The two labels identify the quotient by the explicit translation direction. -/
noncomputable def qQuotientEquiv :
    (((R × R) × R) ⧸ (qShift R).range) ≃ₗ[R] R × R :=
  (Submodule.quotEquivOfEq _ _ (ker_qLinear R).symm).trans
    ((qLinear R).quotKerEquivOfSurjective (qLinear_surjective R))

variable {R}

theorem qLinear_apply (v : (R × R) × R) :
    qLinear R v = (v.1.1 + v.1.2, v.1.1 + v.2) := rfl

theorem qSplit_apply (v : (R × R) × R) :
    qSplit R v = (qLinear R v, v.1.1) := rfl

theorem qSplit_symm_apply (p : R × R) (t : R) :
    (qSplit R).symm (p, t) = ((t, p.1 - t), p.2 - t) := rfl

theorem qSection_apply (p : R × R) : qSection R p = ((0, p.1), p.2) := by
  change (qSplit R).symm (p, 0) = _
  simp [qSplit_symm_apply]

theorem qShift_apply (t : R) : qShift R t = ((t, -t), -t) := by
  change (qSplit R).symm (0, t) = _
  simp [qSplit_symm_apply]

theorem qQuotientEquiv_mk (v : (R × R) × R) :
    qQuotientEquiv R (Submodule.Quotient.mk v) = qLinear R v := rfl

theorem qLinear_eq_iff (v w : (R × R) × R) :
    qLinear R v = qLinear R w ↔ ∃ t : R, v = w + qShift R t := by
  rw [← LinearMap.sub_mem_ker_iff, ker_qLinear, LinearMap.mem_range]
  exact exists_congr fun _ => eq_comm.trans sub_eq_iff_eq_add'

variable (R) in
theorem qShift_injective : Function.Injective (qShift R) :=
  fun _ _ h => congrArg (fun u : (R × R) × R => u.1.1) h

theorem qLinear_eq_iff_unique (v w : (R × R) × R) :
    qLinear R v = qLinear R w ↔ ∃! t : R, v = w + qShift R t := by
  rw [qLinear_eq_iff]
  refine ⟨fun ⟨t, h⟩ => ⟨t, h, fun s hs => ?_⟩, ExistsUnique.exists⟩
  exact qShift_injective R (add_left_cancel (hs.symm.trans h))

/-- Each fiber is parametrized by the first input coordinate. -/
def qFiberEquiv (p : R × R) : {v // qLinear R v = p} ≃ R where
  toFun v := v.val.1.1
  invFun t := ⟨(qSplit R).symm (p, t), congrArg Prod.fst ((qSplit R).apply_symm_apply (p, t))⟩
  left_inv v := Subtype.ext ((qSplit R).symm_apply_eq.mpr (Prod.ext v.property.symm rfl))
  right_inv t := congrArg Prod.snd ((qSplit R).apply_symm_apply (p, t))

/-- Over a finite ring each label has exactly `|R|` preimages. -/
theorem qLinear_fiber_card (p : R × R) :
    Nat.card {v // qLinear R v = p} = Nat.card R :=
  Nat.card_congr (qFiberEquiv p)

variable (R) in
theorem qLinear_image_card :
    Nat.card (qLinear R).range = Nat.card R ^ 2 := by
  have h := LinearMap.range_eq_top.mpr (qLinear_surjective R)
  rw [Nat.card_congr (LinearEquiv.ofTop _ h).toEquiv, Nat.card_prod, pow_two]

open scoped Fin.CommRing

theorem qLinear_f3 (v : V3) : qLinear F3 v = q v := rfl

theorem qShift_two : qShift F3 2 = generator := rfl

/-- Recover the archived orbit criterion by expanding only the translation parameter. -/
theorem q_fibers_from_split (v w : V3) :
    q v = q w ↔ v = w ∨ v = add3 w generator ∨
      v = add3 w (add3 generator generator) := by
  rw [← qLinear_f3, ← qLinear_f3, qLinear_eq_iff, Fin.exists_fin_succ, Fin.exists_fin_two,
    map_zero, add_zero]
  -- Parameter 1 gives twice the generator, while parameter 2 gives the generator.
  change v = w ∨ v = w + qShift F3 1 ∨ v = w + qShift F3 2 ↔ _
  rw [qShift_two, show qShift F3 1 = add3 generator generator from rfl]
  exact or_congr Iff.rfl or_comm

end ArithmeticNotes.Descent
