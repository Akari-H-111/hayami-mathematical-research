import Mathlib.LinearAlgebra.Isomorphisms
import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Tactic.Abel

/-! A scalar detector for the feedback equation in Inverse Leibniz IV. -/

namespace Reachability

variable {K U V : Type*} [Field K] [AddCommGroup U] [Module K U]
  [AddCommGroup V] [Module K V]
variable (M : U →ₗ[K] V) (d : V →ₗ[K] K)

/-- A target is reachable precisely when its detector vanishes. -/
theorem reachable_iff (complete : LinearMap.range M = LinearMap.ker d) (y : V) :
    (∃ u, M u = y) ↔ d y = 0 := by
  change y ∈ LinearMap.range M ↔ _
  rw [complete]
  rfl

/-- The quotient by the old controls is the scalar detected by d. -/
noncomputable def detectorEquiv (complete : LinearMap.range M = LinearMap.ker d)
    {c : V} (fresh : d c ≠ 0) : (V ⧸ LinearMap.range M) ≃ₗ[K] K :=
  (Submodule.quotEquivOfEq _ _ complete).trans <|
    d.quotKerEquivOfSurjective (fun k ↦ by
      refine ⟨(k / d c) • c, ?_⟩
      simp [map_smul, smul_eq_mul, fresh])

/-- Every target can be reached after adjoining c. Its new coefficient is unique,
even if several old controls reach the same vector. -/
theorem unique_rescue_coefficient (complete : LinearMap.range M = LinearMap.ker d)
    {c : V} (fresh : d c ≠ 0) (y : V) :
    ∃! a : K, ∃ u, M u + a • c = y := by
  have residual : d (y - (d y / d c) • c) = 0 := by
    simp [map_smul, smul_eq_mul, fresh]
  obtain ⟨u, hu⟩ := (reachable_iff M d complete _).2 residual
  refine ⟨d y / d c, ⟨u, by rw [hu]; abel⟩, ?_⟩
  rintro a ⟨v, hv⟩
  have zero := (reachable_iff M d complete (M v)).1 ⟨v, rfl⟩
  apply (eq_div_iff fresh).2
  simpa [map_add, map_smul, smul_eq_mul, zero] using congrArg d hv

/-- Conversely, a single fresh column reaches every target only when the old
controls fill the entire detector kernel. -/
theorem rescue_iff_complete (invisible : LinearMap.range M ≤ LinearMap.ker d)
    {c : V} (fresh : d c ≠ 0) :
    (∀ y : V, ∃ (a : K) (u : U), M u + a • c = y) ↔
      LinearMap.range M = LinearMap.ker d := by
  constructor
  · intro rescue
    refine le_antisymm invisible ?_
    intro y hy
    obtain ⟨a, u, hu⟩ := rescue y
    have old : d (M u) = 0 := invisible ⟨u, rfl⟩
    have target : d y = 0 := hy
    have ha : a * d c = 0 := by
      simpa [map_add, map_smul, smul_eq_mul, old, target] using congrArg d hu
    obtain rfl := (mul_eq_zero.mp ha).resolve_right fresh
    exact ⟨u, by simpa using hu⟩
  · intro complete y
    exact (unique_rescue_coefficient M d complete fresh y).exists

/-- Nonzero rescalings have the same reachable space. -/
theorem range_rescale (t : K) (ht : t ≠ 0) :
    LinearMap.range (t • M) = LinearMap.range M := by
  ext y
  constructor
  · rintro ⟨u, rfl⟩
    exact ⟨t • u, by simp⟩
  · rintro ⟨u, rfl⟩
    exact ⟨t⁻¹ • u, by simp [smul_smul, ht]⟩

/-- Evaluating on a single nonzero output distinguishes all of those maps. -/
theorem rescale_injective {u : U} (hu : M u ≠ 0) :
    Function.Injective (fun t : K ↦ t • M) := by
  intro s t h
  have eq : s • M u = t • M u := congrArg (fun f : U →ₗ[K] V ↦ f u) h
  have hz : (s - t) • M u = 0 := by rw [sub_smul, eq, sub_self]
  exact sub_eq_zero.mp ((smul_eq_zero.mp hz).resolve_right hu)

open Polynomial

/-- Adding a multiple of a modulus that vanishes at z preserves contact at z. -/
theorem contact_of_representative (z : K) {p : K[X]} (hp : p.eval z = 0)
    (r h : K[X]) : (r + p * h).eval z = r.eval z := by
  simp [hp]

/-- At full reachability even the yes/no question of vanishing at z cannot be
decoded from the cokernel. The witnesses are 1 and X - z. -/
theorem no_contact_decoder (full : Function.Surjective M) (z : K)
    (encode : K[X] → V ⧸ LinearMap.range M) :
    ¬ ∃ decode : (V ⧸ LinearMap.range M) → Prop,
      ∀ r : K[X], decode (encode r) ↔ r.eval z = 0 := by
  have : Subsingleton (V ⧸ LinearMap.range M) :=
    Submodule.Quotient.subsingleton_iff.mpr (LinearMap.range_eq_top.mpr full)
  rintro ⟨decode, reads⟩
  have yes := (reads (X - C z)).2 (by simp)
  rw [Subsingleton.elim (encode (X - C z)) (encode 1)] at yes
  simpa using (reads 1).1 yes

end Reachability
