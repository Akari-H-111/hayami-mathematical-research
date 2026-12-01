import InfoTop.ResponseCore

/-! Corollaries: full seed space, and marks fixing the seed. -/

namespace InfoTop

variable {R : Type*} [Ring R] {H T : Type*} [AddCommGroup H] [Module R H]
  [AddCommGroup T] [Module R T] {ι : Type*}

theorem response_id (g : ι → Module.End R T) :
    response g (LinearMap.id : T →ₗ[R] T) = ⊤ :=
  top_le_iff.mp (by
    intro v _
    exact seed_le_response g LinearMap.id ⟨v, rfl⟩)

/-- If the seed space is the whole section space `H⁰(A)`, the response is the image
of the connecting map: equivariant marks never produce growth. -/
theorem response_full_seed (G : ι → Module.End R H) (g : ι → Module.End R T)
    (δ : T →ₗ[R] H) (hδ : ∀ i, G i ∘ₗ δ = δ ∘ₗ g i) :
    response G δ = LinearMap.range δ := by
  have h := response_of_intertwine G g δ hδ LinearMap.id
  rw [LinearMap.comp_id, response_id, Submodule.map_top] at h
  exact h

/-- Marks that fix every seed vector produce no growth. -/
theorem response_of_fixed (G : ι → Module.End R H) (σ : T →ₗ[R] H)
    (hfix : ∀ i, G i ∘ₗ σ = σ) : response G σ = LinearMap.range σ := by
  apply response_full_seed G (fun _ => LinearMap.id) σ
  intro i
  rw [hfix i, LinearMap.comp_id]

end InfoTop
