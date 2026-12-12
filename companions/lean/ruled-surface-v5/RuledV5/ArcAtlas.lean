import RuledV5.ClosedFibers
import RuledV5.DoubleArc

namespace RuledV5
noncomputable section
open StokesV5 Filter
open scoped ContDiff Topology

def arcInterval := Set.Icc (-Real.sqrt arcC) (Real.sqrt arcC)

private lemma in_arc {s : ℝ} : s ∈ arcInterval ↔ s^2 ≤ arcC := by
  have h := Real.sq_sqrt arc_c_pos.le
  have hn := Real.sqrt_nonneg arcC
  change -Real.sqrt arcC ≤ s ∧ s ≤ Real.sqrt arcC ↔ _
  constructor
  · rintro ⟨h₁,h₂⟩
    nlinarith [mul_nonneg (sub_nonneg.mpr h₂) (show 0 ≤ Real.sqrt arcC+s by linarith)]
  · intro hs
    constructor <;> nlinarith

theorem arc_realizes_closure : arcLabel '' arcInterval = closure positiveDoubleLocus := by
  rw [positive_double_closure]
  ext p
  constructor
  · rintro ⟨s,hs,rfl⟩
    have ht := in_arc.mp hs
    have hv : arcV s ∈ Set.Icc 0 (Real.sqrt 5-2) := arc_v_bounds ht
    rw [arc_label_branch ht]
    split_ifs
    · exact Or.inl ⟨_,hv,rfl⟩
    · exact Or.inr ⟨_,hv,rfl⟩
  · have lift (v : ℝ) (hv : v ∈ Set.Icc 0 (Real.sqrt 5-2)) :
        Real.sqrt (arcC-v) ^ 2 = arcC-v := Real.sq_sqrt (sub_nonneg.mpr hv.2)
    rintro (⟨v,hv,rfl⟩ | ⟨v,hv,rfl⟩)
    · let s := Real.sqrt (arcC-v)
      have h : s^2 ≤ arcC := by dsimp [s]; rw [lift v hv]; linarith [hv.1]
      refine ⟨s,in_arc.mpr h,?_⟩
      have he : arcV s = v := by unfold arcV s; rw [lift v hv]; ring
      simp only [arcLabel,doubleFamilyLabel,arc_a_pos_branch h (Real.sqrt_nonneg _),he]
    · let s := -Real.sqrt (arcC-v)
      have h : s^2 ≤ arcC := by dsimp [s]; rw [neg_sq,lift v hv]; linarith [hv.1]
      refine ⟨s,in_arc.mpr h,?_⟩
      have he : arcV s = v := by unfold arcV s; rw [neg_sq,lift v hv]; ring
      simp only [arcLabel,doubleFamilyLabel,arc_a_neg_branch h (neg_nonpos.mpr (Real.sqrt_nonneg _)),he]

theorem arc_mirror_realizes_closure :
    arcMirror '' arcInterval = closure (flipLabel '' positiveDoubleLocus) := by
  rw [mirror_double_closure,← positive_double_closure,← arc_realizes_closure, Set.image_image]
  rfl

theorem arc_embeddings :
    Topology.IsClosedEmbedding (fun s : arcInterval => arcLabel s) ∧
    Topology.IsClosedEmbedding (fun s : arcInterval => arcMirror s) := by
  haveI : CompactSpace arcInterval := by unfold arcInterval; infer_instance
  have hc : Continuous (fun s : arcInterval => arcLabel s) :=
    continuous_iff_continuousAt.mpr fun s =>
      (arc_label_smooth (in_arc.mp s.property)).continuousAt.comp continuous_subtype_val.continuousAt
  have hi : Function.Injective (fun s : arcInterval => arcLabel s) :=
    fun s t h => Subtype.ext (arc_label_injective (in_arc.mp s.property) (in_arc.mp t.property) h)
  have hm : Continuous (fun s : arcInterval => arcMirror s) := hc.fst.neg.prodMk hc.snd
  exact ⟨hc.isClosedEmbedding hi, hm.isClosedEmbedding fun s t h =>
    Subtype.ext (arc_mirror_injective (in_arc.mp s.property) (in_arc.mp t.property) h)⟩

private lemma arc_unique_diff : UniqueDiffOn ℝ arcInterval :=
  uniqueDiffOn_Icc (neg_lt_self (Real.sqrt_pos.mpr arc_c_pos))

