import RuledV5.DoubleNormalization
import RuledV5.DoubleRegularity
import Mathlib.Topology.Maps.Strict.Basic

namespace RuledV5
noncomputable section
open StokesV5

def flipLabel (p : ℝ × ℝ) : ℝ × ℝ := (-p.1,p.2)

def arcPair (p q : ℝ × ℝ) (v : ℝ) : Prop :=
  (p = doubleFamilyLabel v 1 ∧ q = doubleFamilyLabel v (-1)) ∨
  (p = doubleFamilyLabel v (-1) ∧ q = doubleFamilyLabel v 1)

def pairedLabels (p q : ℝ × ℝ) : Prop :=
  p = q ∨ (p.2 = 1 ∧ q = flipLabel p) ∨
    ∃ v ∈ Set.Ico 0 (Real.sqrt 5-2), arcPair p q v ∨ arcPair (flipLabel p) (flipLabel q) v

private lemma flip_closed {p : ℝ × ℝ} (hp : closedLabels p) : closedLabels (flipLabel p) :=
  ⟨⟨neg_le_neg hp.1.2,by dsimp [flipLabel]; linarith [hp.1.1]⟩,hp.2⟩

private lemma flip_eq {p q : ℝ × ℝ} :
    ruledSurface (flipLabel p) = ruledSurface (flipLabel q) ↔ ruledSurface p = ruledSurface q := by
  unfold flipLabel
  rw [surface_mirror,surface_mirror]
  simp only [Prod.mk.eta, Prod.mk.injEq, neg_inj]
  exact ⟨fun h => Prod.ext h.1 (Prod.ext h.2.1 h.2.2), fun h => by simp [h]⟩

private lemma arc_zero :
    doubleFamilyLabel 0 1 = (Real.pi/2,2/5) ∧
    doubleFamilyLabel 0 (-1) = (Real.arccos (4/5),0) := by
  have hd : Real.sqrt (doubleFamilyDelta 0) = 4/5 := by
    apply (Real.sqrt_eq_iff_mul_self_eq_of_pos (by norm_num : (0:ℝ) < 4/5)).mpr
    norm_num [doubleFamilyDelta,doubleFamilyX,doubleFamilyY,doubleFamilyH]
  norm_num [doubleFamilyLabel,doubleFamilyA,hd,doubleFamilyX,doubleFamilyL,doubleFamilyH]

private lemma edge_pair {u : ℝ} {q : ℝ × ℝ} (hq : q.1 ∈ Set.Ioo 0 (Real.pi/2))
    (e : ruledSurface (Real.pi/2,u) = ruledSurface q) :
    (Real.pi/2,u) = doubleFamilyLabel 0 1 ∧ q = doubleFamilyLabel 0 (-1) := by
  have hc := Real.cos_pos_of_mem_Ioo (show q.1 ∈ Set.Ioo (-(Real.pi/2)) (Real.pi/2) from
    ⟨by linarith [hq.1, Real.pi_pos], hq.2⟩)
  have hqz : 0 < qChart q.1 := Real.sqrt_pos.mpr
    (mul_pos hc (by linarith [Real.cos_le_one q.1]))
  have ez := congrArg (fun x => x.2.2) e
  change u*qChart (Real.pi/2) = q.2*qChart q.1 at ez
  rw [show qChart (Real.pi/2) = 0 by simp [qChart,qSq], mul_zero] at ez
  have h0 := (mul_eq_zero.mp ez.symm).resolve_right hqz.ne'
  have ex := congrArg Prod.fst e
  have ey := congrArg (fun x => x.2.1) e
  simp [ruledSurface,h0] at ex ey
  have ec := Real.sin_sq_add_cos_sq q.1
  rw [← ex, ← ey] at ec
  have hu : u = 2/5 := by
    have hf : u*(5*u-2)=0 := by nlinarith
    rcases mul_eq_zero.mp hf with h | h
    · linarith
    · linarith
  have et := Real.arccos_cos hq.1.le (show q.1 ≤ Real.pi by linarith [hq.2,Real.pi_pos])
  rw [show Real.cos q.1 = 4/5 by linarith] at et
  rw [arc_zero.1,arc_zero.2,hu]
  exact ⟨rfl,Prod.ext et.symm h0⟩

