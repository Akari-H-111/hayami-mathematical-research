import ArithmeticNotes.DescentSplit

/-!
# A third pair sum

The two labels of `qSplit` leave the first coordinate free. Observing the sum of
the other two coordinates reduces reconstruction to a single doubling equation.
Over the integers this diagonal form also follows from R. M. Wilson (1990),
*A diagonal form for the incidence matrices of t-subsets vs. k-subsets*, Theorem 2,
by transposing the inclusion matrix for singletons and pairs on three points.
Here the coordinate changes work directly over additive commutative groups.
-/

namespace ArithmeticNotes.Descent

variable (M : Type*) [AddCommGroup M]

/-- The source coordinates of `qSplit` require only an additive commutative group. -/
def qSplitAdd : ((M × M) × M) ≃+ (M × M) × M where
  toFun v := ((v.1.1 + v.1.2, v.1.1 + v.2), v.1.1)
  invFun p := ((p.2, p.1.1 - p.2), p.1.2 - p.2)
  left_inv v := by simp
  right_inv p := by simp
  map_add' v w := by simp [add_add_add_comm]

theorem qSplitAdd_eq_qSplit (R : Type*) [CommRing R] :
    qSplitAdd R = (qSplit R).toAddEquiv := rfl

/-- Observe all three pair sums in the order `x + y`, `x + z`, `y + z`. -/
def pairSums : ((M × M) × M) →+ (M × M) × M where
  toFun v := ((v.1.1 + v.1.2, v.1.1 + v.2), v.1.2 + v.2)
  map_zero' := by simp
  map_add' v w := by simp [add_add_add_comm]

variable {M}

/-- Send `(u,v,w)` to `(u,v,u+v-w)`. -/
def pairOutput (p : (M × M) × M) : (M × M) × M :=
  (p.1, p.1.1 + p.1.2 - p.2)

theorem pairOutput_involutive : Function.Involutive (pairOutput (M := M)) :=
  fun _ => Prod.ext rfl (sub_sub_cancel _ _)

theorem pairSums_diagonal (p : M × M) (t : M) :
    pairOutput (pairSums M ((qSplitAdd M).symm (p, t))) = (p, t + t) := by
  change pairOutput ((t + (p.1 - t), t + (p.2 - t)), (p.1 - t) + (p.2 - t)) = _
  simp [pairOutput, sub_add_sub_comm]

theorem pairSums_eq_iff (v p : (M × M) × M) :
    pairSums M v = p ↔
      (qSplitAdd M v).1 = p.1 ∧ v.1.1 + v.1.1 = p.1.1 + p.1.2 - p.2 := by
  have h := pairSums_diagonal (qSplitAdd M v).1 (qSplitAdd M v).2
  rw [Prod.mk.eta, AddEquiv.symm_apply_apply] at h
  rw [← pairOutput_involutive.injective.eq_iff, h]
  exact Prod.ext_iff

/-- Read the first input coordinate. Its inverse sends a solution `t` to `(t,u-t,v-t)`.
This equivalence also covers empty fibers. -/
def pairSumsFiberEquiv (p : (M × M) × M) :
    {v // pairSums M v = p} ≃ {t : M // t + t = p.1.1 + p.1.2 - p.2} where
  toFun v := ⟨v.val.1.1, ((pairSums_eq_iff _ _).mp v.property).2⟩
  invFun t := ⟨(qSplitAdd M).symm (p.1, t.val), by
    rw [pairSums_eq_iff, AddEquiv.apply_symm_apply]
    exact ⟨rfl, t.property⟩⟩
  left_inv v := Subtype.ext ((qSplitAdd M).symm_apply_eq.mpr
    (Prod.ext ((pairSums_eq_iff _ _).mp v.property).1.symm rfl))
  right_inv t := rfl

theorem mem_range_pairSums_iff (p : (M × M) × M) :
    p ∈ Set.range (pairSums M) ↔ ∃ t : M, t + t = p.1.1 + p.1.2 - p.2 := by
  simpa only [Set.mem_range, nonempty_subtype] using (pairSumsFiberEquiv p).nonempty_congr

/-- Choosing a reconstruction identifies the whole fiber with the 2-torsion. -/
def pairSumsFiberTorsionEquiv {p : (M × M) × M} (v : {v // pairSums M v = p}) :
    {w // pairSums M w = p} ≃ {t : M // t + t = 0} :=
  (pairSumsFiberEquiv p).trans ((Equiv.subRight v.val.1.1).subtypeEquiv fun t => by
    change t + t = _ ↔ t - v.val.1.1 + (t - v.val.1.1) = 0
    rw [sub_add_sub_comm, sub_eq_zero, ((pairSums_eq_iff _ _).mp v.property).2])

variable (M)

theorem pairSums_injective_iff :
    Function.Injective (pairSums M) ↔ ∀ t : M, t + t = 0 → t = 0 := by
  rw [injective_iff_map_eq_zero]
  constructor
  · intro h t ht
    have hv := h ((qSplitAdd M).symm (0, t)) (by
      rw [pairSums_eq_iff, AddEquiv.apply_symm_apply]
      exact ⟨rfl, by simpa [qSplitAdd] using ht⟩)
    exact congrArg (fun v : (M × M) × M => v.1.1) hv
  · intro h v hv
    obtain ⟨hp, ht⟩ := (pairSums_eq_iff _ _).mp hv
    apply (qSplitAdd M).injective
    rw [map_zero]
    exact Prod.ext hp (h v.1.1 (by simpa using ht))

theorem pairSums_surjective_iff :
    Function.Surjective (pairSums M) ↔ Function.Surjective (fun t : M => t + t) := by
  constructor
  · intro h u
    simpa using (mem_range_pairSums_iff ((u, 0), 0)).mp (h _)
  · intro h p
    exact (mem_range_pairSums_iff p).mpr (h _)

/-- Over the integers, a reconstruction is unique when it exists. -/
theorem pairSums_int :
    Function.Injective (pairSums ℤ) ∧ ¬ Function.Surjective (pairSums ℤ) := by
  rw [pairSums_injective_iff, pairSums_surjective_iff]
  refine ⟨fun t ht => by omega, fun h => ?_⟩
  obtain ⟨t, ht⟩ := h 1
  change t + t = 1 at ht
  omega

/-- The zero observation has distinct reconstructions modulo six. -/
theorem pairSums_zmod_six :
    pairSums (ZMod 6) 0 = 0 ∧ pairSums (ZMod 6) ((3, 3), 3) = 0 ∧
      (((3, 3), 3) : (ZMod 6 × ZMod 6) × ZMod 6) ≠ 0 :=
  ⟨rfl, rfl, by decide⟩

/-- Modulo three, it suffices to check doubling on three scalars. -/
theorem pairSums_zmod_three : Function.Bijective (pairSums (ZMod 3)) := by
  rw [Function.Bijective, pairSums_injective_iff, pairSums_surjective_iff, Function.Surjective]
  decide

end ArithmeticNotes.Descent
