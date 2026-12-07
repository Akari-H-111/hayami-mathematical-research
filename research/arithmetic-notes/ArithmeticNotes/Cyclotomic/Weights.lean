import ArithmeticNotes.Cyclotomic.Saturation
import ArithmeticNotes.Cyclotomic.Endpoint
namespace CyclotomicWeights

open Cyclotomic Finset Polynomial Endpoint

abbrev Domain (z : ℂ) := Generated (OverBudget z)

abbrev Subsets (q n : Positive) := {A : Finset ℕ // A ⊆ labels q.val n.val}

abbrev Family (z : ℂ) := (q n : Positive) → Domain z q n → Subsets q n → ℝ

noncomputable def amplitude (z : ℂ) (m : ℕ) : ℝ := ‖(cyclotomic m ℂ).eval z‖

private theorem tower_dvd {q n : Positive} (h : TowerArrow q n) : q.val ∣ n.val := by
  obtain ⟨i, j, _, hij, hq, hn⟩ := h
  rw [hq, hn]
  exact coordinate_dvd.mpr ⟨(by decide : 1 ≤ 2), hij⟩

theorem domain_dvd {z : ℂ} (hz : IsPrimitiveRoot z 5) {q n : Positive}
    (h : Domain z q n) : q.val ∣ n.val :=
  ((primitive_fifth_global_saturation hz q n).mp h).elim (fun hb => hb.1) tower_dvd

theorem compose {z : ℂ} {q r n : Positive} (h : Domain z q r) (g : Domain z r n) :
    Domain z q n :=
  fun D closed fixed seed => closed.compose (h D closed fixed seed) (g D closed fixed seed)

private theorem partition {q r n : Positive} (qr : q.val ∣ r.val) (rn : r.val ∣ n.val) :
    Disjoint (labels q.val r.val) (labels r.val n.val) ∧
      labels q.val r.val ∪ labels r.val n.val = labels q.val n.val := by
  refine ⟨Finset.disjoint_left.mpr (fun m h g =>
    ((mem_labels r.property n.property).mp g).2 ((mem_labels q.property r.property).mp h).1), ?_⟩
  ext m
  simp only [Finset.mem_union, mem_labels q.property r.property, mem_labels r.property n.property,
    mem_labels q.property n.property]
  constructor
  · rintro (⟨hr, hq⟩ | ⟨hn, hr⟩)
    · exact ⟨dvd_trans hr rn, hq⟩
    · exact ⟨hn, fun hq => hr (dvd_trans hq qr)⟩
  · intro ⟨hn, hq⟩
    by_cases hr : m ∣ r.val
    · exact Or.inl ⟨hr, hq⟩
    · exact Or.inr ⟨hn, hr⟩

def unite {q r n : Positive} (qr : q.val ∣ r.val) (rn : r.val ∣ n.val)
    (A : Subsets q r) (B : Subsets r n) : Subsets q n :=
  ⟨A.val ∪ B.val, by
    rw [← (partition qr rn).2]
    exact Finset.union_subset_union A.property B.property⟩

def addLabel {q n : Positive} (A : Subsets q n) (m : ℕ) (hm : m ∈ labels q.val n.val) :
    Subsets q n :=
  ⟨insert m A.val, Finset.insert_subset_iff.mpr ⟨hm, A.property⟩⟩

structure IsExtension {z : ℂ} (hz : IsPrimitiveRoot z 5) (w : Family z) : Prop where
  positive (q n : Positive) (h : Domain z q n) (A : Subsets q n) : 0 < w q n h A
  empty (q n : Positive) (h : Domain z q n) : w q n h ⟨∅, Finset.empty_subset _⟩ = q.val
  full (q n : Positive) (h : Domain z q n) :
    w q n h ⟨labels q.val n.val, Finset.Subset.rfl⟩ = n.val
  edge (q n : Positive) (h : Domain z q n) (A : Subsets q n) (m : ℕ)
      (hm : m ∈ labels q.val n.val) :
    m ∉ A.val → w q n h A * amplitude z m ≤ w q n h (addLabel A m hm)
  fixed (q n : Positive) (h : Domain z q n) (A : Subsets q n) : BudgetArrow (OverBudget z) q n →
    w q n h A = (q.val : ℝ) * A.val.prod budget
  glue {q r n} (h : Domain z q r) (g : Domain z r n) (A : Subsets q r) (B : Subsets r n) :
    w q r h A * w r n g B / (r.val : ℝ) =
      w q n (compose h g) (unite (domain_dvd hz h) (domain_dvd hz g) A B)

noncomputable def multiplier (z : ℂ) (q n : Positive) : ℕ → ℝ := by
  classical
  exact if BudgetArrow (OverBudget z) q n then budget else amplitude z

noncomputable def canonical (z : ℂ) : Family z :=
  fun q n _ A => (q.val : ℝ) * A.val.prod (multiplier z q n)

private theorem label_gt_one {q n : Positive} {m : ℕ}
    (hm : m ∈ labels q.val n.val) : 1 < m := by
  obtain ⟨hd, hn⟩ := (mem_labels q.property n.property).mp hm
  have hp := Nat.pos_of_dvd_of_pos hd n.property
  have h1 : m ≠ 1 := fun h => hn (h ▸ one_dvd _)
  omega

private theorem base_labels {q n : Positive} (h : TowerArrow q n) :
    (4 ∈ labels q.val n.val) ∧ (20 ∈ labels q.val n.val) := by
  obtain ⟨i, j, hi, hij, hq, hn⟩ := h
  have hn4 : 4 ∣ n.val := hn ▸ Nat.dvd_mul_right 4 (5 ^ j)
  have hn20 : 20 ∣ n.val := hn ▸ coordinate_dvd.mpr ⟨Nat.le_refl 2, Nat.le_trans hi hij⟩
  have hq4 : ¬ 4 ∣ q.val := by
    intro h
    have hc : 2 ^ 2 * 5 ^ 0 ∣ 2 ^ 1 * 5 ^ i := by norm_num [hq, pow_one] at h ⊢; exact h
    exact (by decide : ¬ 2 ≤ 1) (coordinate_dvd.mp hc).1
  exact ⟨(mem_labels q.property n.property).mpr ⟨hn4, hq4⟩,
    (mem_labels q.property n.property).mpr ⟨hn20, fun h => hq4 (dvd_trans (by decide : 4 ∣ 20) h)⟩⟩

private theorem window_label_cases {R m : ℕ} (hm : m ∣ 4 * 5 ^ R) :
    m = 1 ∨ m = 2 ∨ m = 4 ∨ m = 5 ∨ m = 10 ∨ m = 20 ∨
    (∃ k, m = 5 ^ (k + 2)) ∨ (∃ k, m = 2 * 5 ^ (k + 2)) ∨
      (∃ k, m = 4 * 5 ^ (k + 2)) := by
  obtain ⟨d, e, hd, he, hde⟩ := Nat.dvd_mul.mp hm
  obtain ⟨k, _, rfl⟩ := (Nat.dvd_prime_pow Nat.prime_five).mp he
  have hdle : d ≤ 4 := Nat.le_of_dvd (by decide) hd
  have hdpos : 0 < d := Nat.pos_of_dvd_of_pos hd (by decide)
  have hdcase : d = 1 ∨ d = 2 ∨ d = 4 := by
    interval_cases d <;> norm_num at *
  rcases hdcase with rfl | rfl | rfl <;>
    cases k with
    | zero => simp_all
    | succ k =>
      cases k with
      | zero => simp_all
      | succ k =>
        simp_all [show k + 1 + 1 = k + 2 by omega]; aesop

private theorem other_labels {z : ℂ} (hz : IsPrimitiveRoot z 5) {q n : Positive}
    (h : TowerArrow q n) {m : ℕ} (hm : m ∈ labels q.val n.val) (h4 : m ≠ 4) (h20 : m ≠ 20) :
    amplitude z m = budget m := by
  obtain ⟨i, j, hi, _, hq, hn⟩ := h
  obtain ⟨hd, hnot⟩ := (mem_labels q.property n.property).mp hm
  have hq10 : 10 ∣ q.val := hq ▸ coordinate_dvd.mpr ⟨Nat.le_refl 1, hi⟩
  have hd' : m ∣ 4 * 5 ^ j := hn ▸ hd
  rcases window_label_cases hd' with rfl | rfl | rfl | rfl | rfl | rfl | e | e | e
  · exact (hnot (one_dvd _)).elim
  · exact (hnot (dvd_trans (by decide : 2 ∣ 10) hq10)).elim
  · exact (h4 rfl).elim
  · exact (hnot (dvd_trans (by decide : 5 ∣ 10) hq10)).elim
  · exact (hnot hq10).elim
  · exact (h20 rfl).elim
  · obtain ⟨k, rfl⟩ := e
    simp only [amplitude, budget, (ChannelValues.five_power_channel_values hz.pow_eq_one k).1,
      (ChannelValues.five_power_channel_values (z := 1) (by simp) k).1]
  · obtain ⟨k, rfl⟩ := e
    simp only [amplitude, budget, (ChannelValues.five_power_channel_values hz.pow_eq_one k).2.1,
      (ChannelValues.five_power_channel_values (z := 1) (by simp) k).2.1]
  · obtain ⟨k, rfl⟩ := e
    simp only [amplitude, budget, (ChannelValues.five_power_channel_values hz.pow_eq_one k).2.2,
      (ChannelValues.five_power_channel_values (z := 1) (by simp) k).2.2]

private theorem tower_endpoint {z : ℂ} (hz : IsPrimitiveRoot z 5) {q n : Positive}
    (h : TowerArrow q n) : (q.val : ℝ) * (labels q.val n.val).prod (amplitude z) = n.val := by
  let C : Finset ℕ := {4, 20}
  obtain ⟨h4, h20⟩ := base_labels h
  have hc : C ⊆ labels q.val n.val := by simpa [C, Finset.insert_subset_iff] using And.intro h4 h20
  have ac : C.prod (amplitude z) = 2 := by
    simpa [C, Finset.prod_insert, amplitude] using ChannelValues.four_twenty_norm_product hz.pow_eq_one
  have bc : C.prod budget = 2 := by
    simp [C, Finset.prod_insert, budget, ChannelValues.four_eval, (ChannelValues.twenty_exit hz).2]
    norm_num
  have rest : (labels q.val n.val \ C).prod (amplitude z) = (labels q.val n.val \ C).prod budget := by
    apply Finset.prod_congr rfl
    intro m hm
    obtain ⟨hm, hmc⟩ := Finset.mem_sdiff.mp hm
    exact other_labels hz h hm (fun e => hmc (by simp [C, e])) (fun e => hmc (by simp [C, e]))
  rw [← Finset.prod_sdiff (f := amplitude z) hc, rest, ac, ← bc, Finset.prod_sdiff hc]
  exact endpoint q.property n.property (tower_dvd h)

private theorem tower_positive {z : ℂ} (hz : IsPrimitiveRoot z 5) {q n : Positive}
    (h : TowerArrow q n) {m : ℕ} (hm : m ∈ labels q.val n.val) : 0 < amplitude z m := by
  have hprod : (labels q.val n.val).prod (amplitude z) ≠ 0 := by
    intro hp
    have hs := tower_endpoint hz h
    rw [hp, mul_zero] at hs
    exact (Nat.cast_ne_zero.mpr n.property.ne') hs.symm
  exact lt_of_le_of_ne (norm_nonneg _) ((Finset.prod_ne_zero_iff.mp hprod m hm).symm)

private theorem multiplier_properties {z : ℂ} (hz : IsPrimitiveRoot z 5) {q n : Positive}
    (h : Domain z q n) : (q.val : ℝ) * (labels q.val n.val).prod (multiplier z q n) = n.val ∧
      ∀ m ∈ labels q.val n.val, 0 < multiplier z q n m ∧ amplitude z m ≤ multiplier z q n m := by
  classical
  by_cases hb : BudgetArrow (OverBudget z) q n
  · simp only [multiplier, ite_eq_left hb]
    refine ⟨endpoint q.property n.property hb.1, ?_⟩
    intro m hm
    obtain ⟨hd, hnd⟩ := (mem_labels q.property n.property).mp hm
    have h1 := label_gt_one hm
    exact ⟨budget_pos h1, le_of_not_gt (fun hlt => hnd (hb.2 m ⟨h1, hlt⟩ hd))⟩
  · have ht := ((primitive_fifth_global_saturation hz q n).mp h).resolve_left hb
    simp only [multiplier, ite_eq_right hb]
    exact ⟨tower_endpoint hz ht, fun _ hm => ⟨tower_positive hz ht hm, le_rfl⟩⟩

private theorem multiplier_agrees {z : ℂ} (hz : IsPrimitiveRoot z 5)
    {q r n : Positive} (h : Domain z q r) (g : Domain z r n) :
    (∀ m ∈ labels q.val r.val, multiplier z q r m = multiplier z q n m) ∧
    (∀ m ∈ labels r.val n.val, multiplier z r n m = multiplier z q n m) := by
  classical
  have qr := domain_dvd hz h
  have rn := domain_dvd hz g
  have sat := budget_saturated (OverBudget z)
  by_cases hb : BudgetArrow (OverBudget z) q n
  · obtain ⟨h₁, h₂⟩ := sat.factor qr rn hb
    simp [multiplier, hb, h₁, h₂]
  · have ht := ((primitive_fifth_global_saturation hz q n).mp (compose h g)).resolve_left hb
    obtain ⟨apart, total⟩ := partition qr rn
    have for_budget {x y u v : Positive} (other : Domain z u v)
        (hn : ¬ BudgetArrow (OverBudget z) u v)
        (sub : labels x.val y.val ⊆ labels q.val n.val)
        (disj : Disjoint (labels x.val y.val) (labels u.val v.val))
        {m : ℕ} (hm : m ∈ labels x.val y.val) : budget m = amplitude z m := by
      have ⟨h4, h20⟩ := base_labels (((primitive_fifth_global_saturation hz u v).mp other).resolve_left hn)
      have hd := Finset.disjoint_left.mp disj hm
      exact (other_labels hz ht (sub hm) (fun e => hd (e.symm ▸ h4)) (fun e => hd (e.symm ▸ h20))).symm
    simp only [multiplier, ite_eq_right hb]
    constructor
    · intro m hm
      by_cases h₁ : BudgetArrow (OverBudget z) q r
      · rw [ite_eq_left h₁]
        exact for_budget g (fun g' => hb (sat.compose h₁ g'))
          (fun _ hm => total ▸ Finset.mem_union_left _ hm) apart hm
      · rw [ite_eq_right h₁]
    · intro m hm
      by_cases h₂ : BudgetArrow (OverBudget z) r n
      · rw [ite_eq_left h₂]
        exact for_budget h (fun h' => hb (sat.compose h' h₂))
          (fun _ hm => total ▸ Finset.mem_union_right _ hm) apart.symm hm
      · rw [ite_eq_right h₂]

