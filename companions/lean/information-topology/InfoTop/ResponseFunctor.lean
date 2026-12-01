import InfoTop.ResponseCollapse
import InfoTop.ResponseIteration
import Mathlib.LinearAlgebra.Quotient.Basic
import Mathlib.LinearAlgebra.Span.Basic
import Mathlib.Data.ZMod.Defs
import Mathlib.Data.Fin.VecNotation
import Mathlib.Data.Fintype.Pi

/-!
# Descent to `Z ⧸ B` and functoriality of the response

* `descend`: a mark `F` with `F(B) ⊆ B` descends to `Z ⧸ B` through `Submodule.mapQ`.
* `response_descend`: the response downstairs is the image of the response upstairs.
* `comap_response_descend`: its preimage in `Z` is `B ⊔ response F σ`.
* `response_descend_seed_indep`: seeds that agree modulo `B` give the same response.
* `IsStrict`, `responseMap`: strict morphisms (intertwining the marks, seed image inside the
  target seed image) send the response into the response. `responseMap_id` and
  `responseMap_comp` are the functor laws. `response_map_eq` gives equality when the target
  seed is the image of the source seed.
* The `𝔽₂` witness of the legacy growth example: `Z = 𝔽₂³`, `B = ⟨(0,0,1)⟩`,
  seed `s ↦ (s,0,0)`, mark `G(x,y,z) = (0,x,0)`. Then `N^(0) ⊊ N^(1) = Z ⧸ B`. The finite
  check `ex_e1_not_seed_mod_B` is closed by `decide`.
-/

namespace InfoTop

section General

variable {R : Type*} [Ring R] {Z S : Type*} [AddCommGroup Z] [Module R Z]
  [AddCommGroup S] [Module R S] {ι : Type*}

/-- The marks preserve the boundary subspace `B`. -/
def PreservesBoundary (F : ι → Module.End R Z) (B : Submodule R Z) : Prop :=
  ∀ i, B ≤ B.comap (F i)

/-- The descended marks on `Z ⧸ B`. -/
def descend (F : ι → Module.End R Z) (B : Submodule R Z) (hF : PreservesBoundary F B) :
    ι → Module.End R (Z ⧸ B) :=
  fun i => B.mapQ B (F i) (hF i)

theorem descend_comp_mkQ (F : ι → Module.End R Z) (B : Submodule R Z)
    (hF : PreservesBoundary F B) (i : ι) : descend F B hF i ∘ₗ B.mkQ = B.mkQ ∘ₗ F i :=
  Submodule.mapQ_mkQ B B (F i)

/-- The descended response is the image of the response in `Z`. -/
theorem response_descend (F : ι → Module.End R Z) (B : Submodule R Z)
    (hF : PreservesBoundary F B) (σ : S →ₗ[R] Z) :
    response (descend F B hF) (B.mkQ ∘ₗ σ) = (response F σ).map B.mkQ :=
  response_of_intertwine (descend F B hF) F B.mkQ (descend_comp_mkQ F B hF) σ

/-- The preimage of the descended response is `B ⊔ response F σ`. -/
theorem comap_response_descend (F : ι → Module.End R Z) (B : Submodule R Z)
    (hF : PreservesBoundary F B) (σ : S →ₗ[R] Z) :
    (response (descend F B hF) (B.mkQ ∘ₗ σ)).comap B.mkQ = B ⊔ response F σ := by
  rw [response_descend, Submodule.comap_map_mkQ]

