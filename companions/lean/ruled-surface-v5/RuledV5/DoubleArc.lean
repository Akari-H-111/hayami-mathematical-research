import RuledV5.DoubleRegularity

namespace RuledV5
noncomputable section
open StokesV5
open scoped ContDiff

 def arcC : ℝ := Real.sqrt 5 - 2
 def arcV (s : ℝ) : ℝ := arcC - s^2
 def arcRadicand (v : ℝ) : ℝ :=
  16*(1+v)^3*(1+v^2)*(v+arcC+4)/((1-v)*doubleFamilyH v^2)
 def arcRoot (s : ℝ) : ℝ := s * Real.sqrt (arcRadicand (arcV s))
 def arcA (s : ℝ) : ℝ := (doubleFamilyX (arcV s)+arcRoot s)/2
 def arcLabel (s : ℝ) : ℝ × ℝ :=
  (Real.arccos (1-arcA s), (arcA s-doubleFamilyL (arcV s))/(2*arcA s))
 def arcMirror (s : ℝ) : ℝ × ℝ := (-(arcLabel s).1, (arcLabel s).2)

theorem arc_c_pos : 0 < arcC := by
  unfold arcC
  have h := Real.sq_sqrt (by norm_num : (0:ℝ) ≤ 5)
  have h0 := Real.sqrt_nonneg (5:ℝ)
  nlinarith

theorem arc_v_bounds {s : ℝ} (hs : s^2 ≤ arcC) :
    0 ≤ arcV s ∧ arcV s ≤ Real.sqrt 5-2 := by
  unfold arcV arcC at *
  constructor <;> nlinarith [sq_nonneg s]

theorem arc_v_neg (s : ℝ) : arcV (-s) = arcV s := by simp [arcV]
theorem arc_root_neg (s : ℝ) : arcRoot (-s) = -arcRoot s := by simp [arcRoot, arc_v_neg]

theorem arc_radicand_pos {v : ℝ} (hv0 : 0 ≤ v) (hv : v ≤ Real.sqrt 5-2) :
    0 < arcRadicand v := by
  obtain ⟨_, hm, hh, _⟩ := family_bounds hv0 hv
  unfold arcRadicand
  have hc := arc_c_pos
  positivity

theorem arc_root_sq {s : ℝ} (hs : s^2 ≤ arcC) :
    arcRoot s ^ 2 = doubleFamilyDelta (arcV s) := by
  obtain ⟨hv0,hv⟩ := arc_v_bounds hs
  obtain ⟨_,hm,hh,_⟩ := family_bounds hv0 hv
  have hrad := (arc_radicand_pos hv0 hv).le
  have hc := Real.sq_sqrt (by norm_num : (0:ℝ) ≤ 5)
  have hf : 1-4*arcV s-(arcV s)^2 = s^2*(arcV s+arcC+4) := by
    unfold arcV arcC
    nlinarith
  rw [(family_identities (ne_of_gt hh) (ne_of_gt hm)).1, hf]
  unfold arcRoot
  rw [mul_pow, Real.sq_sqrt hrad]
  unfold arcRadicand
  ring

theorem arc_root_abs {s : ℝ} (hs : s^2 ≤ arcC) :
    |arcRoot s| = Real.sqrt (doubleFamilyDelta (arcV s)) := by
  have h := arc_root_sq hs
  rw [← h, Real.sqrt_sq_eq_abs]

theorem arc_a_pos_branch {s : ℝ} (hs : s^2 ≤ arcC) (h : 0 ≤ s) :
    arcA s = doubleFamilyA (arcV s) 1 := by
  have hroot : 0 ≤ arcRoot s := mul_nonneg h (Real.sqrt_nonneg _)
  have he := arc_root_abs hs
  rw [abs_of_nonneg hroot] at he
  simp [arcA, doubleFamilyA, he]

theorem arc_a_neg_branch {s : ℝ} (hs : s^2 ≤ arcC) (h : s ≤ 0) :
    arcA s = doubleFamilyA (arcV s) (-1) := by
  have hroot : arcRoot s ≤ 0 := mul_nonpos_of_nonpos_of_nonneg h (Real.sqrt_nonneg _)
  have he := arc_root_abs hs
  rw [abs_of_nonpos hroot] at he
  simp [arcA, doubleFamilyA, ← he]