private lemma positive_arc {p q : ℝ × ℝ} (hp : closedLabels p) (hq : closedLabels q)
    (hne : p ≠ q) (e : ruledSurface p = ruledSurface q) (hy : 0 < (ruledSurface p).2.1) :
    ∃ v ∈ Set.Ico 0 (Real.sqrt 5-2), arcPair p q v := by
  have pos {r : ℝ × ℝ} (hr : closedLabels r) (h : 0 < (ruledSurface r).2.1) : 0 < r.1 := by
    by_contra! ht
    have hs : Real.sin r.1 ≤ 0 := by
      rcases ht.eq_or_lt with ht | ht
      · simp [ht]
      · exact (Real.sin_neg_of_neg_of_neg_pi_lt ht (by linarith [hr.1.1,Real.pi_pos])).le
    exact h.not_ge (mul_nonpos_of_nonneg_of_nonpos (sub_nonneg.mpr hr.2.2) hs)
  have h1 := pos hp hy
  have h2 := pos hq (e ▸ hy)
  have hz : (0:ℝ) ∈ Set.Ico 0 (Real.sqrt 5-2) :=
    ⟨le_rfl, by nlinarith [Real.sq_sqrt (by norm_num : (0:ℝ) ≤ 5),Real.sqrt_nonneg (5:ℝ)]⟩
  rcases hp.1.2.eq_or_lt with ht | ht <;> rcases hq.1.2.eq_or_lt with ht' | ht'
  · have ex := congrArg Prod.fst e
    simp [ruledSurface,ht,ht'] at ex
    exact (hne (Prod.ext (ht.trans ht'.symm) (by linarith))).elim
  · refine ⟨0,hz,Or.inl ?_⟩
    rw [show p = (Real.pi/2,p.2) from Prod.ext ht rfl] at e ⊢
    exact edge_pair ⟨h2,ht'⟩ e
  · refine ⟨0,hz,Or.inr ?_⟩
    rw [show q = (Real.pi/2,q.2) from Prod.ext ht' rfl] at e ⊢
    exact (edge_pair ⟨h1,ht⟩ e.symm).symm
  · obtain ⟨v,⟨hv,hv',pair⟩,_⟩ := positive_double_family hp hq ⟨h1,ht⟩ ⟨h2,ht'⟩ hne e
    exact ⟨v,⟨hv.le,hv'⟩,pair⟩

private lemma axis {p : ℝ × ℝ} (hp : closedLabels p) (hy : (ruledSurface p).2.1 = 0) :
    p.2 = 1 ∨ p.1 = 0 := by
  rcases mul_eq_zero.mp (show (1-p.2)*Real.sin p.1 = 0 from hy) with h | h
  · exact Or.inl (by linarith)
  right
  rcases lt_trichotomy p.1 0 with ht | ht | ht
  · exact ((Real.sin_neg_of_neg_of_neg_pi_lt ht (by linarith [hp.1.1,Real.pi_pos])).ne h).elim
  · exact ht
  · exact ((Real.sin_pos_of_pos_of_lt_pi ht (by linarith [hp.1.2,Real.pi_pos])).ne' h).elim

private lemma pole_unique {u : ℝ} {q : ℝ × ℝ} (hq : closedLabels q)
    (e : ruledSurface (0,u) = ruledSurface q) : (0,u) = q := by
  have ht : q.1 = 0 := by
    rcases axis hq (by rw [← e]; simp [ruledSurface]) with h | h
    · have ex := congrArg Prod.fst e
      simp [ruledSurface,h] at ex
      rcases (physical_cos_labels hq.1 (by norm_num : (0:ℝ) ≤ 1) le_rfl).mp
        (by linarith) with ht | ht <;> simpa using ht
    · exact h
  have ez := congrArg (fun x => x.2.2) e
  norm_num [ruledSurface,ht,qChart,qSq] at ez
  exact Prod.ext ht.symm ez

private lemma pair_image {p q : ℝ × ℝ} {v : ℝ} (hv : v ∈ Set.Icc 0 (Real.sqrt 5-2))
    (h : arcPair p q v) :
    ruledSurface p = doubleFamilyImage v ∧ ruledSurface q = doubleFamilyImage v := by
  have e₁ := double_family_image (ε := 1) hv.1 hv.2 (Or.inl rfl)
  have e₂ := double_family_image (ε := -1) hv.1 hv.2 (Or.inr rfl)
  rcases h with ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩
  · exact ⟨e₁,e₂⟩
  · exact ⟨e₂,e₁⟩

theorem closed_fiber_iff {p q : ℝ × ℝ} (hp : closedLabels p) (hq : closedLabels q) :
    ruledSurface p = ruledSurface q ↔ pairedLabels p q := by
  constructor
  · intro e
    by_cases h : p = q
    · exact Or.inl h
    right
    rcases lt_trichotomy 0 (ruledSurface p).2.1 with hy | hy | hy
    · obtain ⟨v,hv,hv'⟩ := positive_arc hp hq h e hy
      exact Or.inr ⟨v,hv,Or.inl hv'⟩
    · left
      rcases axis hp hy.symm with hu | ht
      · rcases axis hq (e ▸ hy.symm) with hw | hs
        · have es : ruledSurface (p.1,1) = ruledSurface (q.1,1) := by
            exact (congrArg ruledSurface (show (p.1,1) = p from Prod.ext rfl hu.symm)).trans
              (e.trans (congrArg ruledSurface (show q = (q.1,1) from Prod.ext rfl hw)))
          rcases (seam_image_iff hp.1 hq.1).mp es with ht | ht
          · exact (h (Prod.ext ht (hu.trans hw.symm))).elim
          · exact ⟨hu,Prod.ext (by dsimp [flipLabel]; linarith) (hw.trans hu.symm)⟩
        · rw [show q = (0,q.2) from Prod.ext hs rfl] at e h
          exact (h (pole_unique hp e.symm).symm).elim
      · rw [show p = (0,p.2) from Prod.ext ht rfl] at e h
        exact (h (pole_unique hq e)).elim
    · have hn : flipLabel p ≠ flipLabel q := fun he =>
        h (by simpa [flipLabel] using congrArg flipLabel he)
      have hm : 0 < (ruledSurface (flipLabel p)).2.1 := by
        unfold flipLabel
        rw [surface_mirror]
        exact neg_pos.mpr hy
      obtain ⟨v,hv,hv'⟩ := positive_arc (flip_closed hp) (flip_closed hq) hn (flip_eq.mpr e) hm
      exact Or.inr ⟨v,hv,Or.inr hv'⟩
  · rintro (rfl | ⟨hu,rfl⟩ | ⟨v,hv,h⟩)
    · rfl
    · simp [flipLabel, ruledSurface, qChart, qSq, hu]
    · have hv' : v ∈ Set.Icc 0 (Real.sqrt 5-2) := ⟨hv.1,hv.2.le⟩
      rcases h with h | h
      · exact (pair_image hv' h).1.trans (pair_image hv' h).2.symm
      · exact flip_eq.mp ((pair_image hv' h).1.trans (pair_image hv' h).2.symm)

private lemma image_pos {v : ℝ} (hv : v ∈ Set.Icc 0 (Real.sqrt 5-2)) :
    0 < (doubleFamilyImage v).2.1 := by
  obtain ⟨hb,hm,hh,_⟩ := family_bounds hv.1 hv.2
  have h := hv.1
  have ht : 0 < 3-v := by linarith
  dsimp [doubleFamilyImage]
  positivity

private lemma flip_y (p : ℝ × ℝ) :
    (ruledSurface (flipLabel p)).2.1 = -(ruledSurface p).2.1 := by
  unfold flipLabel
  rw [surface_mirror]

private lemma unique_mate {p q r : ℝ × ℝ} (hp : closedLabels p) (hq : closedLabels q)
    (hr : closedLabels r) (hq' : p ≠ q) (hr' : p ≠ r)
    (eq : ruledSurface p = ruledSurface q) (er : ruledSurface p = ruledSurface r)
    (hy : 0 < (ruledSurface p).2.1) : q = r := by
  obtain ⟨v,hv,h₁⟩ := positive_arc hp hq hq' eq hy
  obtain ⟨w,hw,h₂⟩ := positive_arc hp hr hr' er hy
  have hv' : v ∈ Set.Icc 0 (Real.sqrt 5-2) := ⟨hv.1,hv.2.le⟩
  have hw' : w ∈ Set.Icc 0 (Real.sqrt 5-2) := ⟨hw.1,hw.2.le⟩
  have he := double_image_injective hv' hw' ((pair_image hv' h₁).1.symm.trans (pair_image hw' h₂).1)
  subst w
  unfold arcPair at h₁ h₂
  grind

theorem closed_fiber_at_most_two {p q r : ℝ × ℝ} (hp : closedLabels p) (hq : closedLabels q)
    (hr : closedLabels r) (eq : ruledSurface p = ruledSurface q)
    (er : ruledSurface p = ruledSurface r) : p = q ∨ p = r ∨ q = r := by
  by_cases hq' : p = q
  · exact Or.inl hq'
  by_cases hr' : p = r
  · exact Or.inr (Or.inl hr')
  right; right
  rcases lt_trichotomy 0 (ruledSurface p).2.1 with hy | hy | hy
  · exact unique_mate hp hq hr hq' hr' eq er hy
  · have mate {s : ℝ × ℝ} (hs : closedLabels s) (hn : p ≠ s)
        (e : ruledSurface p = ruledSurface s) : s = flipLabel p := by
      rcases (closed_fiber_iff hp hs).mp e with h | h | ⟨v,hv,h⟩
      · exact (hn h).elim
      · exact h.2
      have hv' : v ∈ Set.Icc 0 (Real.sqrt 5-2) := ⟨hv.1,hv.2.le⟩
      have hp' := image_pos hv'
      rcases h with h | h
      · rw [← (pair_image hv' h).1, ← hy] at hp'
        exact (lt_irrefl _ hp').elim
      · rw [← (pair_image hv' h).1,flip_y,← hy,neg_zero] at hp'
        exact (lt_irrefl _ hp').elim
    exact (mate hq hq' eq).trans (mate hr hr' er).symm
  · have fi : Function.Injective flipLabel := fun _ _ h =>
      by simpa [flipLabel] using congrArg flipLabel h
    apply fi
    exact unique_mate (flip_closed hp) (flip_closed hq) (flip_closed hr)
      (fi.ne hq') (fi.ne hr') (flip_eq.mpr eq) (flip_eq.mpr er)
      (by rw [flip_y]; exact neg_pos.mpr hy)

theorem arc_pair_parameter_unique {p q : ℝ × ℝ} {v w : ℝ}
    (hv : v ∈ Set.Icc 0 (Real.sqrt 5-2)) (hw : w ∈ Set.Icc 0 (Real.sqrt 5-2))
    (h : arcPair p q v ∨ arcPair (flipLabel p) (flipLabel q) v)
    (k : arcPair p q w ∨ arcPair (flipLabel p) (flipLabel q) w) : v = w := by
  have key {z : ℝ} (hz : z ∈ Set.Icc 0 (Real.sqrt 5-2))
      (hz' : arcPair p q z ∨ arcPair (flipLabel p) (flipLabel q) z) :
      (ruledSurface p).1 = 1-doubleFamilyL z := by
    rcases hz' with h' | h'
    · exact congrArg Prod.fst (pair_image hz h').1
    · have e := (pair_image hz h').1
      unfold flipLabel at e
      rw [surface_mirror] at e
      exact congrArg Prod.fst e
  apply double_L_strict.injOn hv hw
  linarith [key hv h,key hw k]

theorem coalescent_label (ε : ℝ) :
    doubleFamilyLabel (Real.sqrt 5-2) ε = (lateralAngle,lateralRuling) := by
  let v := Real.sqrt 5-2
  have hv : 0 < v := by
    unfold v
    nlinarith [Real.sq_sqrt (by norm_num : (0:ℝ) ≤ 5),Real.sqrt_nonneg (5:ℝ)]
  have eq : v^2+4*v-1=0 := by
    unfold v
    nlinarith [Real.sq_sqrt (by norm_num : (0:ℝ) ≤ 5)]
  obtain ⟨_,hm,hh,_⟩ := family_bounds hv.le (le_refl v)
  have hh' : doubleFamilyH v = 8-8*v := by
    unfold doubleFamilyH
    linear_combination (v+3)*eq
  have hx : doubleFamilyX v = v+1 := by
    unfold doubleFamilyX
    apply (div_eq_iff hh.ne').mpr
    rw [hh']
    linear_combination (2*v+2)*eq
  have hl : doubleFamilyL v = v := by
    unfold doubleFamilyL
    apply (div_eq_iff hh.ne').mpr
    rw [hh']
    linear_combination (3*v-1)*eq
  have hd : doubleFamilyDelta v = 0 := by
    rw [(family_identities hh.ne' hm.ne').1,show 1-4*v-v^2=0 by linarith]
    simp
  have ha : doubleFamilyA v ε = (v+1)/2 := by simp [doubleFamilyA,hd,hx]
  have hc : lateralCos = 1-(v+1)/2 := by unfold lateralCos v; ring
  change doubleFamilyLabel v ε = _
  unfold doubleFamilyLabel lateralAngle lateralRuling
  rw [ha,hl,hc]
  refine Prod.ext rfl ?_
  dsimp
  field_simp
  <;> nlinarith

theorem lateral_singleton {q : ℝ × ℝ} (hq : closedLabels q)
    (e : ruledSurface (lateralAngle,lateralRuling) = ruledSurface q) :
    q = (lateralAngle,lateralRuling) := by
  have hv : (0:ℝ) ≤ Real.sqrt 5-2 := by
    nlinarith [Real.sq_sqrt (by norm_num : (0:ℝ) ≤ 5),Real.sqrt_nonneg (5:ℝ)]
  have hp := double_family_physical (ε := 1) hv le_rfl (Or.inl rfl)
  have he := double_family_image (ε := 1) hv le_rfl (Or.inl rfl)
  rw [coalescent_label] at hp he
  by_contra hn
  obtain ⟨v,hv',h⟩ := positive_arc hp hq (Ne.symm hn) e
    (by rw [he]; exact image_pos ⟨hv,le_rfl⟩)
  exact hv'.2.ne (double_image_injective ⟨hv'.1,hv'.2.le⟩ ⟨hv,le_rfl⟩
    ((pair_image ⟨hv'.1,hv'.2.le⟩ h).1.symm.trans he))

theorem mirror_lateral_singleton {q : ℝ × ℝ} (hq : closedLabels q)
    (e : ruledSurface (-lateralAngle,lateralRuling) = ruledSurface q) :
    q = (-lateralAngle,lateralRuling) := by
  have h := lateral_singleton (flip_closed hq)
    (by rw [show ruledSurface (flipLabel q) = _ from
      (flip_eq.mpr e.symm)]; simp [flipLabel])
  simpa [flipLabel] using congrArg flipLabel h

theorem polar_singleton {q : ℝ × ℝ} (hq : closedLabels q)
    (e : ruledSurface (0,1) = ruledSurface q) : q = (0,1) := (pole_unique hq e).symm

def positiveDoubleLocus : Set (ℝ × ℝ) :=
  {p | closedLabels p ∧ 0 < (ruledSurface p).2.1 ∧
    ∃ q, closedLabels q ∧ p ≠ q ∧ ruledSurface p = ruledSurface q}

def doubleBranches (s : Set ℝ) : Set (ℝ × ℝ) :=
  (fun v => doubleFamilyLabel v 1) '' s ∪ (fun v => doubleFamilyLabel v (-1)) '' s

theorem positive_double_locus :
    positiveDoubleLocus = doubleBranches (Set.Ico 0 (Real.sqrt 5-2)) := by
  ext p
  constructor
  · rintro ⟨hp,hy,q,hq,hn,e⟩
    obtain ⟨v,hv,hpair⟩ := positive_arc hp hq hn e hy
    rcases hpair with h | h
    · exact Or.inl ⟨v,hv,h.1.symm⟩
    · exact Or.inr ⟨v,hv,h.1.symm⟩
  · rintro (⟨v,hv,rfl⟩ | ⟨v,hv,rfl⟩)
    · obtain ⟨hp,hq,hn,e,f⟩ := double_family_sufficient hv.1 hv.2
      exact ⟨hp,by rw [e]; exact image_pos ⟨hv.1,hv.2.le⟩, _,hq,hn,e.trans f.symm⟩
    · obtain ⟨hp,hq,hn,e,f⟩ := double_family_sufficient hv.1 hv.2
      exact ⟨hq,by rw [f]; exact image_pos ⟨hv.1,hv.2.le⟩, _,hp,hn.symm,f.trans e.symm⟩

private lemma branch_closure (ε : ℝ) (he : ε = 1 ∨ ε = -1) :
    closure ((fun v => doubleFamilyLabel v ε) '' Set.Ico 0 (Real.sqrt 5-2)) =
      (fun v => doubleFamilyLabel v ε) '' Set.Icc 0 (Real.sqrt 5-2) := by
  have h0 : (0:ℝ) < Real.sqrt 5-2 := by
    nlinarith [Real.sq_sqrt (by norm_num : (0:ℝ) ≤ 5),Real.sqrt_nonneg (5:ℝ)]
  rw [← image_closure_of_isCompact (by rw [closure_Ico h0.ne]; exact isCompact_Icc)
      (f := fun v => doubleFamilyLabel v ε) (s := Set.Ico 0 (Real.sqrt 5-2)) (by
        rw [closure_Ico h0.ne]
        intro v hv
        have hv0 := hv.1
        have hm := (family_bounds hv0 hv.2).2.1
        have hh := (family_bounds hv0 hv.2).2.2.1
        have ha := (family_root_bounds hv0 hv.2 he).1
        apply ContinuousAt.continuousWithinAt
        have hA : ContinuousAt (fun w => doubleFamilyA w ε) v := by
          unfold doubleFamilyA doubleFamilyDelta doubleFamilyX doubleFamilyY doubleFamilyH
          fun_prop (disch := positivity)
        have hL : ContinuousAt doubleFamilyL v := (double_L_deriv hv0).continuousAt
        unfold doubleFamilyLabel
        exact (Real.continuous_arccos.continuousAt.comp (continuousAt_const.sub hA)).prodMk
          ((hA.sub hL).div (continuousAt_const.mul hA) (by positivity : 2*doubleFamilyA v ε ≠ 0))),
      closure_Ico h0.ne]

theorem positive_double_closure :
    closure positiveDoubleLocus = doubleBranches (Set.Icc 0 (Real.sqrt 5-2)) := by
  rw [positive_double_locus,doubleBranches,closure_union,branch_closure 1 (Or.inl rfl),
    branch_closure (-1) (Or.inr rfl)]
  rfl

theorem mirror_double_closure :
    closure (flipLabel '' positiveDoubleLocus) =
      flipLabel '' doubleBranches (Set.Icc 0 (Real.sqrt 5-2)) := by
  have hc : Continuous flipLabel := by unfold flipLabel; fun_prop
  apply le_antisymm
  · rw [← positive_double_closure]
    have hf : (flipLabel '' closure positiveDoubleLocus) =
        flipLabel ⁻¹' closure positiveDoubleLocus := by
      ext p
      constructor
      · rintro ⟨q,hq,rfl⟩
        simpa [flipLabel] using hq
      · exact fun h => ⟨flipLabel p,h,by simp [flipLabel]⟩
    apply closure_minimal (Set.image_mono subset_closure)
    rw [hf]
    exact isClosed_closure.preimage hc
  · rw [← positive_double_closure]
    exact image_closure_subset_closure_image hc

abbrev ClosedRectangle := {p : ℝ × ℝ // closedLabels p}
def closedSurface (p : ClosedRectangle) := ruledSurface p.val

theorem rectangle_identifications (p q : ClosedRectangle) :
    (Setoid.ker closedSurface).r p q ↔ pairedLabels p.val q.val :=
  closed_fiber_iff p.property q.property

def rectangleQuotientHomeomorph :
    Quotient (Setoid.ker closedSurface) ≃ₜ Set.range closedSurface := by
  have hc : IsCompact {p : ℝ × ℝ | closedLabels p} := isCompact_Icc.prod isCompact_Icc
  letI : CompactSpace ClosedRectangle := isCompact_iff_compactSpace.mp hc
  have h : Continuous closedSurface := by
    unfold closedSurface ruledSurface qChart qSq
    fun_prop
  exact Homeomorph.quotientKerEquivRange (h.isClosedMap.isStrictMap h)

theorem rectangle_quotient_mk (p : ClosedRectangle) :
    (rectangleQuotientHomeomorph (Quotient.mk _ p)).val = ruledSurface p.val := rfl

end
end RuledV5
