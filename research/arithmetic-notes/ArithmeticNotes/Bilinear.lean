import Mathlib.Algebra.Algebra.Prod
import Mathlib.LinearAlgebra.BilinearMap
import Mathlib.Tactic.Ring

/-! Strict scalar actions compatible with a surjective bilinear observation. -/

namespace BilinearRecovery

variable {K : Type*} [Field K]

def observation : (K × K) →ₗ[K] (K × K) →ₗ[K] K :=
  let diff := (AlgHom.fst K K K).toLinearMap - (AlgHom.snd K K K).toLinearMap
  diff.smulRight diff

theorem observation_apply (a b : K × K) :
    observation a b = (a.1 - a.2) * (b.1 - b.2) := rfl

theorem image_surjective (v : K) : ∃ a b : K × K, observation a b = v :=
  ⟨(v, 0), (1, 0), by simp [observation_apply]⟩

abbrev Character (K : Type*) [Field K] := (K × K) →ₐ[K] K

def Compatible (L R : Character K) : Prop := ∀ a b c : K × K,
  observation (a * b) c = L a * observation b c + R b * observation a c ∧
  observation a (b * c) = R c * observation a b + L b * observation a c

private theorem character_cases (f : Character K) :
    f = AlgHom.fst K K K ∨ f = AlgHom.snd K K K := by
  let e : K × K := (1, 0)
  let e' : K × K := (0, 1)
  have idem : f e * (f e - 1) = 0 := by
    rw [mul_sub, mul_one, ← map_mul, show e * e = e by ext <;> simp [e], sub_self]
  rcases mul_eq_zero.mp idem with zero | one
  · right
    have sum : e + e' = 1 := by ext <;> simp [e, e']
    have unit : f e' = 1 := by simpa [map_add, zero] using congrArg f sum
    ext1 a
    have h : a * e' = a.2 • e' := by ext <;> simp [e']
    simpa [map_mul, map_smul, unit] using congrArg f h
  · left
    have unit := sub_eq_zero.mp one
    ext1 a
    have h : a * e = a.1 • e := by ext <;> simp [e]
    simpa [map_mul, map_smul, unit] using congrArg f h

/-- Over any field there are exactly two ordered pairs of compatible unital scalar actions. -/
theorem compatible_iff (L R : Character K) : Compatible L R ↔
    (L = AlgHom.fst K K K ∧ R = AlgHom.snd K K K) ∨
    (L = AlgHom.snd K K K ∧ R = AlgHom.fst K K K) := by
  constructor
  · intro h
    have test := (h (1, 0) (1, 0) (1, 0)).1
    rcases character_cases L with rfl | rfl <;> rcases character_cases R with rfl | rfl
    · simp [observation_apply] at test
    · exact Or.inl ⟨rfl, rfl⟩
    · exact Or.inr ⟨rfl, rfl⟩
    · simp [observation_apply] at test
  · rintro (⟨rfl, rfl⟩ | ⟨rfl, rfl⟩) a b c <;>
      constructor <;> simp [observation_apply] <;> ring

theorem projections_distinct : AlgHom.fst K K K ≠ AlgHom.snd K K K := by
  intro h
  have eq := DFunLike.congr_fun h ((1, 0) : K × K)
  simp at eq

end BilinearRecovery
