import RuledV5.DoubleFamily

namespace RuledV5
noncomputable section
open scoped ContDiff

theorem double_L_deriv {v : ℝ} (hv : 0 ≤ v) :
    HasDerivAt doubleFamilyL (2*(9*v^4+8*v^3+22*v^2+8*v+1)/doubleFamilyH v^2) v := by
  have h : doubleFamilyH v ≠ 0 := by unfold doubleFamilyH; positivity
  have d := hasDerivAt_id' v
  have hn := ((d.const_add 1).mul (((d.pow 2).const_mul 3).const_add 1))
  have hd := (((d.pow 3).add ((d.pow 2).const_mul 7)).add (d.const_mul 3)).add_const 5
  apply (hn.div hd h).congr_deriv
  unfold doubleFamilyH
  simp only [Pi.pow_apply, Pi.add_apply, Pi.mul_apply]
  ring!

theorem double_L_strict : StrictMonoOn doubleFamilyL (Set.Icc 0 (Real.sqrt 5-2)) := by
  apply strictMonoOn_of_deriv_pos (convex_Icc _ _)
  · exact fun v hv => (double_L_deriv hv.1).continuousAt.continuousWithinAt
  · intro v hv
    have hv0 := (interior_subset hv).1
    rw [(double_L_deriv hv0).deriv]
    unfold doubleFamilyH
    positivity

theorem double_image_smooth {v : ℝ} (hv : v ∈ Set.Icc 0 (Real.sqrt 5-2)) :
    ContDiffAt ℝ ∞ doubleFamilyImage v := by
  obtain ⟨_,hm,hh,_⟩ := family_bounds hv.1 hv.2
  have hv0 := hv.1
  unfold doubleFamilyImage doubleFamilyL doubleFamilyH
  fun_prop (disch := positivity)

theorem double_image_injective :
    Set.InjOn doubleFamilyImage (Set.Icc 0 (Real.sqrt 5-2)) := by
  intro v hv w hw e
  have he : 1-doubleFamilyL v = 1-doubleFamilyL w := congrArg Prod.fst e
  exact double_L_strict.injOn hv hw (by linarith)

end
end RuledV5