theorem arc_label_branch {s : ℝ} (hs : s^2 ≤ arcC) :
    arcLabel s = doubleFamilyLabel (arcV s) (if 0 ≤ s then 1 else -1) := by
  by_cases h : 0 ≤ s
  · simp only [if_pos h]
    simp [arcLabel, doubleFamilyLabel, arc_a_pos_branch hs h]
  · simp only [if_neg h]
    simp [arcLabel, doubleFamilyLabel, arc_a_neg_branch hs (le_of_not_ge h)]

theorem arc_label_physical {s : ℝ} (hs : s^2 ≤ arcC) :
    closedLabels (arcLabel s) := by
  obtain ⟨hv0,hv⟩ := arc_v_bounds hs
  rw [arc_label_branch hs]
  split_ifs <;> exact double_family_physical hv0 hv (by simp)

theorem arc_image {s : ℝ} (hs : s^2 ≤ arcC) :
    ruledSurface (arcLabel s) = doubleFamilyImage (arcV s) := by
  obtain ⟨hv0,hv⟩ := arc_v_bounds hs
  rw [arc_label_branch hs]
  split_ifs <;> exact double_family_image hv0 hv (by simp)

theorem arc_involution_image {s : ℝ} (hs : s^2 ≤ arcC) :
    ruledSurface (arcLabel (-s)) = ruledSurface (arcLabel s) := by
  have hn : (-s)^2 ≤ arcC := by simpa using hs
  rw [arc_image hn, arc_image hs, arc_v_neg]

theorem arc_involution_mirror_image {s : ℝ} (hs : s^2 ≤ arcC) :
    ruledSurface (arcMirror (-s)) = ruledSurface (arcMirror s) := by
  unfold arcMirror
  rw [surface_mirror, surface_mirror, arc_involution_image hs]


def arcEdgeQ (s : ℝ) : ℝ := (doubleFamilyImage (arcV s)).2.2 / (arcLabel s).2

theorem arc_edge_chart {s : ℝ} (hs : s^2 ≤ arcC) (hu : (arcLabel s).2 ≠ 0) :
    qChart (arcLabel s).1 = arcEdgeQ s := by
  have he := congrArg (fun p : ℝ × ℝ × ℝ => p.2.2) (arc_image hs)
  change (arcLabel s).2 * qChart (arcLabel s).1 = _ at he
  unfold arcEdgeQ
  rw [← he]
  field_simp


theorem arc_root_smooth {s : ℝ} (hs : s^2 ≤ arcC) :
    ContDiffAt ℝ ∞ arcRoot s := by
  obtain ⟨hv0,hv⟩ := arc_v_bounds hs
  obtain ⟨_,hm,hh,_⟩ := family_bounds hv0 hv
  have hc := arc_c_pos
  have hr : ContDiffAt ℝ ∞ arcRadicand (arcV s) := by
    unfold arcRadicand doubleFamilyH
    fun_prop (disch := positivity)
  have hvsm : ContDiffAt ℝ ∞ arcV s := by
    unfold arcV
    fun_prop
  have hroot := (hr.comp s hvsm).sqrt (ne_of_gt (arc_radicand_pos hv0 hv))
  exact contDiffAt_id.mul hroot

theorem arc_root_deriv_zero :
    HasDerivAt arcRoot (Real.sqrt (arcRadicand (arcV 0))) 0 := by
  have hc := arc_c_pos
  have hs : (0:ℝ)^2 ≤ arcC := by simpa using hc.le
  have hv0 := (arc_v_bounds hs).1
  have hv := (arc_v_bounds hs).2
  have hr := (arc_root_smooth hs)
  have hvsm : ContDiffAt ℝ ∞ arcV 0 := by unfold arcV; fun_prop
  have hm := (family_bounds hv0 hv).2.1
  have hh := (family_bounds hv0 hv).2.2.1
  have hrad : ContDiffAt ℝ ∞ arcRadicand (arcV 0) := by
    unfold arcRadicand doubleFamilyH
    fun_prop (disch := positivity)
  have hd := ((hrad.comp 0 hvsm).sqrt (ne_of_gt (arc_radicand_pos hv0 hv))).differentiableAt (by simp)
  have hp := (hasDerivAt_id (0:ℝ)).mul hd.hasDerivAt
  change HasDerivAt (fun x : ℝ => x * Real.sqrt (arcRadicand (arcV x))) _ _ at hp
  change HasDerivAt (fun x : ℝ => x * Real.sqrt (arcRadicand (arcV x))) _ _
  simpa [Function.comp_def] using hp