private lemma arc_nonzero {s : ℝ} (hs : s ∈ arcInterval)
    (ha : HasDerivWithinAt arcA 0 arcInterval s)
    (hu : HasDerivAt (fun x => (arcLabel x).2) 0 s) : False := by
  have hd := arc_unique_diff s hs
  have hs' := in_arc.mp hs
  by_cases he : s = 0
  · subst s
    have e := (ha.derivWithin hd).symm.trans
      (arc_a_deriv_zero.hasDerivWithinAt.derivWithin hd)
    exact arc_a_deriv_zero_pos.ne e
  have h : HasDerivWithinAt (fun x => doubleFamilyL (arcV x)) 0 arcInterval s := by
    have d := ha.mul (((hasDerivAt_const s (1:ℝ)).sub (hu.const_mul 2)).hasDerivWithinAt)
    apply (d.congr_deriv (by ring : _ = (0:ℝ))).congr_of_mem _ hs
    intro x hx
    have ha' := (arc_a_bounds (in_arc.mp hx)).1
    change doubleFamilyL (arcV x) = arcA x * (1-2*((arcA x-doubleFamilyL (arcV x))/(2*arcA x)))
    field_simp
    ring
  exact arc_l_deriv_ne hs' he (((arc_l_deriv hs').hasDerivWithinAt.derivWithin hd).symm.trans
    (h.derivWithin hd))

theorem arc_angular_regular {s : ℝ} (hs : s ∈ arcInterval) :
    ¬ (HasDerivAt (fun x => (arcLabel x).1) 0 s ∧ HasDerivAt (fun x => (arcLabel x).2) 0 s) := by
  rintro ⟨ht,hu⟩
  apply arc_nonzero hs _ hu
  have d := (hasDerivAt_const s (1:ℝ)).sub ht.cos
  apply (d.congr_deriv (by ring : _ = (0:ℝ))).hasDerivWithinAt.congr_of_mem _ hs
  intro x hx
  dsimp
  rw [arc_label_cos (in_arc.mp hx)]
  ring

theorem arc_edge_data {s : ℝ} (hs : s ∈ arcInterval)
    (hedge : (arcLabel s).1 = Real.pi/2) :
    s^2 = arcC ∧ (arcLabel s).2 = 2/5 := by
  have h := in_arc.mp hs
  obtain ⟨hv0,hv⟩ := arc_v_bounds h
  obtain ⟨_,hm,hh,_⟩ := family_bounds hv0 hv
  have hz : 0 < arcZFactor (arcV s) := by unfold arcZFactor; positivity
  have he := arc_image h
  have ez := congrArg (fun x : ℝ × ℝ × ℝ => x.2.2) he
  change (arcLabel s).2 * qChart (arcLabel s).1 = (doubleFamilyImage (arcV s)).2.2 at ez
  rw [hedge,arc_image_z_factor,show qChart (Real.pi/2) = 0 by simp [qChart,qSq],mul_zero] at ez
  have hvz := (mul_eq_zero.mp ez.symm).resolve_right hz.ne'
  have ex := congrArg Prod.fst he
  simp [ruledSurface,hedge,hvz,doubleFamilyImage,doubleFamilyL,doubleFamilyH] at ex
  unfold arcV at hvz
  constructor <;> linarith

theorem arc_completed_regular {s : ℝ} (hs : s ∈ arcInterval)
    (hedge : (arcLabel s).1 = Real.pi/2) :
    qChart (arcLabel s).1 = arcEdgeQ s ∧ ContDiffAt ℝ ∞ arcEdgeQ s ∧
      deriv arcEdgeQ s ≠ 0 := by
  obtain ⟨he,hu⟩ := arc_edge_data hs hedge
  have hn : (arcLabel s).2 ≠ 0 := by rw [hu]; norm_num
  exact ⟨arc_edge_chart he.le hn,arc_edge_q_smooth he.le hn,
    by rw [(arc_edge_q_deriv he hn).deriv]; exact arc_edge_q_deriv_ne he hn⟩

theorem mirror_angular_regular {s : ℝ} (hs : s ∈ arcInterval) :
    ¬ (HasDerivAt (fun x => (arcMirror x).1) 0 s ∧ HasDerivAt (fun x => (arcMirror x).2) 0 s) := by
  rintro ⟨ht,hu⟩
  change HasDerivAt (-(fun x => (arcLabel x).1)) 0 s at ht
  exact arc_angular_regular hs ⟨by simpa only [neg_neg,neg_zero] using ht.neg, hu⟩