theorem canonical_extension {z : ℂ} (hz : IsPrimitiveRoot z 5) :
    IsExtension hz (canonical z) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro q n h A
    exact mul_pos (Nat.cast_pos.mpr q.property)
      (Finset.prod_pos (fun m hm => ((multiplier_properties hz h).2 m (A.property hm)).1))
  · intro q n h
    simp [canonical]
  · exact fun _ _ h => (multiplier_properties hz h).1
  · intro q n h A m hm hn
    change (q.val * A.val.prod (multiplier z q n)) * amplitude z m ≤
      q.val * (insert m A.val).prod (multiplier z q n)
    rw [Finset.prod_insert hn]
    have hc : 0 ≤ (q.val : ℝ) * A.val.prod (multiplier z q n) :=
      mul_nonneg (Nat.cast_nonneg _) (Finset.prod_nonneg
        (fun m hm => ((multiplier_properties hz h).2 m (A.property hm)).1.le))
    calc
      _ ≤ ((q.val : ℝ) * A.val.prod (multiplier z q n)) * multiplier z q n m :=
        mul_le_mul_of_nonneg_left ((multiplier_properties hz h).2 m hm).2 hc
      _ = _ := by ac_rfl
  · intro q n h A hb
    classical
    simp [canonical, multiplier, hb]
  · intro q r n h g A B
    obtain ⟨agr₁, agr₂⟩ := multiplier_agrees hz h g
    have disj := (partition (domain_dvd hz h) (domain_dvd hz g)).1
    exact Endpoint.weights_glue (Nat.cast_ne_zero.mpr r.property.ne')
      (disj.mono A.property B.property) (fun _ hm => agr₁ _ (A.property hm))
      (fun _ hm => agr₂ _ (B.property hm))

theorem canonical_on_tower {z : ℂ} (hz : IsPrimitiveRoot z 5) {q n : Positive}
    (h : Domain z q n) (ht : TowerArrow q n) (A : Subsets q n) :
    canonical z q n h A = (q.val : ℝ) * A.val.prod (amplitude z) := by
  classical
  have bad20 := (primitive_fifth_ledger hz (by decide : 20 ∣ 4 * 5 ^ 1)).mpr (Or.inr rfl)
  simp [canonical, multiplier, ht.outside_budget bad20]

theorem unique_fixed_extension {z : ℂ} (hz : IsPrimitiveRoot z 5) :
    ∃! w : Family z, IsExtension hz w := by
  refine ⟨canonical z, canonical_extension hz, ?_⟩
  intro w hw
  funext q n h A
  classical
  by_cases hb : BudgetArrow (OverBudget z) q n
  · simpa [canonical, multiplier, hb] using hw.fixed q n h A hb
  · have ht := ((primitive_fifth_global_saturation hz q n).mp h).resolve_left hb
    let W (s : Finset ℕ) : ℝ := if hs : s ⊆ labels q.val n.val then w q n h ⟨s, hs⟩ else 0
    have zero : W ∅ = q.val := by simpa [W] using hw.empty q n h
    have full : W (labels q.val n.val) = n.val := by simpa [W] using hw.full q n h
    have edge s (hs : s ⊆ labels q.val n.val) m (hm : m ∈ labels q.val n.val) (hn : m ∉ s) :
        W s * amplitude z m ≤ W (insert m s) := by
      have hsub : insert m s ⊆ labels q.val n.val := Finset.insert_subset_iff.mpr ⟨hm, hs⟩
      simpa [W, hs, hsub, addLabel] using hw.edge q n h ⟨s, hs⟩ m hm hn
    have rigid := Endpoint.weight_rigidity (fun _ hm => tower_positive hz ht hm) edge
      (by rw [full, zero, tower_endpoint hz ht]) A.property
    simpa [W, A.property, zero, canonical, multiplier, hb] using rigid

end CyclotomicWeights