theorem arc_a_bounds {s : ℝ} (hs : s^2 ≤ arcC) :
    0 < arcA s ∧ arcA s ≤ 1 := by
  obtain ⟨hv0,hv⟩ := arc_v_bounds hs
  by_cases h : 0 ≤ s
  · rw [arc_a_pos_branch hs h]
    exact (family_root_bounds hv0 hv (Or.inl rfl)).imp_right (fun h => h.1)
  · rw [arc_a_neg_branch hs (le_of_not_ge h)]
    exact (family_root_bounds hv0 hv (Or.inr rfl)).imp_right (fun h => h.1)

theorem arc_a_smooth {s : ℝ} (hs : s^2 ≤ arcC) :
    ContDiffAt ℝ ∞ arcA s := by
  obtain ⟨hv0,hv⟩ := arc_v_bounds hs
  have hh := (family_bounds hv0 hv).2.2.1
  have hx : ContDiffAt ℝ ∞ doubleFamilyX (arcV s) := by
    unfold doubleFamilyX doubleFamilyH
    fun_prop (disch := positivity)
  have hvsm : ContDiffAt ℝ ∞ arcV s := by unfold arcV; fun_prop
  exact ((hx.comp s hvsm).add (arc_root_smooth hs)).div_const 2

theorem arc_label_smooth {s : ℝ} (hs : s^2 ≤ arcC) :
    ContDiffAt ℝ ∞ arcLabel s := by
  obtain ⟨ha0,ha1⟩ := arc_a_bounds hs
  obtain ⟨hv0,hv⟩ := arc_v_bounds hs
  have hh := (family_bounds hv0 hv).2.2.1
  have ha := arc_a_smooth hs
  have hvsm : ContDiffAt ℝ ∞ arcV s := by unfold arcV; fun_prop
  have hl : ContDiffAt ℝ ∞ doubleFamilyL (arcV s) := by
    unfold doubleFamilyL doubleFamilyH
    fun_prop (disch := positivity)
  have hc : ContDiffAt ℝ ∞ (fun x : ℝ => 1-arcA x) s := contDiffAt_const.sub ha
  have ht := (Real.contDiffAt_arccos (by linarith : 1-arcA s ≠ -1)
    (by linarith : 1-arcA s ≠ 1)).comp s hc
  have hu := (ha.sub (hl.comp s hvsm)).div (contDiffAt_const.mul ha)
    (by positivity : 2*arcA s ≠ 0)
  exact ht.prodMk hu


theorem arc_edge_q_smooth {s : ℝ} (hs : s^2 ≤ arcC) (hu : (arcLabel s).2 ≠ 0) :
    ContDiffAt ℝ ∞ arcEdgeQ s := by
  obtain ⟨hv0,hv⟩ := arc_v_bounds hs
  have hvsm : ContDiffAt ℝ ∞ arcV s := by unfold arcV; fun_prop
  have him := (double_image_smooth ⟨hv0,hv⟩).comp s hvsm
  have hlabel := arc_label_smooth hs
  exact (him.snd.snd).div hlabel.snd hu

theorem arc_label_cos {s : ℝ} (hs : s^2 ≤ arcC) :
    Real.cos (arcLabel s).1 = 1-arcA s := by
  obtain ⟨ha0,ha1⟩ := arc_a_bounds hs
  exact Real.cos_arccos (by linarith) (by linarith)

theorem arc_label_injective {s t : ℝ} (hs : s^2 ≤ arcC) (ht : t^2 ≤ arcC)
    (h : arcLabel s = arcLabel t) : s = t := by
  obtain ⟨hs0,hs1⟩ := arc_v_bounds hs
  obtain ⟨ht0,ht1⟩ := arc_v_bounds ht
  have him : doubleFamilyImage (arcV s) = doubleFamilyImage (arcV t) := by
    rw [← arc_image hs, ← arc_image ht, h]
  have hv : arcV s = arcV t := double_image_injective ⟨hs0,hs1⟩ ⟨ht0,ht1⟩ him
  have hcos := congrArg (fun p : ℝ × ℝ => Real.cos p.1) h
  rw [arc_label_cos hs, arc_label_cos ht] at hcos
  have ha : arcA s = arcA t := by linarith
  unfold arcA at ha
  rw [hv] at ha
  have hr : arcRoot s = arcRoot t := by linarith
  unfold arcRoot at hr
  rw [hv] at hr
  have hp : 0 < Real.sqrt (arcRadicand (arcV t)) :=
    Real.sqrt_pos.2 (arc_radicand_pos ht0 ht1)
  exact mul_right_cancel₀ (ne_of_gt hp) hr