/-- Seed independence modulo `B`. -/
theorem response_descend_seed_indep (F : ι → Module.End R Z) (B : Submodule R Z)
    (hF : PreservesBoundary F B) (σ σ' : S →ₗ[R] Z) (h : ∀ s, σ s - σ' s ∈ B) :
    response (descend F B hF) (B.mkQ ∘ₗ σ) = response (descend F B hF) (B.mkQ ∘ₗ σ') := by
  congr 1
  ext s
  simpa [Submodule.Quotient.eq] using h s

variable {H H' H'' S' S'' : Type*} [AddCommGroup H] [Module R H] [AddCommGroup H'] [Module R H']
  [AddCommGroup H''] [Module R H''] [AddCommGroup S'] [Module R S'] [AddCommGroup S'']
  [Module R S'']

/-- A strict morphism of marked data: it intertwines the marks and sends the seed image
into the target seed image. -/
def IsStrict (G : ι → Module.End R H) (σ : S →ₗ[R] H) (G' : ι → Module.End R H')
    (σ' : S' →ₗ[R] H') (Φ : H →ₗ[R] H') : Prop :=
  (∀ i, Φ ∘ₗ G i = G' i ∘ₗ Φ) ∧ LinearMap.range (Φ ∘ₗ σ) ≤ LinearMap.range σ'

theorem isStrict_id (G : ι → Module.End R H) (σ : S →ₗ[R] H) :
    IsStrict G σ G σ LinearMap.id :=
  ⟨fun i => by rw [LinearMap.id_comp, LinearMap.comp_id], by rw [LinearMap.id_comp]⟩

theorem isStrict_comp {G : ι → Module.End R H} {σ : S →ₗ[R] H} {G' : ι → Module.End R H'}
    {σ' : S' →ₗ[R] H'} {G'' : ι → Module.End R H''} {σ'' : S'' →ₗ[R] H''}
    {Φ : H →ₗ[R] H'} {Ψ : H' →ₗ[R] H''} (hΦ : IsStrict G σ G' σ' Φ)
    (hΨ : IsStrict G' σ' G'' σ'' Ψ) : IsStrict G σ G'' σ'' (Ψ ∘ₗ Φ) := by
  refine ⟨fun i => ?_, ?_⟩
  · rw [LinearMap.comp_assoc, hΦ.1 i, ← LinearMap.comp_assoc, hΨ.1 i, LinearMap.comp_assoc]
  · rintro _ ⟨s, rfl⟩
    obtain ⟨s', hs'⟩ := hΦ.2 ⟨s, rfl⟩
    obtain ⟨s'', hs''⟩ := hΨ.2 ⟨s', rfl⟩
    refine ⟨s'', ?_⟩
    simp only [LinearMap.comp_apply] at hs' hs'' ⊢
    rw [hs'', hs']

/-- Equality case: the image of the response is the response of the image seed. -/
theorem response_map_eq (G : ι → Module.End R H) (G' : ι → Module.End R H')
    (Φ : H →ₗ[R] H') (hΦ : ∀ i, Φ ∘ₗ G i = G' i ∘ₗ Φ) (σ : S →ₗ[R] H) :
    (response G σ).map Φ = response G' (Φ ∘ₗ σ) :=
  (response_of_intertwine G' G Φ (fun i => (hΦ i).symm) σ).symm

/-- A strict morphism sends the response into the target response. -/
theorem response_map_le {G : ι → Module.End R H} {σ : S →ₗ[R] H} {G' : ι → Module.End R H'}
    {σ' : S' →ₗ[R] H'} {Φ : H →ₗ[R] H'} (hΦ : IsStrict G σ G' σ' Φ) :
    (response G σ).map Φ ≤ response G' σ' := by
  rw [response_map_eq G G' Φ hΦ.1 σ]
  exact response_le G' (Φ ∘ₗ σ) (hΦ.2.trans (seed_le_response G' σ'))
    (response_invariant G' σ')

/-- The map of responses induced by a strict morphism. -/
def responseMap {G : ι → Module.End R H} {σ : S →ₗ[R] H} {G' : ι → Module.End R H'}
    {σ' : S' →ₗ[R] H'} {Φ : H →ₗ[R] H'} (hΦ : IsStrict G σ G' σ' Φ) :
    response G σ →ₗ[R] response G' σ' :=
  Φ.restrict fun _ hv => response_map_le hΦ (Submodule.mem_map_of_mem hv)

theorem responseMap_id (G : ι → Module.End R H) (σ : S →ₗ[R] H) :
    responseMap (isStrict_id G σ) = LinearMap.id := by
  ext
  rfl

theorem responseMap_comp {G : ι → Module.End R H} {σ : S →ₗ[R] H}
    {G' : ι → Module.End R H'} {σ' : S' →ₗ[R] H'} {G'' : ι → Module.End R H''}
    {σ'' : S'' →ₗ[R] H''} {Φ : H →ₗ[R] H'} {Ψ : H' →ₗ[R] H''}
    (hΦ : IsStrict G σ G' σ' Φ) (hΨ : IsStrict G' σ' G'' σ'' Ψ) :
    responseMap (isStrict_comp hΦ hΨ) = responseMap hΨ ∘ₗ responseMap hΦ := by
  ext
  rfl

end General

/-! ## The `𝔽₂` growth witness -/

section Witness

/-- `Z = 𝔽₂³`. -/
abbrev ExZ := Fin 3 → ZMod 2

/-- The mark `G(x, y, z) = (0, x, 0)`. -/
def exMark : Module.End (ZMod 2) ExZ where
  toFun v := ![0, v 0, 0]
  map_add' v w := by
    funext i
    fin_cases i <;> simp
  map_smul' a v := by
    funext i
    fin_cases i <;> simp

/-- The single mark, indexed by `Unit`. -/
def exMarks : Unit → Module.End (ZMod 2) ExZ := fun _ => exMark

/-- `B = ⟨(0, 0, 1)⟩`. -/
def exB : Submodule (ZMod 2) ExZ := Submodule.span (ZMod 2) {![0, 0, 1]}

/-- The seed `s ↦ (s, 0, 0)`. -/
def exSeed : ZMod 2 →ₗ[ZMod 2] ExZ := LinearMap.toSpanSingleton (ZMod 2) ExZ ![1, 0, 0]

theorem ex_preservesBoundary : PreservesBoundary exMarks exB := by
  intro _ v hv
  obtain ⟨a, rfl⟩ := Submodule.mem_span_singleton.mp hv
  show exMark (a • ![0, 0, 1]) ∈ exB
  rw [map_smul]
  have h0 : exMark ![0, 0, 1] = 0 := by decide
  rw [h0, smul_zero]
  exact exB.zero_mem

/-- The finite check behind strict growth: no seed vector is congruent to `(0,1,0)` modulo
`B`. Proved by `decide`. -/
theorem ex_e1_not_seed_mod_B :
    ¬ ∃ s a : ZMod 2, a • (![0, 0, 1] : ExZ) = s • ![1, 0, 0] - ![0, 1, 0] := by
  decide

/-- `N^(0) ≠ Z ⧸ B`: the class of `(0,1,0)` is not in the seed image. -/
theorem ex_responseIter_zero_ne_top :
    responseIter (descend exMarks exB ex_preservesBoundary) (exB.mkQ ∘ₗ exSeed) 0 ≠ ⊤ := by
  intro h
  have hmem : exB.mkQ ![0, 1, 0] ∈
      responseIter (descend exMarks exB ex_preservesBoundary) (exB.mkQ ∘ₗ exSeed) 0 := by
    rw [h]
    trivial
  obtain ⟨s, hs⟩ := hmem
  simp only [LinearMap.comp_apply, Submodule.mkQ_apply, Submodule.Quotient.eq] at hs
  obtain ⟨a, ha⟩ := Submodule.mem_span_singleton.mp hs
  exact ex_e1_not_seed_mod_B ⟨s, a, by simpa [exSeed] using ha⟩

/-- `N^(1) = Z ⧸ B`. -/
theorem ex_responseIter_one_eq_top :
    responseIter (descend exMarks exB ex_preservesBoundary) (exB.mkQ ∘ₗ exSeed) 1 = ⊤ := by
  set N := responseIter (descend exMarks exB ex_preservesBoundary) (exB.mkQ ∘ₗ exSeed)
  have h0 : exB.mkQ ![1, 0, 0] ∈ N 1 :=
    responseIter_le_succ _ _ 0 ⟨1, by simp [exSeed]⟩
  have h1 : exB.mkQ ![0, 1, 0] ∈ N 1 := by
    have hs : (exB.mkQ ∘ₗ exSeed) 1 ∈ N 0 := ⟨1, rfl⟩
    have h := mark_mem_responseIter_succ (descend exMarks exB ex_preservesBoundary)
      (exB.mkQ ∘ₗ exSeed) (r := 0) () hs
    have e : descend exMarks exB ex_preservesBoundary () ((exB.mkQ ∘ₗ exSeed) 1)
        = exB.mkQ ![0, 1, 0] := by
      simp only [descend, LinearMap.comp_apply, Submodule.mkQ_apply, Submodule.mapQ_apply]
      rfl
    rwa [e] at h
  have h2 : exB.mkQ ![0, 0, 1] = 0 :=
    (Submodule.Quotient.mk_eq_zero exB).mpr (Submodule.subset_span rfl)
  rw [eq_top_iff]
  rintro q -
  obtain ⟨v, rfl⟩ := Submodule.Quotient.mk_surjective exB q
  have hv : v = v 0 • ![1, 0, 0] + v 1 • ![0, 1, 0] + v 2 • ![0, 0, 1] := by
    funext i
    fin_cases i <;> simp
  have : exB.mkQ v ∈ N 1 := by
    rw [hv, map_add, map_add, map_smul, map_smul, map_smul, h2, smul_zero, add_zero]
    exact (N 1).add_mem ((N 1).smul_mem _ h0) ((N 1).smul_mem _ h1)
  exact this

/-- Strict growth in the witness: `N^(0) ⊊ N^(1) = response = Z ⧸ B`. -/
theorem ex_strict_growth :
    responseIter (descend exMarks exB ex_preservesBoundary) (exB.mkQ ∘ₗ exSeed) 0
      < response (descend exMarks exB ex_preservesBoundary) (exB.mkQ ∘ₗ exSeed) ∧
    response (descend exMarks exB ex_preservesBoundary) (exB.mkQ ∘ₗ exSeed) = ⊤ := by
  have htop : response (descend exMarks exB ex_preservesBoundary) (exB.mkQ ∘ₗ exSeed) = ⊤ :=
    top_le_iff.mp (ex_responseIter_one_eq_top ▸ responseIter_le_response _ _ 1)
  exact ⟨lt_of_le_of_ne (responseIter_le_response _ _ 0)
    (htop ▸ ex_responseIter_zero_ne_top), htop⟩

end Witness

end InfoTop