theorem mirror_completed_regular {s : ℝ} (hs : s ∈ arcInterval)
    (hedge : (arcMirror s).1 = -(Real.pi/2)) :
    qChart (arcMirror s).1 = arcEdgeQ s ∧ ContDiffAt ℝ ∞ arcEdgeQ s ∧
      deriv arcEdgeQ s ≠ 0 := by
  have he : (arcLabel s).1 = Real.pi/2 := neg_injective hedge
  simpa [arcMirror,qChart,qSq] using arc_completed_regular hs he

def IsRegularClosedArc (f : ℝ → ℝ × ℝ) : Prop :=
  Topology.IsClosedEmbedding (fun s : arcInterval => f s) ∧
  ContDiffOn ℝ ∞ f arcInterval ∧
  ∀ s ∈ arcInterval, Function.Injective (fderivWithin ℝ f arcInterval s)

private lemma regular_closed_arc {f : ℝ → ℝ × ℝ}
    (he : Topology.IsClosedEmbedding (fun s : arcInterval => f s))
    (hc : ∀ {s : ℝ}, s^2 ≤ arcC → ContDiffAt ℝ ∞ f s)
    (hr : ∀ {s : ℝ}, s ∈ arcInterval →
      ¬ (HasDerivAt (fun x => (f x).1) 0 s ∧ HasDerivAt (fun x => (f x).2) 0 s)) :
    IsRegularClosedArc f := by
  refine ⟨he, fun _ hs => (hc (in_arc.mp hs)).contDiffWithinAt, ?_⟩
  intro s hs
  have hd := (hc (in_arc.mp hs)).differentiableAt (by simp)
  have hn : deriv f s ≠ 0 := by
    intro h
    have d := hd.hasFDerivAt
    exact hr hs ⟨d.fst.hasDerivAt.congr_deriv (congrArg Prod.fst h),
                 d.snd.hasDerivAt.congr_deriv (congrArg Prod.snd h)⟩
  rw [fderivWithin_eq_fderiv (arc_unique_diff s hs) hd]
  intro a b hab
  simp only [fderiv_eq_smul_deriv] at hab
  exact smul_left_injective ℝ hn hab

theorem arc_regular_closed_embeddings :
    IsRegularClosedArc arcLabel ∧ IsRegularClosedArc arcMirror :=
  ⟨regular_closed_arc arc_embeddings.1 arc_label_smooth arc_angular_regular,
   regular_closed_arc arc_embeddings.2 arc_mirror_smooth mirror_angular_regular⟩

theorem arc_ordinary_fold :
    deriv (fun s => (doubleFamilyImage (arcV s)).1) 0 = 0 ∧
    0 < deriv (deriv (fun s => (doubleFamilyImage (arcV s)).1)) 0 := by
  let g := fun s => 1-doubleFamilyL (arcV s)
  let k := fun s => 2*(9*(arcV s)^4+8*(arcV s)^3+22*(arcV s)^2+8*(arcV s)+1)/
    doubleFamilyH (arcV s)^2
  have h₀ : 0 < arcV 0 := by simpa [arcV] using arc_c_pos
  have hk : DifferentiableAt ℝ k 0 := by
    have h : doubleFamilyH (arcV 0) ≠ 0 := by unfold doubleFamilyH; positivity
    have hv : DifferentiableAt ℝ arcV 0 := (arc_v_deriv 0).differentiableAt
    unfold k doubleFamilyH
    fun_prop (disch := positivity)
  have hkp : 0 < k 0 := by unfold k doubleFamilyH; positivity
  have hg : deriv g =ᶠ[𝓝 0] (fun s => k s * (2*s)) := by
    have hc : Continuous arcV := by unfold arcV; fun_prop
    filter_upwards [(hc.continuousAt (x := 0)).eventually (Ioi_mem_nhds h₀)] with x hx
    have hs : x^2 ≤ arcC := by change 0 < arcV x at hx; unfold arcV at hx; linarith
    have d : HasDerivAt g (0-k x*(-2*x)) x :=
      (hasDerivAt_const x (1:ℝ)).sub (arc_l_deriv hs)
    rw [d.deriv]
    ring
  change deriv g 0 = 0 ∧ 0 < deriv (deriv g) 0
  constructor
  · simpa using hg.eq_of_nhds
  · have h := hk.hasDerivAt.mul ((hasDerivAt_id' (0:ℝ)).const_mul 2)
    rw [(h.congr_of_eventuallyEq hg).deriv]
    simpa using mul_pos hkp (by norm_num : (0:ℝ) < 2)

end
end RuledV5
