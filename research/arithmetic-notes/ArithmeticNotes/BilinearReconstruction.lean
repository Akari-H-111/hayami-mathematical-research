import Mathlib.Algebra.Ring.Prod
import Mathlib.Data.ZMod.Defs
import Mathlib.Tactic.Ring

/-! Reconstruction of the two scalar functions from the difference product rule. -/

namespace BilinearRecovery

variable {K : Type*} [CommRing K]

def δ (a : K × K) : K := a.1 - a.2

def e : K × K := (1, 0)

def left (α : K) (a : K × K) : K := a.2 + α * δ a

def right (α : K) (a : K × K) : K := a.1 - α * δ a

def ProductRule (L R : K × K → K) : Prop :=
  ∀ a b, δ (a * b) = L a * δ b + R b * δ a

theorem productRule (α : K) : ProductRule (left α) (right α) := by
  intro a b
  simp [δ, left, right]
  ring

/-- Testing each slot at e determines both functions without any linearity hypothesis. -/
theorem productRule_iff (L R : K × K → K) :
    ProductRule L R ↔ L = left (L e) ∧ R = right (L e) := by
  constructor
  · intro h
    have hr : R = right (L e) := by
      funext a
      apply eq_sub_of_add_eq'
      simpa [δ, e] using (h e a).symm
    refine ⟨?_, hr⟩
    funext a
    have ha : a.1 = L a + (1 - L e) * δ a := by
      simpa [hr, right, δ, e] using h a e
    calc
      L a = a.1 - (1 - L e) * δ a := eq_sub_of_add_eq ha.symm
      _ = left (L e) a := by unfold left δ; ring
  · rintro ⟨hl, hr⟩
    exact hl.symm ▸ hr.symm ▸ productRule (L e)

def Multiplicative (f : K × K → K) : Prop := ∀ a b, f (a * b) = f a * f b

theorem left_defect (α : K) (a b : K × K) :
    left α (a * b) - left α a * left α b = α * (1 - α) * δ a * δ b := by
  simp [left, δ]
  ring

theorem right_defect (α : K) (a b : K × K) :
    right α (a * b) - right α a * right α b = α * (1 - α) * δ a * δ b := by
  simp [right, δ]
  ring

theorem multiplicative_iff_of_defect {α : K} {f : K × K → K}
    (h : ∀ a b, f (a * b) - f a * f b = α * (1 - α) * δ a * δ b) :
    Multiplicative f ↔ α ^ 2 = α := by
  constructor
  · intro hm
    have he := h e e
    rw [hm e e, sub_self] at he
    exact (sub_eq_zero.mp (by simpa [δ, e, mul_sub, pow_two] using he.symm)).symm
  · intro hi a b
    apply sub_eq_zero.mp
    rw [h, mul_sub, mul_one, ← pow_two, hi, sub_self, zero_mul, zero_mul]

theorem ProductRule.multiplicative_iff {L R : K × K → K} (h : ProductRule L R) :
    (Multiplicative L ↔ L e ^ 2 = L e) ∧ (Multiplicative R ↔ L e ^ 2 = L e) := by
  obtain ⟨hl, hr⟩ := (productRule_iff L R).mp h
  constructor
  · conv => lhs; rw [hl]
    exact multiplicative_iff_of_defect (left_defect (L e))
  · rw [hr]
    exact multiplicative_iff_of_defect (right_defect (L e))

/-- Both maps are multiplicative, yet their values at e exclude either projection. -/
theorem zmod_six :
    let L := left (3 : ZMod 6)
    let R := right (3 : ZMod 6)
    ProductRule L R ∧ Multiplicative L ∧ Multiplicative R ∧
      L e ≠ 0 ∧ L e ≠ 1 ∧ R e ≠ 0 ∧ R e ≠ 1 := by
  have h := productRule (3 : ZMod 6)
  obtain ⟨hl, hr⟩ := h.multiplicative_iff
  exact ⟨h, hl.mpr (by decide), hr.mpr (by decide), by decide⟩

end BilinearRecovery
