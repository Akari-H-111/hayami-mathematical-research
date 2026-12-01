import InfoTop.ResponseCore
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas

/-!
# The response iteration `N^(r)`

`N^(0) = range σ` and `N^(r+1) = N^(r) ⊔ Σ_i G_i(N^(r))`.

* `iSup_responseIter`: over any ring, `⨆ r, N^(r)` is the minimal marked response.
* `response_eq_of_stable`: one equal step `N^(r+1) = N^(r)` means `N^(r)` is the response.
* `responseIter_finrank_lt`: over a division ring, every strict step raises the dimension.
* `response_eq_responseIter_finrank`: in finite dimension the iteration stops within
  `finrank H - finrank (range σ)` strict steps: `response = N^(finrank H - finrank (range σ))`.
-/

namespace InfoTop

section Ring

variable {R : Type*} [Ring R] {H S : Type*} [AddCommGroup H] [Module R H]
  [AddCommGroup S] [Module R S] {ι : Type*}

/-- The iteration `N^(r)`. -/
def responseIter (G : ι → Module.End R H) (σ : S →ₗ[R] H) : ℕ → Submodule R H
  | 0 => LinearMap.range σ
  | r + 1 => responseIter G σ r ⊔ ⨆ i, (responseIter G σ r).map (G i)

theorem responseIter_zero (G : ι → Module.End R H) (σ : S →ₗ[R] H) :
    responseIter G σ 0 = LinearMap.range σ := rfl

theorem responseIter_le_succ (G : ι → Module.End R H) (σ : S →ₗ[R] H) (r : ℕ) :
    responseIter G σ r ≤ responseIter G σ (r + 1) :=
  le_sup_left

theorem mark_mem_responseIter_succ (G : ι → Module.End R H) (σ : S →ₗ[R] H) {r : ℕ}
    (i : ι) {v : H} (hv : v ∈ responseIter G σ r) : G i v ∈ responseIter G σ (r + 1) :=
  Submodule.mem_sup_right (Submodule.mem_iSup_of_mem i (Submodule.mem_map_of_mem hv))

theorem responseIter_mono (G : ι → Module.End R H) (σ : S →ₗ[R] H) :
    Monotone (responseIter G σ) :=
  monotone_nat_of_le_succ (responseIter_le_succ G σ)

theorem responseIter_le_response (G : ι → Module.End R H) (σ : S →ₗ[R] H) (r : ℕ) :
    responseIter G σ r ≤ response G σ := by
  induction r with
  | zero => exact seed_le_response G σ
  | succ r ih =>
    refine sup_le ih (iSup_le fun i => Submodule.map_le_iff_le_comap.mpr fun v hv => ?_)
    exact response_invariant G σ i v (ih hv)

/-- The supremum of the iteration is the minimal marked response. -/
theorem iSup_responseIter (G : ι → Module.End R H) (σ : S →ₗ[R] H) :
    ⨆ r, responseIter G σ r = response G σ := by
  have hdir : Directed (· ≤ ·) (responseIter G σ) := (responseIter_mono G σ).directed_le
  refine le_antisymm (iSup_le (responseIter_le_response G σ)) (response_le G σ ?_ ?_)
  · exact le_iSup (responseIter G σ) 0
  · intro i v hv
    obtain ⟨r, hr⟩ := (Submodule.mem_iSup_of_directed _ hdir).mp hv
    exact (Submodule.mem_iSup_of_directed _ hdir).mpr
      ⟨r + 1, mark_mem_responseIter_succ G σ i hr⟩

/-- If one step does not grow, the iteration has reached the response. -/
theorem response_eq_of_stable (G : ι → Module.End R H) (σ : S →ₗ[R] H) {r : ℕ}
    (h : responseIter G σ (r + 1) = responseIter G σ r) :
    response G σ = responseIter G σ r := by
  refine le_antisymm (response_le G σ ?_ ?_) (responseIter_le_response G σ r)
  · exact responseIter_mono G σ (Nat.zero_le r)
  · intro i v hv
    rw [← h]
    exact mark_mem_responseIter_succ G σ i hv

end Ring

section DivisionRing

variable {K : Type*} [DivisionRing K] {H S : Type*} [AddCommGroup H] [Module K H]
  [AddCommGroup S] [Module K S] {ι : Type*}

/-- Every strict step raises the dimension by at least one. -/
theorem responseIter_finrank_lt [FiniteDimensional K H] (G : ι → Module.End K H)
    (σ : S →ₗ[K] H) {r : ℕ} (h : responseIter G σ r < responseIter G σ (r + 1)) :
    Module.finrank K (responseIter G σ r) < Module.finrank K (responseIter G σ (r + 1)) :=
  Submodule.finrank_lt_finrank_of_lt h

/-- Termination: the iteration reaches the response within
`finrank H - finrank (range σ)` strict steps. -/
theorem response_eq_responseIter_finrank [FiniteDimensional K H] (G : ι → Module.End K H)
    (σ : S →ₗ[K] H) :
    response G σ =
      responseIter G σ (Module.finrank K H - Module.finrank K (LinearMap.range σ)) := by
  set N := responseIter G σ
  have key : ∀ r, (∃ s ≤ r, N (s + 1) = N s) ∨
      Module.finrank K (LinearMap.range σ) + r ≤ Module.finrank K (N r) := by
    intro r
    induction r with
    | zero => exact Or.inr le_rfl
    | succ r ih =>
      rcases ih with ⟨s, hs, h⟩ | h
      · exact Or.inl ⟨s, Nat.le_succ_of_le hs, h⟩
      · by_cases heq : N (r + 1) = N r
        · exact Or.inl ⟨r, Nat.le_succ r, heq⟩
        · right
          have hlt : N r < N (r + 1) :=
            lt_of_le_of_ne (responseIter_le_succ G σ r) (Ne.symm heq)
          have : Module.finrank K (N r) < Module.finrank K (N (r + 1)) :=
            responseIter_finrank_lt G σ hlt
          omega
  set D := Module.finrank K H - Module.finrank K (LinearMap.range σ)
  refine le_antisymm ?_ (responseIter_le_response G σ D)
  rcases key D with ⟨s, hs, h⟩ | h
  · rw [response_eq_of_stable G σ h]
    exact responseIter_mono G σ hs
  · have hle : Module.finrank K (LinearMap.range σ) ≤ Module.finrank K H :=
      Submodule.finrank_le _
    have htop : N D = ⊤ :=
      Submodule.eq_top_of_finrank_eq (le_antisymm (Submodule.finrank_le _) (by omega))
    rw [htop]
    exact le_top

end DivisionRing

end InfoTop
