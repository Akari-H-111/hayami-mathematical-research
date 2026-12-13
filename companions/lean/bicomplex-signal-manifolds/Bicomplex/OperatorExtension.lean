import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Analysis.Normed.Operator.Compact.FiniteDimension
import Mathlib.Analysis.Normed.Operator.Banach
import Mathlib.LinearAlgebra.LinearPMap

namespace Bicomplex

noncomputable section

open scoped InnerProductSpace ComplexConjugate
open ContinuousLinearMap

variable {D H K : Type*}
  [NormedAddCommGroup D] [NormedSpace ℂ D]
  [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
  [NormedAddCommGroup K] [InnerProductSpace ℂ K] [CompleteSpace K]

structure PointTraceReference (D H K : Type*) [NormedAddCommGroup D] [NormedSpace ℂ D]
    [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [NormedAddCommGroup K] [InnerProductSpace ℂ K] where
  embed : D →L[ℂ] H
  action : D →L[ℂ] H
  trace : D →L[ℂ] K
  embed_injective : Function.Injective embed
  symmetric : ∀ u v, ⟪action u, embed v⟫_ℂ = ⟪embed u, action v⟫_ℂ
  trace_surjective : Function.Surjective trace
  dense_restriction : DenseRange (fun u : trace.ker => embed u)

variable (A : PointTraceReference D H K)

def pointTraceShift (z : ℂ) : D →L[ℂ] H :=
  A.action - z • A.embed

def PointTraceResolvent (z : ℂ) :=
  {R : H ≃L[ℂ] D // R.symm.toContinuousLinearMap = pointTraceShift A z}

def pointTraceDomainResolvent {z : ℂ} (R : PointTraceResolvent A z) : H →L[ℂ] D :=
  R.val.toContinuousLinearMap

omit [CompleteSpace H] [CompleteSpace K] in
private theorem shift_apply {z : ℂ} (u : D) :
    pointTraceShift A z u = A.action u - z • A.embed u := rfl

omit [CompleteSpace H] [CompleteSpace K] in
private theorem inv_shift {z : ℂ} (R : PointTraceResolvent A z) (u : D) :
    pointTraceDomainResolvent A R (pointTraceShift A z u) = u := by
  rw [← R.property]
  exact R.val.apply_symm_apply u

omit [CompleteSpace H] [CompleteSpace K] in
private theorem shift_inv {z : ℂ} (R : PointTraceResolvent A z) (f : H) :
    pointTraceShift A z (pointTraceDomainResolvent A R f) = f := by
  rw [← R.property]
  exact R.val.symm_apply_apply f

def pointTraceComposed {z : ℂ} (R : PointTraceResolvent A z) : H →L[ℂ] K :=
  A.trace.comp (pointTraceDomainResolvent A R)

def pointTraceGreen {z : ℂ} (R : PointTraceResolvent A z) : K →L[ℂ] H :=
  (pointTraceComposed A R).adjoint

omit [CompleteSpace H] [CompleteSpace K] in
private theorem trace_comp_surjective {z : ℂ} (R : PointTraceResolvent A z) :
    Function.Surjective (pointTraceComposed A R) :=
  A.trace_surjective.comp R.val.surjective

theorem pointTrace_green_pairing {z : ℂ} (R : PointTraceResolvent A z) (u : D) (a : K) :
    ⟪pointTraceShift A z u, pointTraceGreen A R a⟫_ℂ = ⟪A.trace u, a⟫_ℂ := by
  rw [pointTraceGreen, adjoint_inner_right, pointTraceComposed, comp_apply, inv_shift]

theorem pointTrace_green_injective {z : ℂ} (R : PointTraceResolvent A z) :
    Function.Injective (pointTraceGreen A R) := by
  apply (pointTraceGreen A R).toLinearMap.ker_eq_bot.mp
  rw [Submodule.eq_bot_iff]
  intro a ha
  change pointTraceGreen A R a = 0 at ha
  obtain ⟨u, hu⟩ := A.trace_surjective a
  have h := pointTrace_green_pairing A R u a
  rw [ha, inner_zero_right, hu] at h
  exact inner_self_eq_zero.mp h.symm

def pointTraceAdjointPair (x y : H) : Prop :=
  ∀ u : A.trace.ker, ⟪A.action u, x⟫_ℂ = ⟪A.embed u, y⟫_ℂ

omit [CompleteSpace H] [CompleteSpace K] in
private theorem adjointPair_regular (u : D) :
    pointTraceAdjointPair A (A.embed u) (A.action u) :=
  fun v => A.symmetric v u

private theorem adjointPair_green {z : ℂ} (Rbar : PointTraceResolvent A (conj z)) (a : K) :
    pointTraceAdjointPair A (pointTraceGreen A Rbar a) (z • pointTraceGreen A Rbar a) := by
  intro u
  have h := pointTrace_green_pairing A Rbar u.val a
  have hu : A.trace u.val = 0 := u.property
  rw [hu, inner_zero_left, shift_apply, inner_sub_left, inner_smul_left,
    Complex.conj_conj z, sub_eq_zero] at h
  rwa [inner_smul_right]

omit [CompleteSpace H] [CompleteSpace K] in
private theorem adjointPair_unique {x y y' : H} (h : pointTraceAdjointPair A x y)
    (h' : pointTraceAdjointPair A x y') : y = y' := by
  apply sub_eq_zero.mp
  apply A.dense_restriction.eq_zero_of_inner_right ℂ
  intro u
  rw [inner_sub_right, ← h u, ← h' u, sub_self]

private theorem adjoint_closed_range_of_surjective (T : H →L[ℂ] K)
    (hs : Function.Surjective T) : IsClosed (T.adjoint.range : Set H) := by
  obtain ⟨S, _⟩ := T.exists_nonlinearRightInverse_of_surjective (T.range_eq_top_of_surjective hs)
  suffices AntilipschitzWith S.nnnorm T.adjoint from
    this.isClosed_range T.adjoint.uniformContinuous
  apply T.adjoint.antilipschitz_of_bound
  intro y
  by_cases hy : y = 0
  · simp [hy]
  apply le_of_mul_le_mul_left _ (norm_pos_iff.mpr hy)
  calc
    ‖y‖ * ‖y‖ = ‖⟪y, y⟫_ℂ‖ := by
      rw [inner_self_eq_norm_sq_to_K, norm_pow]
      simp [pow_two]
    _ = ‖⟪S y, T.adjoint y⟫_ℂ‖ := by rw [adjoint_inner_right, S.right_inv]
    _ ≤ ‖S y‖ * ‖T.adjoint y‖ := norm_inner_le_norm _ _
    _ ≤ S.nnnorm * ‖y‖ * ‖T.adjoint y‖ :=
      mul_le_mul_of_nonneg_right (S.bound y) (norm_nonneg _)
    _ = ‖y‖ * (S.nnnorm * ‖T.adjoint y‖) := by rw [mul_assoc, mul_left_comm]

theorem pointTrace_defect_eq_range {z : ℂ}
    (Rbar : PointTraceResolvent A (conj z)) (x : H) :
    pointTraceAdjointPair A x (z • x) ↔ x ∈ (pointTraceGreen A Rbar).range := by
  constructor
  · intro hx
    have hc : IsClosed ((pointTraceGreen A Rbar).range : Set H) :=
      adjoint_closed_range_of_surjective _ (trace_comp_surjective A Rbar)
    have he : (pointTraceComposed A Rbar).kerᗮ = (pointTraceGreen A Rbar).range := by
      rw [ContinuousLinearMap.orthogonal_ker, ← pointTraceGreen, hc.submodule_topologicalClosure_eq]
    rw [← he, Submodule.mem_orthogonal]
    intro f hf
    have hu : A.trace (pointTraceDomainResolvent A Rbar f) = 0 := hf
    have h := hx ⟨_, hu⟩
    rw [← shift_inv A Rbar f, shift_apply, inner_sub_left, inner_smul_left,
      Complex.conj_conj z, h, inner_smul_right, sub_self]
  · rintro ⟨a, rfl⟩
    exact adjointPair_green A Rbar a

variable {η : ℝ}

private def realConjugateResolvent (Rη : PointTraceResolvent A (η : ℂ)) :
    PointTraceResolvent A (conj (η : ℂ)) :=
  ⟨Rη.val, by rw [Complex.conj_ofReal]; exact Rη.property⟩

private theorem adjointPair_green_real (Rη : PointTraceResolvent A (η : ℂ)) (a : K) :
    pointTraceAdjointPair A (pointTraceGreen A Rη a) ((η : ℂ) • pointTraceGreen A Rη a) :=
  adjointPair_green A (realConjugateResolvent A Rη) a

def pointTraceEmbed (Rη : PointTraceResolvent A (η : ℂ)) : D × K →L[ℂ] H :=
  A.embed.coprod (pointTraceGreen A Rη)

def pointTraceAction (Rη : PointTraceResolvent A (η : ℂ)) : D × K →L[ℂ] H :=
  A.action.coprod ((η : ℂ) • pointTraceGreen A Rη)

private theorem adjointPair_coordinates (Rη : PointTraceResolvent A (η : ℂ)) (p : D × K) :
    pointTraceAdjointPair A (pointTraceEmbed A Rη p) (pointTraceAction A Rη p) := by
  intro u
  simp only [pointTraceEmbed, pointTraceAction, coprod_apply, smul_apply, inner_add_right]
  rw [adjointPair_regular A p.1 u, adjointPair_green_real A Rη p.2 u]

theorem pointTrace_embed_injective (Rη : PointTraceResolvent A (η : ℂ)) :
    Function.Injective (pointTraceEmbed A Rη) := by
  apply (pointTraceEmbed A Rη).toLinearMap.ker_eq_bot.mp
  rw [Submodule.eq_bot_iff]
  intro p hp
  change pointTraceEmbed A Rη p = 0 at hp
  have ha := adjointPair_coordinates A Rη p
  have hzero : pointTraceAdjointPair A 0 0 := by intro u; simp
  rw [hp] at ha
  have hv := adjointPair_unique A ha hzero
  have huv : pointTraceShift A (η : ℂ) p.1 = 0 := by
    simp only [pointTraceEmbed, coprod_apply] at hp
    simp only [pointTraceAction, coprod_apply, smul_apply] at hv
    have hg : pointTraceGreen A Rη p.2 = -A.embed p.1 := eq_neg_of_add_eq_zero_right hp
    rw [hg, smul_neg, ← sub_eq_add_neg] at hv
    exact hv
  have hu : p.1 = 0 := Rη.val.symm.injective (by rw [← Rη.property] at huv; simpa using huv)
  have hk : p.2 = 0 := by
    apply pointTrace_green_injective A Rη
    simpa [pointTraceEmbed, hu] using hp
  exact Prod.ext hu hk

theorem pointTrace_adjoint_coordinates
    (Rη : PointTraceResolvent A (η : ℂ)) (x y : H) :
    pointTraceAdjointPair A x y ↔
      ∃! p : D × K, pointTraceEmbed A Rη p = x ∧ pointTraceAction A Rη p = y := by
  constructor
  · intro h
    let u := pointTraceDomainResolvent A Rη (y - (η : ℂ) • x)
    have hu : A.action u - (η : ℂ) • A.embed u = y - (η : ℂ) • x :=
      shift_inv A Rη _
    have hrem : pointTraceAdjointPair A (x - A.embed u) ((η : ℂ) • (x - A.embed u)) := by
      intro v
      rw [inner_sub_right, h v, adjointPair_regular A u v]
      have hv : y - A.action u = (η : ℂ) • (x - A.embed u) := by
        rw [smul_sub]
        calc
          y - A.action u = (y - (η : ℂ) • x) - (A.action u - (η : ℂ) • A.embed u) +
              ((η : ℂ) • x - (η : ℂ) • A.embed u) := by abel
          _ = _ := by rw [hu, sub_self, zero_add]
      rw [← hv, inner_sub_right]
    obtain ⟨a, ha⟩ := (pointTrace_defect_eq_range A (realConjugateResolvent A Rη) _).mp hrem
    change pointTraceGreen A Rη a = x - A.embed u at ha
    have hx : pointTraceEmbed A Rη (u, a) = x := by
      simp [pointTraceEmbed, ha, add_sub_cancel]
    have hy : pointTraceAction A Rη (u, a) = y := by
      have hc := adjointPair_coordinates A Rη (u, a)
      rw [hx] at hc
      exact adjointPair_unique A hc h
    exact ⟨(u, a), ⟨hx, hy⟩, fun p hp => pointTrace_embed_injective A Rη (hp.1.trans hx.symm)⟩
  · rintro ⟨p, ⟨rfl, rfl⟩, _⟩
    exact adjointPair_coordinates A Rη p

def pointTraceExtensionGraph (Rη : PointTraceResolvent A (η : ℂ)) (Θ : K →L[ℂ] K) :
    Submodule ℂ (H × H) :=
  (A.trace.coprod (-Θ)).ker.map
    ((pointTraceEmbed A Rη).prod (pointTraceAction A Rη)).toLinearMap

private theorem mem_extensionGraph (Rη : PointTraceResolvent A (η : ℂ)) (Θ : K →L[ℂ] K)
    (x y : H) :
    (x, y) ∈ pointTraceExtensionGraph A Rη Θ ↔
      ∃ p : D × K, A.trace p.1 = Θ p.2 ∧
        pointTraceEmbed A Rη p = x ∧ pointTraceAction A Rη p = y := by
  simp [pointTraceExtensionGraph, Submodule.mem_map, sub_eq_zero, ← sub_eq_add_neg]

def pointTraceExtension (Rη : PointTraceResolvent A (η : ℂ)) (Θ : K →L[ℂ] K) :
    H →ₗ.[ℂ] H :=
  (pointTraceExtensionGraph A Rη Θ).toLinearPMap

theorem pointTrace_extension_graph (Rη : PointTraceResolvent A (η : ℂ)) (Θ : K →L[ℂ] K) :
    (pointTraceExtension A Rη Θ).graph = pointTraceExtensionGraph A Rη Θ := by
  apply Submodule.toLinearPMap_graph_eq
  rintro ⟨x, y⟩ h (rfl : x = 0)
  obtain ⟨p, _, hx, hy⟩ := (mem_extensionGraph A Rη Θ 0 y).mp h
  have hp : p = 0 := pointTrace_embed_injective A Rη (by simpa using hx)
  simpa [hp] using hy.symm

def pointTraceWeylLift (Rη : PointTraceResolvent A (η : ℂ)) {z : ℂ}
    (Rz : PointTraceResolvent A z) : K →L[ℂ] D :=
  (z - (η : ℂ)) • (pointTraceDomainResolvent A Rz).comp (pointTraceGreen A Rη)

def pointTraceWeyl (Rη : PointTraceResolvent A (η : ℂ)) {z : ℂ}
    (Rz : PointTraceResolvent A z) : K →L[ℂ] K :=
  A.trace.comp (pointTraceWeylLift A Rη Rz)

private theorem shift_weylLift (Rη : PointTraceResolvent A (η : ℂ)) {z : ℂ}
    (Rz : PointTraceResolvent A z) (a : K) :
    pointTraceShift A z (pointTraceWeylLift A Rη Rz a) =
      (z - (η : ℂ)) • pointTraceGreen A Rη a := by
  simp [pointTraceWeylLift, shift_inv]

theorem pointTrace_green_identity (Rη : PointTraceResolvent A (η : ℂ)) {z : ℂ}
    (Rz : PointTraceResolvent A z) (Rbar : PointTraceResolvent A (conj z)) (a : K) :
    pointTraceGreen A Rbar a =
      pointTraceEmbed A Rη (pointTraceWeylLift A Rη Rz a, a) := by
  have hs (u : D) (v : D) :
      ⟪pointTraceShift A (conj z) u, A.embed v⟫_ℂ =
        ⟪A.embed u, pointTraceShift A z v⟫_ℂ := by
    simp [shift_apply, inner_sub_left, inner_sub_right, inner_smul_left, inner_smul_right,
      A.symmetric]
  apply ext_inner_left ℂ
  intro f
  let u := pointTraceDomainResolvent A Rbar f
  have hf : pointTraceShift A (conj z) u = f := shift_inv A Rbar f
  rw [← hf, pointTrace_green_pairing, pointTraceEmbed, coprod_apply, inner_add_right, hs,
    shift_weylLift, inner_smul_right, shift_apply, inner_sub_left, inner_smul_left,
    Complex.conj_conj z]
  rw [sub_mul]
  have hη := pointTrace_green_pairing A Rη u a
  rw [shift_apply, inner_sub_left, inner_smul_left, Complex.conj_ofReal η] at hη
  rw [← hη]
  ring

private theorem shifted_coordinates (Rη : PointTraceResolvent A (η : ℂ)) {z : ℂ}
    (Rz : PointTraceResolvent A z) (p : D × K) (f : H) :
    pointTraceAction A Rη p = f + z • pointTraceEmbed A Rη p ↔
      p.1 = pointTraceDomainResolvent A Rz f + pointTraceWeylLift A Rη Rz p.2 := by
  have he :
      pointTraceAction A Rη p = f + z • pointTraceEmbed A Rη p ↔
        pointTraceShift A z p.1 = f + (z - (η : ℂ)) • pointTraceGreen A Rη p.2 := by
    simp only [pointTraceEmbed, pointTraceAction, coprod_apply, smul_apply, shift_apply, smul_add,
      sub_smul]
    constructor <;> intro h
    · calc
        A.action p.1 - z • A.embed p.1 =
            (A.action p.1 + (η : ℂ) • pointTraceGreen A Rη p.2) -
              ((η : ℂ) • pointTraceGreen A Rη p.2 + z • A.embed p.1) := by abel
        _ = _ := by rw [h]; abel
    · calc
        A.action p.1 + (η : ℂ) • pointTraceGreen A Rη p.2 =
            (A.action p.1 - z • A.embed p.1) +
              (z • A.embed p.1 + (η : ℂ) • pointTraceGreen A Rη p.2) := by abel
        _ = _ := by rw [h]; abel
  rw [he]
  have hr : pointTraceShift A z (pointTraceDomainResolvent A Rz f +
      pointTraceWeylLift A Rη Rz p.2) = f + (z - (η : ℂ)) • pointTraceGreen A Rη p.2 := by
    rw [map_add, shift_inv, shift_weylLift]
  rw [← hr, ← Rz.property]
  exact Rz.val.symm.injective.eq_iff

theorem pointTrace_shifted_graph (Rη : PointTraceResolvent A (η : ℂ)) {z : ℂ}
    (Rz : PointTraceResolvent A z) (Rbar : PointTraceResolvent A (conj z))
    (Θ : K →L[ℂ] K) (f x : H) :
    (x, f + z • x) ∈ (pointTraceExtension A Rη Θ).graph ↔
      ∃ a : K, (Θ - pointTraceWeyl A Rη Rz) a = pointTraceComposed A Rz f ∧
        x = A.embed (pointTraceDomainResolvent A Rz f) + pointTraceGreen A Rbar a := by
  rw [pointTrace_extension_graph, mem_extensionGraph]
  constructor
  · rintro ⟨p, hp, hx, hy⟩
    rw [← hx, shifted_coordinates A Rη Rz] at hy
    refine ⟨p.2, ?_, ?_⟩
    · rw [hy, map_add] at hp
      exact sub_eq_iff_eq_add.mpr (by simpa [pointTraceWeyl, pointTraceComposed] using hp.symm)
    · rw [← hx, pointTraceEmbed, coprod_apply, hy, map_add, pointTrace_green_identity A Rη Rz]
      simp [pointTraceEmbed, add_assoc]
  · rintro ⟨a, ha, hx⟩
    refine ⟨(pointTraceDomainResolvent A Rz f + pointTraceWeylLift A Rη Rz a, a), ?_, ?_, ?_⟩
    · rw [show (Θ - pointTraceWeyl A Rη Rz) a = Θ a - pointTraceWeyl A Rη Rz a from rfl,
        sub_eq_iff_eq_add] at ha
      simpa [pointTraceWeyl, pointTraceComposed] using ha.symm
    · rw [hx, pointTrace_green_identity A Rη Rz]
      simp [pointTraceEmbed, map_add, add_assoc]
    · have hx' : pointTraceEmbed A Rη
          (pointTraceDomainResolvent A Rz f + pointTraceWeylLift A Rη Rz a, a) = x := by
        rw [hx, pointTrace_green_identity A Rη Rz]
        simp [pointTraceEmbed, map_add, add_assoc]
      rw [← hx', shifted_coordinates A Rη Rz]

def pointTraceResolventCorrection {z : ℂ} (Rz : PointTraceResolvent A z)
    (Rbar : PointTraceResolvent A (conj z)) (S : K ≃L[ℂ] K) : H →L[ℂ] H :=
  (pointTraceGreen A Rbar).comp (S.symm.toContinuousLinearMap.comp (pointTraceComposed A Rz))

def pointTraceKreinResolvent {z : ℂ} (Rz : PointTraceResolvent A z)
    (Rbar : PointTraceResolvent A (conj z)) (S : K ≃L[ℂ] K) : H →L[ℂ] H :=
  A.embed.comp (pointTraceDomainResolvent A Rz) + pointTraceResolventCorrection A Rz Rbar S

theorem pointTrace_krein_resolvent (Rη : PointTraceResolvent A (η : ℂ)) {z : ℂ}
    (Rz : PointTraceResolvent A z) (Rbar : PointTraceResolvent A (conj z))
    (Θ : K →L[ℂ] K) (S : K ≃L[ℂ] K) (hS : S.toContinuousLinearMap = Θ - pointTraceWeyl A Rη Rz)
    (f x : H) :
    (x, f + z • x) ∈ (pointTraceExtension A Rη Θ).graph ↔
      x = pointTraceKreinResolvent A Rz Rbar S f := by
  rw [pointTrace_shifted_graph A Rη Rz Rbar, ← hS]
  simp only [ContinuousLinearEquiv.coe_coe, pointTraceKreinResolvent, pointTraceResolventCorrection,
    add_apply, comp_apply]
  constructor
  · rintro ⟨a, ha, hx⟩
    simpa [← ha] using hx
  · intro hx
    exact ⟨S.symm (pointTraceComposed A Rz f), S.apply_symm_apply _, hx⟩

theorem pointTrace_resolvent_correction_range {z : ℂ} (Rz : PointTraceResolvent A z)
    (Rbar : PointTraceResolvent A (conj z)) (S : K ≃L[ℂ] K) :
    (pointTraceResolventCorrection A Rz Rbar S).range = (pointTraceGreen A Rbar).range := by
  ext x
  constructor
  · rintro ⟨f, rfl⟩
    exact ⟨S.symm (pointTraceComposed A Rz f), rfl⟩
  · rintro ⟨a, rfl⟩
    obtain ⟨f, hf⟩ := trace_comp_surjective A Rz (S a)
    refine ⟨f, ?_⟩
    simp [pointTraceResolventCorrection, hf]

theorem pointTrace_resolvent_correction_finrank {z : ℂ} (Rz : PointTraceResolvent A z)
    (Rbar : PointTraceResolvent A (conj z)) (S : K ≃L[ℂ] K) :
    Module.finrank ℂ (pointTraceResolventCorrection A Rz Rbar S).range = Module.finrank ℂ K := by
  rw [pointTrace_resolvent_correction_range]
  exact LinearMap.finrank_range_of_inj (pointTrace_green_injective A Rbar)

theorem pointTrace_krein_resolvent_compact [FiniteDimensional ℂ K] {z : ℂ}
    (Rz : PointTraceResolvent A z) (Rbar : PointTraceResolvent A (conj z))
    (S : K ≃L[ℂ] K) (hc : IsCompactOperator (A.embed.comp (pointTraceDomainResolvent A Rz))) :
    IsCompactOperator (pointTraceKreinResolvent A Rz Rbar S) := by
  letI : ProperSpace K := FiniteDimensional.proper ℂ K
  apply hc.add
  exact (isCompactOperator_of_locallyCompactSpace_rng (pointTraceGreen A Rbar)).comp_clm _

def pointTraceEigenspace (Rη : PointTraceResolvent A (η : ℂ)) (Θ : K →L[ℂ] K)
    (z : ℂ) : Submodule ℂ H :=
  (pointTraceExtension A Rη Θ).graph.comap
    ((LinearMap.id : H →ₗ[ℂ] H).prod (z • LinearMap.id))

private theorem mem_pointTraceEigenspace (Rη : PointTraceResolvent A (η : ℂ))
    (Θ : K →L[ℂ] K) (z : ℂ) (x : H) :
    x ∈ pointTraceEigenspace A Rη Θ z ↔ (x, z • x) ∈ (pointTraceExtension A Rη Θ).graph :=
  Iff.rfl

theorem pointTrace_eigenspace_eq_map (Rη : PointTraceResolvent A (η : ℂ)) {z : ℂ}
    (Rz : PointTraceResolvent A z) (Rbar : PointTraceResolvent A (conj z)) (Θ : K →L[ℂ] K) :
    pointTraceEigenspace A Rη Θ z =
      (Θ - pointTraceWeyl A Rη Rz).ker.map (pointTraceGreen A Rbar).toLinearMap := by
  ext x
  rw [mem_pointTraceEigenspace, ← zero_add (z • x),
    pointTrace_shifted_graph A Rη Rz Rbar Θ 0]
  simp only [map_zero, zero_add, Submodule.mem_map, LinearMap.mem_ker, coe_coe]
  exact exists_congr (fun _ => and_congr_right (fun _ => eq_comm))

def pointTraceEigenspaceEquiv (Rη : PointTraceResolvent A (η : ℂ)) {z : ℂ}
    (Rz : PointTraceResolvent A z) (Rbar : PointTraceResolvent A (conj z)) (Θ : K →L[ℂ] K) :
    (Θ - pointTraceWeyl A Rη Rz).ker ≃ₗ[ℂ] pointTraceEigenspace A Rη Θ z :=
  (Submodule.equivMapOfInjective (pointTraceGreen A Rbar).toLinearMap
    (pointTrace_green_injective A Rbar) _).trans
      (LinearEquiv.ofEq _ _ (pointTrace_eigenspace_eq_map A Rη Rz Rbar Θ).symm)

theorem pointTrace_eigenvalue_multiplicity (Rη : PointTraceResolvent A (η : ℂ)) {z : ℂ}
    (Rz : PointTraceResolvent A z) (Rbar : PointTraceResolvent A (conj z)) (Θ : K →L[ℂ] K) :
    Module.finrank ℂ (pointTraceEigenspace A Rη Θ z) =
      Module.finrank ℂ (Θ - pointTraceWeyl A Rη Rz).ker :=
  (pointTraceEigenspaceEquiv A Rη Rz Rbar Θ).finrank_eq.symm

theorem pointTrace_defect_finrank {z : ℂ} (Rbar : PointTraceResolvent A (conj z)) :
    Module.finrank ℂ (pointTraceGreen A Rbar).range = Module.finrank ℂ K :=
  LinearMap.finrank_range_of_inj (pointTrace_green_injective A Rbar)

def pointTraceKreinVonNeumann (R₀ : PointTraceResolvent A 0) : H →ₗ.[ℂ] H :=
  pointTraceExtension A (η := 0) R₀ 0

theorem pointTrace_krein_von_neumann_graph (R₀ : PointTraceResolvent A 0) (x y : H) :
    (x, y) ∈ (pointTraceKreinVonNeumann A R₀).graph ↔
      ∃! p : D × K, A.trace p.1 = 0 ∧
        A.embed p.1 + pointTraceGreen A R₀ p.2 = x ∧ A.action p.1 = y := by
  rw [pointTraceKreinVonNeumann, pointTrace_extension_graph, mem_extensionGraph]
  simp only [zero_apply, pointTraceAction, coprod_apply, Complex.ofReal_zero, zero_smul, add_zero]
  change (∃ p : D × K, A.trace p.1 = 0 ∧ pointTraceEmbed A (η := 0) R₀ p = x ∧
      A.action p.1 = y) ↔ ∃! p : D × K, A.trace p.1 = 0 ∧
        pointTraceEmbed A (η := 0) R₀ p = x ∧ A.action p.1 = y
  constructor
  · rintro ⟨p, hp⟩
    exact ⟨p, hp, fun q hq => pointTrace_embed_injective A R₀ (hq.2.1.trans hp.2.1.symm)⟩
  · exact ExistsUnique.exists

theorem pointTrace_krein_kernel_eq_range (R₀ : PointTraceResolvent A 0) :
    pointTraceEigenspace A (η := 0) R₀ 0 0 = (pointTraceGreen A R₀).range := by
  ext x
  rw [mem_pointTraceEigenspace, zero_smul, ← pointTraceKreinVonNeumann,
    pointTrace_krein_von_neumann_graph]
  constructor
  · rintro ⟨p, ⟨_, hx, hy⟩, _⟩
    have h : pointTraceShift A 0 p.1 = 0 := by simpa [shift_apply] using hy
    have hp : p.1 = 0 := by
      simpa [h] using (inv_shift A R₀ p.1).symm
    exact ⟨p.2, by simpa [hp] using hx⟩
  · rintro ⟨a, rfl⟩
    have h : A.trace (0 : D) = 0 ∧
        A.embed (0 : D) + pointTraceGreen A R₀ a = pointTraceGreen A R₀ a ∧
        A.action (0 : D) = 0 := by simp
    refine ⟨(0, a), h, ?_⟩
    intro p hp
    apply pointTrace_embed_injective A (η := 0) R₀
    exact hp.2.1.trans h.2.1.symm

theorem pointTrace_krein_kernel_multiplicity (R₀ : PointTraceResolvent A 0) :
    Module.finrank ℂ (pointTraceEigenspace A (η := 0) R₀ 0 0) = Module.finrank ℂ K := by
  rw [pointTrace_krein_kernel_eq_range]
  exact LinearMap.finrank_range_of_inj (pointTrace_green_injective A R₀)

theorem pointTrace_resolvent_exists_iff [FiniteDimensional ℂ K]
    (Rη : PointTraceResolvent A (η : ℂ)) {z : ℂ}
    (Rz : PointTraceResolvent A z) (Rbar : PointTraceResolvent A (conj z)) (Θ : K →L[ℂ] K) :
    (∃ B : H →L[ℂ] H, ∀ f x, (x, f + z • x) ∈ (pointTraceExtension A Rη Θ).graph ↔ x = B f) ↔
      (Θ - pointTraceWeyl A Rη Rz).ker = ⊥ := by
  constructor
  · rintro ⟨B, hB⟩
    rw [Submodule.eq_bot_iff]
    intro a ha
    have hx : (pointTraceGreen A Rbar a, (0 : H) + z • pointTraceGreen A Rbar a) ∈
        (pointTraceExtension A Rη Θ).graph :=
      (pointTrace_shifted_graph A Rη Rz Rbar Θ 0 _).mpr ⟨a, by simpa using ha, by simp⟩
    apply pointTrace_green_injective A Rbar
    simpa using (hB 0 _).mp hx
  · intro h
    let T := Θ - pointTraceWeyl A Rη Rz
    have hi : Function.Injective T := LinearMap.ker_eq_bot.mp h
    have hs : T.range = ⊤ := LinearMap.range_eq_top.mpr
      (LinearMap.injective_iff_surjective.mp hi)
    let S := ContinuousLinearEquiv.ofBijective T h hs
    exact ⟨pointTraceKreinResolvent A Rz Rbar S, pointTrace_krein_resolvent A Rη Rz Rbar Θ S rfl⟩

def pointTraceBucklingSpace (μ : ℂ) : Submodule ℂ D where
  carrier := {u | A.trace u = 0 ∧
    ∀ v : A.trace.ker, ⟪A.action v, A.action u⟫_ℂ = μ * ⟪A.action v, A.embed u⟫_ℂ}
  zero_mem' := by simp
  add_mem' := by
    rintro u w ⟨hu, hu'⟩ ⟨hw, hw'⟩
    refine ⟨by simp [hu, hw], fun v => ?_⟩
    simp [inner_add_right, hu' v, hw' v, mul_add]
  smul_mem' := by
    rintro c u ⟨hu, hu'⟩
    refine ⟨by simp [hu], fun v => ?_⟩
    simp [inner_smul_right, hu' v, mul_left_comm]

theorem pointTrace_buckling_eigenspace_eq_map
    (R₀ : PointTraceResolvent A 0) {μ : ℂ} (hμ : μ ≠ 0) :
    pointTraceEigenspace A (η := 0) R₀ 0 μ =
      (pointTraceBucklingSpace A μ).map (μ⁻¹ • A.action.toLinearMap) := by
  ext x
  rw [mem_pointTraceEigenspace, ← pointTraceKreinVonNeumann, pointTrace_krein_von_neumann_graph,
    Submodule.mem_map]
  constructor
  · rintro ⟨⟨u, a⟩, ⟨hu, hx, hy⟩, _⟩
    refine ⟨u, ⟨hu, fun v => ?_⟩, ?_⟩
    · have hv := pointTrace_green_pairing A R₀ v.val a
      have hτ : A.trace v.val = 0 := v.property
      rw [shift_apply, zero_smul, sub_zero, hτ, inner_zero_left] at hv
      change A.embed u + pointTraceGreen A R₀ a = x at hx
      change A.action u = μ • x at hy
      rw [hy, ← hx, inner_smul_right, inner_add_right, hv, add_zero]
    · change μ⁻¹ • A.action u = x
      change A.action u = μ • x at hy
      rw [hy, inv_smul_smul₀ hμ]
  · rintro ⟨u, ⟨hu, hb⟩, hx⟩
    change μ⁻¹ • A.action u = x at hx
    have hy : A.action u = μ • x := by rw [← hx, smul_inv_smul₀ hμ]
    have hrem : pointTraceAdjointPair A (x - A.embed u) ((0 : ℂ) • (x - A.embed u)) := by
      intro v
      rw [zero_smul, inner_zero_right, inner_sub_right, sub_eq_zero, ← hx, inner_smul_right,
        hb v, ← mul_assoc, inv_mul_cancel₀ hμ, one_mul]
    obtain ⟨a, ha⟩ := (pointTrace_defect_eq_range A (realConjugateResolvent A (η := 0) R₀) _).mp hrem
    change pointTraceGreen A R₀ a = x - A.embed u at ha
    have he : A.embed u + pointTraceGreen A R₀ a = x := by rw [ha, add_sub_cancel]
    exact ⟨(u, a), ⟨hu, he, hy⟩, fun p hp =>
      pointTrace_embed_injective A (η := 0) R₀ (hp.2.1.trans he.symm)⟩

theorem pointTrace_buckling_multiplicity [FiniteDimensional ℂ K]
    (R₀ : PointTraceResolvent A 0) {μ : ℂ} (hμ : μ ≠ 0) :
    Module.finrank ℂ (pointTraceEigenspace A (η := 0) R₀ 0 μ) =
      Module.finrank ℂ (pointTraceBucklingSpace A μ) := by
  have hinj : Function.Injective (μ⁻¹ • A.action.toLinearMap) := by
    intro u v huv
    change μ⁻¹ • A.action u = μ⁻¹ • A.action v at huv
    have h : A.action u = A.action v := by simpa [smul_inv_smul₀ hμ] using congrArg (μ • ·) huv
    apply R₀.val.symm.injective
    change R₀.val.symm.toContinuousLinearMap u = R₀.val.symm.toContinuousLinearMap v
    rw [R₀.property]
    simpa [shift_apply] using h
  rw [pointTrace_buckling_eigenspace_eq_map A R₀ hμ]
  exact (Submodule.equivMapOfInjective _ hinj _).finrank_eq.symm

end

end Bicomplex