theorem arc_v_deriv (s : ℝ) : HasDerivAt arcV (-2*s) s := by
  have h := (hasDerivAt_const s arcC).sub ((hasDerivAt_id s).pow 2)
  change HasDerivAt (fun x : ℝ => arcC-x^2) _ _ at h
  change HasDerivAt (fun x : ℝ => arcC-x^2) _ _
  convert h using 1 <;> simp [id_eq]

theorem arc_l_deriv {s : ℝ} (hs : s^2 ≤ arcC) :
    HasDerivAt (fun x => doubleFamilyL (arcV x))
      ((2*(9*(arcV s)^4+8*(arcV s)^3+22*(arcV s)^2+8*(arcV s)+1)/
        doubleFamilyH (arcV s)^2)*(-2*s)) s :=
  (double_L_deriv (arc_v_bounds hs).1).comp s (arc_v_deriv s)

theorem arc_l_deriv_ne {s : ℝ} (hs : s^2 ≤ arcC) (hne : s ≠ 0) :
    (2*(9*(arcV s)^4+8*(arcV s)^3+22*(arcV s)^2+8*(arcV s)+1)/
        doubleFamilyH (arcV s)^2)*(-2*s) ≠ 0 := by
  have hv0 := (arc_v_bounds hs).1
  have hh := (family_bounds hv0 (arc_v_bounds hs).2).2.2.1
  have hp : 0 < 2*(9*(arcV s)^4+8*(arcV s)^3+22*(arcV s)^2+8*(arcV s)+1)/
      doubleFamilyH (arcV s)^2 := by positivity
  exact mul_ne_zero (ne_of_gt hp) (mul_ne_zero (by norm_num) hne)


theorem arc_a_deriv_zero :
    HasDerivAt arcA (Real.sqrt (arcRadicand (arcV 0))/2) 0 := by
  have hc := arc_c_pos
  have hs : (0:ℝ)^2 ≤ arcC := by simpa using hc.le
  obtain ⟨hv0,hv⟩ := arc_v_bounds hs
  have hh := (family_bounds hv0 hv).2.2.1
  have hx : ContDiffAt ℝ ∞ doubleFamilyX (arcV 0) := by
    unfold doubleFamilyX doubleFamilyH
    fun_prop (disch := positivity)
  have hdv : HasDerivAt arcV 0 0 := by simpa using arc_v_deriv 0
  have hdx := (hx.differentiableAt (by simp)).hasDerivAt.comp 0 hdv
  have h := (hdx.add arc_root_deriv_zero).div_const 2
  change HasDerivAt (fun x : ℝ => (doubleFamilyX (arcV x)+arcRoot x)/2) _ _ at h
  change HasDerivAt (fun x : ℝ => (doubleFamilyX (arcV x)+arcRoot x)/2) _ _
  simpa [Function.comp_def] using h

theorem arc_a_deriv_zero_pos : 0 < Real.sqrt (arcRadicand (arcV 0))/2 := by
  have hc := arc_c_pos
  have hs : (0:ℝ)^2 ≤ arcC := by simpa using hc.le
  exact div_pos (Real.sqrt_pos.2 (arc_radicand_pos (arc_v_bounds hs).1 (arc_v_bounds hs).2)) (by norm_num)


theorem arc_mirror_injective {s t : ℝ} (hs : s^2 ≤ arcC) (ht : t^2 ≤ arcC)
    (h : arcMirror s = arcMirror t) : s = t := by
  apply arc_label_injective hs ht
  apply Prod.ext
  · have hfst := congrArg Prod.fst h
    dsimp [arcMirror] at hfst
    linarith
  · simpa [arcMirror] using congrArg (fun p : ℝ × ℝ => p.2) h

theorem arc_mirror_smooth {s : ℝ} (hs : s^2 ≤ arcC) :
    ContDiffAt ℝ ∞ arcMirror s := by
  have h := arc_label_smooth hs
  exact h.fst.neg.prodMk h.snd


