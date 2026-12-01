import Mathlib.LinearAlgebra.Span.Basic
import Mathlib.Algebra.Module.Submodule.Map

/-!
# Minimal marked response (prototype)

`response G σ` is the smallest submodule containing the range of the seed map `σ`
and invariant under every mark `G i`.  Field-free: any ring, so `𝔽₂` examples fit.
-/

namespace InfoTop

variable {R : Type*} [Ring R] {H S : Type*} [AddCommGroup H] [Module R H]
  [AddCommGroup S] [Module R S] {ι : Type*}

/-- Invariance of a submodule under an indexed family of endomorphisms. -/
def IsMarkInvariant (G : ι → Module.End R H) (N : Submodule R H) : Prop :=
  ∀ i, ∀ v ∈ N, G i v ∈ N

/-- The minimal marked response. -/
def response (G : ι → Module.End R H) (σ : S →ₗ[R] H) : Submodule R H :=
  sInf {N | LinearMap.range σ ≤ N ∧ IsMarkInvariant G N}

theorem seed_le_response (G : ι → Module.End R H) (σ : S →ₗ[R] H) :
    LinearMap.range σ ≤ response G σ :=
  le_sInf fun _ hN => hN.1

theorem response_invariant (G : ι → Module.End R H) (σ : S →ₗ[R] H) :
    IsMarkInvariant G (response G σ) := by
  intro i v hv
  simp only [response, Submodule.mem_sInf, Set.mem_ofPred_eq] at hv ⊢
  exact fun N hN => hN.2 i v (hv N hN)

theorem response_le (G : ι → Module.End R H) (σ : S →ₗ[R] H) {N : Submodule R H}
    (hseed : LinearMap.range σ ≤ N) (hinv : IsMarkInvariant G N) :
    response G σ ≤ N :=
  sInf_le ⟨hseed, hinv⟩

/-- Equivariant collapse: if the marks are intertwined through the connecting map with
endomorphisms `g` of the full section space, the response is the image of the
response generated upstairs. -/
theorem response_of_intertwine {T : Type*} [AddCommGroup T] [Module R T]
    (G : ι → Module.End R H) (g : ι → Module.End R T) (δ : T →ₗ[R] H)
    (hδ : ∀ i, G i ∘ₗ δ = δ ∘ₗ g i) (ι₀ : S →ₗ[R] T) :
    response G (δ ∘ₗ ι₀) = (response g ι₀).map δ := by
  apply le_antisymm
  · apply response_le
    · rintro _ ⟨s, rfl⟩
      exact Submodule.mem_map_of_mem (seed_le_response g ι₀ ⟨s, rfl⟩)
    · rintro i _ ⟨w, hw, rfl⟩
      have h := congrArg (fun f => f w) (hδ i)
      simp only [LinearMap.comp_apply] at h
      rw [h]
      exact Submodule.mem_map_of_mem (response_invariant g ι₀ i w hw)
  · rw [Submodule.map_le_iff_le_comap]
    apply response_le
    · rintro _ ⟨s, rfl⟩
      exact seed_le_response G (δ ∘ₗ ι₀) ⟨s, rfl⟩
    · intro i w hw
      have h := congrArg (fun f => f w) (hδ i)
      simp only [LinearMap.comp_apply] at h
      show δ (g i w) ∈ response G (δ ∘ₗ ι₀)
      rw [← h]
      exact response_invariant G _ i _ hw

end InfoTop
