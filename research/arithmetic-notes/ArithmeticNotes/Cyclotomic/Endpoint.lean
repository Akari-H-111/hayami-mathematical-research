import Mathlib.RingTheory.Polynomial.Cyclotomic.Eval
import Mathlib.Algebra.Order.BigOperators.GroupWithZero.Finset
import Mathlib.Analysis.Complex.Polynomial.Basic

/-! The endpoint selector in Dirichlet–Mellin Coordinates, v0.10. -/

namespace Endpoint

open Finset Polynomial

variable {K : Type*}

/-- The primitive labels of the arrow from 1 to n have total weight n. -/
theorem cyclotomic_product [CommRing K] {n : ℕ} (hn : 0 < n) :
    ∏ m ∈ n.divisors.erase 1, (cyclotomic m K).eval 1 = (n : K) := by
  simpa [Polynomial.eval_prod] using congrArg (Polynomial.eval (1 : K)) (prod_cyclotomic_eq_geom_sum hn K)

/-- Requiring the endpoint for every arrow from 1 determines each primitive
weight. Labels 0 and 1 never occur in those products. -/
theorem weight_unique [Field K] [CharZero K] (weight : ℕ → K)
    (endpoint : ∀ n : ℕ, 0 < n → ∏ m ∈ n.divisors.erase 1, weight m = (n : K))
    (n : ℕ) (hn : 1 < n) : weight n = (cyclotomic n K).eval 1 := by
  induction n using Nat.strong_induction_on with
  | h n ih =>
    let labels := n.divisors.erase 1
    have pos : 0 < n := by omega
    have self : n ∈ labels := Finset.mem_erase.mpr
      ⟨by omega, Nat.mem_divisors.mpr ⟨dvd_refl _, pos.ne'⟩⟩
    have prior : ∏ m ∈ labels.erase n, weight m =
        ∏ m ∈ labels.erase n, (cyclotomic m K).eval 1 := by
      refine Finset.prod_congr rfl ?_
      intro m hm
      obtain ⟨hmn, hlabel⟩ := Finset.mem_erase.mp hm
      obtain ⟨hm1, hdiv⟩ := Finset.mem_erase.mp hlabel
      have hmpos := Nat.pos_of_mem_divisors hdiv
      have hle := Nat.le_of_dvd pos (Nat.mem_divisors.mp hdiv).1
      exact ih m (by omega) (by omega)
    have lhs := Finset.prod_erase_mul labels weight self
    have rhs := Finset.prod_erase_mul labels (fun m ↦ (cyclotomic m K).eval 1) self
    rw [show labels.prod weight = n from endpoint n pos] at lhs
    rw [show labels.prod _ = (n : K) from cyclotomic_product pos, ← prior] at rhs
    have nonzero : (∏ m ∈ labels.erase n, weight m) ≠ 0 := by
      intro h0
      have : (n : K) = 0 := by simpa [h0] using lhs.symm
      exact (Nat.cast_ne_zero.mpr pos.ne') this
    exact mul_left_cancel₀ nonzero (lhs.trans rhs.symm)

/-- All primitive channels introduced by divisibility must meet the fixed budget. -/
def Admissible (good : ℕ → Prop) (q n : ℕ) : Prop :=
  q ∣ n ∧ ∀ m, m ∣ n → ¬ m ∣ q → good m

theorem factorization_iff {good : ℕ → Prop} {q r n : ℕ} (qr : q ∣ r) (rn : r ∣ n) :
    Admissible good q n ↔ Admissible good q r ∧ Admissible good r n := by
  constructor
  · intro h
    exact ⟨⟨qr, fun m mr mq ↦ h.2 m (dvd_trans mr rn) mq⟩,
      ⟨rn, fun m mn mr ↦ h.2 m mn (fun mq ↦ mr (dvd_trans mq qr))⟩⟩
  · rintro ⟨left, right⟩
    refine ⟨dvd_trans qr rn, fun m mn mq ↦ ?_⟩
    by_cases mr : m ∣ r
    · exact left.2 m mr mq
    · exact right.2 m mn mr

section Weights

variable {ι : Type*} [DecidableEq ι] {labels : Finset ι}
  {a : ι → ℝ} {w : Finset ι → ℝ}

/-- Transport the elementary edge bounds along a path that adds the labels in t. -/
theorem path_bound (positive : ∀ m ∈ labels, 0 < a m)
    (edge : ∀ s ⊆ labels, ∀ m ∈ labels, m ∉ s → w s * a m ≤ w (insert m s))
    (s t : Finset ι) (apart : Disjoint s t) (within : s ∪ t ⊆ labels) :
    w s * t.prod a ≤ w (s ∪ t) := by
  induction t using Finset.induction_on with
  | empty => simp
  | @insert m t hm ih =>
    have ht : s ∪ t ⊆ labels := fun j hj ↦ within (by grind)
    have hml : m ∈ labels := within (by simp)
    have hd : Disjoint s t := apart.mono_right (Finset.subset_insert _ _)
    have hms : m ∉ s ∪ t := by
      have h := Finset.disjoint_left.mp apart
      grind
    calc
      w s * (insert m t).prod a = (w s * t.prod a) * a m := by
        rw [Finset.prod_insert hm]; ac_rfl
      _ ≤ w (s ∪ t) * a m := mul_le_mul_of_nonneg_right (ih hd ht) (positive m hml).le
      _ ≤ w (insert m (s ∪ t)) := edge _ ht m hml hms
      _ = w (s ∪ insert m t) := by congr 1; ext; simp

/-- If the product saturates the endpoint, every intermediate weight is forced. -/
theorem weight_rigidity (positive : ∀ m ∈ labels, 0 < a m)
    (edge : ∀ s ⊆ labels, ∀ m ∈ labels, m ∉ s → w s * a m ≤ w (insert m s))
    (saturated : w labels = w ∅ * labels.prod a) {s : Finset ι} (hs : s ⊆ labels) :
    w s = w ∅ * s.prod a := by
  have lower := path_bound positive edge ∅ s (by simp) (by simpa using hs)
  have upper := path_bound positive edge s (labels \ s) disjoint_sdiff
    (by rw [Finset.union_sdiff_of_subset hs])
  have split : labels.prod a = s.prod a * (labels \ s).prod a := by
    rw [← Finset.prod_union disjoint_sdiff, Finset.union_sdiff_of_subset hs]
  rw [Finset.union_sdiff_of_subset hs, saturated, split] at upper
  apply le_antisymm _ (by simpa using lower)
  exact (le_of_mul_le_mul_right (by simpa [mul_assoc] using upper)
    (Finset.prod_pos (fun m hm ↦ positive m (Finset.mem_sdiff.mp hm).1)))

/-- Multiplicative weights glue when each factor uses the direct arrow's
multipliers on its own labels. The common endpoint b cancels. -/
theorem weights_glue {q b : ℝ} (hb : b ≠ 0) {s t : Finset ι} (hd : Disjoint s t)
    {first second direct : ι → ℝ} (hs : ∀ m ∈ s, first m = direct m)
    (ht : ∀ m ∈ t, second m = direct m) :
    (q * s.prod first) * (b * t.prod second) / b = q * (s ∪ t).prod direct := by
  rw [Finset.prod_congr rfl hs, Finset.prod_congr rfl ht, Finset.prod_union hd]
  apply (div_eq_iff hb).2
  ac_rfl

end Weights

def labels (q n : ℕ) : Finset ℕ := n.divisors \ q.divisors

noncomputable def budget (m : ℕ) : ℝ := ‖(cyclotomic m ℂ).eval 1‖

/-- The complex norm at the endpoint equals the usual real cyclotomic budget. -/
theorem budget_eq_eval_one (m : ℕ) : budget m = (cyclotomic m ℝ).eval 1 := by
  have he := cyclotomic.eval_apply_ofReal 1 m
  rw [Complex.ofReal_one] at he
  rw [budget, he, Complex.norm_real, Real.norm_eq_abs,
    abs_of_nonneg (cyclotomic_nonneg m (le_refl (1 : ℝ)))]

theorem mem_labels {q n m : ℕ} (hq : 0 < q) (hn : 0 < n) :
    m ∈ labels q n ↔ m ∣ n ∧ ¬ m ∣ q := by
  simp [labels, Nat.mem_divisors, hq.ne', hn.ne']

theorem base_product {n : ℕ} (hn : 0 < n) :
    (n.divisors.erase 1).prod budget = n := by
  change (∏ m ∈ n.divisors.erase 1, ‖(cyclotomic m ℂ).eval 1‖) = (n : ℝ)
  simpa [norm_prod] using congrArg norm (Endpoint.cyclotomic_product (K := ℂ) hn)

theorem budget_pos {m : ℕ} (hm : 1 < m) : 0 < budget m := by
  have hpos : 0 < m := by omega
  have hprod : (m.divisors.erase 1).prod budget ≠ 0 := by
    rw [base_product hpos]
    exact_mod_cast hpos.ne'
  have hmem : m ∈ m.divisors.erase 1 := Finset.mem_erase.mpr
    ⟨by omega, Nat.mem_divisors.mpr ⟨dvd_refl _, hpos.ne'⟩⟩
  exact lt_of_le_of_ne (norm_nonneg _) ((Finset.prod_ne_zero_iff.mp hprod m hmem).symm)

theorem endpoint {q n : ℕ} (hq : 0 < q) (hn : 0 < n) (hd : q ∣ n) :
    (q : ℝ) * (labels q n).prod budget = n := by
  have split : q.divisors.erase 1 ∪ labels q n = n.divisors.erase 1 := by
    ext m
    simp only [Finset.mem_union, Finset.mem_erase, Nat.mem_divisors, mem_labels hq hn]
    by_cases mq : m ∣ q
    · simp [mq, dvd_trans mq hd, hq.ne', hn.ne']
    · have : m ≠ 1 := fun h ↦ mq (h ▸ one_dvd q)
      simp [mq, this, hn.ne']
  have apart : Disjoint (q.divisors.erase 1) (labels q n) :=
    Finset.disjoint_left.mpr fun _ hm hnew ↦
      (mem_labels hq hn |>.mp hnew).2 (Nat.mem_divisors.mp (Finset.mem_erase.mp hm).2).1
  rw [← base_product hq, ← Finset.prod_union apart, split, base_product hn]

end Endpoint