def arcZFactor (v : ℝ) : ℝ :=
  2*Real.sqrt 2*Real.sqrt ((1+v)*(v^2+3))/(doubleFamilyH v*Real.sqrt (1-v))

theorem arc_image_z_factor (v : ℝ) :
    (doubleFamilyImage v).2.2 = v*arcZFactor v := by
  dsimp [doubleFamilyImage, arcZFactor]
  ring

theorem arc_z_factor_smooth_zero : ContDiffAt ℝ ∞ arcZFactor 0 := by
  unfold arcZFactor doubleFamilyH
  fun_prop (disch := norm_num)

theorem arc_z_factor_zero_pos : 0 < arcZFactor 0 := by
  norm_num [arcZFactor, doubleFamilyH]

theorem arc_edge_q_deriv {s : ℝ} (hs : s^2 = arcC) (hu : (arcLabel s).2 ≠ 0) :
    HasDerivAt arcEdgeQ ((arcZFactor 0 * (-2*s))/(arcLabel s).2) s := by
  have hv : arcV s = 0 := by unfold arcV; linarith
  have hle : s^2 ≤ arcC := hs.le
  have hfac := (arc_z_factor_smooth_zero.differentiableAt (by simp)).hasDerivAt
  have hz := (hasDerivAt_id (0:ℝ)).mul hfac
  change HasDerivAt (fun x : ℝ => x*arcZFactor x) _ _ at hz
  have hz' : HasDerivAt (fun x : ℝ => (doubleFamilyImage x).2.2) (arcZFactor 0) 0 := by
    convert hz using 1
    · funext x; exact arc_image_z_factor x
    · simp
  have hz_at : HasDerivAt (fun x : ℝ => (doubleFamilyImage x).2.2) (arcZFactor 0) (arcV s) := by
    simpa [hv] using hz'
  have hzcomp := hz_at.comp s (arc_v_deriv s)
  have hlabel := ((arc_label_smooth hle).snd.differentiableAt (by simp)).hasDerivAt
  have hz0 : (doubleFamilyImage (arcV s)).2.2 = 0 := by rw [hv, arc_image_z_factor]; simp
  have hd := hzcomp.div hlabel hu
  change HasDerivAt (fun x : ℝ => (doubleFamilyImage (arcV x)).2.2 / (arcLabel x).2) _ _ at hd
  change HasDerivAt (fun x : ℝ => (doubleFamilyImage (arcV x)).2.2 / (arcLabel x).2) _ _
  convert hd using 1
  simp only [Function.comp_apply, hz0, zero_mul, sub_zero]
  field_simp

theorem arc_edge_q_deriv_ne {s : ℝ} (hs : s^2 = arcC) (hu : (arcLabel s).2 ≠ 0) :
    (arcZFactor 0 * (-2*s))/(arcLabel s).2 ≠ 0 := by
  have hc := arc_c_pos
  have hn : s ≠ 0 := by intro h; subst s; norm_num at hs; linarith
  exact div_ne_zero (mul_ne_zero (ne_of_gt arc_z_factor_zero_pos)
    (mul_ne_zero (by norm_num) hn)) hu


theorem arc_edge_positive_u {s : ℝ} (hs : s^2 = arcC) (hspos : 0 < s) :
    (arcLabel s).2 = 2/5 := by
  have hv : arcV s = 0 := by unfold arcV; linarith
  rw [arc_label_branch hs.le, if_pos hspos.le, hv]
  norm_num [doubleFamilyLabel, doubleFamilyA, doubleFamilyDelta, doubleFamilyX,
    doubleFamilyY, doubleFamilyL, doubleFamilyH]

theorem arc_positive_edge_regular {s : ℝ} (hs : s^2 = arcC) (hspos : 0 < s) :
    HasDerivAt arcEdgeQ ((arcZFactor 0 * (-2*s))/(2/5)) s ∧
      (arcZFactor 0 * (-2*s))/(2/5) ≠ 0 := by
  have hu : (arcLabel s).2 ≠ 0 := by rw [arc_edge_positive_u hs hspos]; norm_num
  constructor
  · simpa [arc_edge_positive_u hs hspos] using arc_edge_q_deriv hs hu
  · simpa [arc_edge_positive_u hs hspos] using arc_edge_q_deriv_ne hs hu

end
end RuledV5
