import ArithmeticNotes.Cyclotomic.Values
import Mathlib.Analysis.Complex.Arg
import Mathlib.Data.Nat.Factorization.Basic
import Mathlib.RingTheory.Polynomial.Cyclotomic.Expand
import Mathlib.RingTheory.Polynomial.Cyclotomic.Eval
import Mathlib.Tactic.NormNum

namespace Cyclotomic

abbrev Window (R : Nat) := {n : Nat // n ∣ 4 * 5 ^ R}
abbrev Arrows (R : Nat) := Window R → Window R → Prop

def BudgetArrow (bad : Nat → Prop) {P : Nat → Prop} (q n : Subtype P) : Prop :=
  q.val ∣ n.val ∧ ∀ m, bad m → m ∣ n.val → m ∣ q.val

structure Saturated {P : Nat → Prop} (D : Subtype P → Subtype P → Prop) : Prop where
  compose : ∀ {q b n}, D q b → D b n → D q n
  factor : ∀ {q b n}, q.val ∣ b.val → b.val ∣ n.val → D q n → D q b ∧ D b n

def Horizontal {R : Nat} (q n : Window R) : Prop :=
  ∃ i j : Nat, 1 ≤ i ∧ i ≤ j ∧ j ≤ R ∧ q.val = 2 * 5 ^ i ∧ n.val = 4 * 5 ^ j

private theorem window_coordinates {R : Nat} (q : Window R) :
    ∃ a i : Nat, a ≤ 2 ∧ i ≤ R ∧ q.val = 2 ^ a * 5 ^ i := by
  obtain ⟨d, e, hd, he, hq⟩ := Nat.dvd_mul.mp q.property
  obtain ⟨a, ha, rfl⟩ := Nat.dvd_prime_pow Nat.prime_two |>.mp (show d ∣ 2 ^ 2 from hd)
  obtain ⟨i, hi, rfl⟩ := Nat.dvd_prime_pow (by decide : Nat.Prime 5) |>.mp he
  exact ⟨a, i, ha, hi, hq.symm⟩

theorem coordinate_dvd {a b i j : Nat} :
    2 ^ a * 5 ^ i ∣ 2 ^ b * 5 ^ j ↔ a ≤ b ∧ i ≤ j := by
  constructor
  · intro hd
    have coprime₂ : Nat.Coprime (2 ^ a) (5 ^ j) :=
      Nat.pow_gcd_pow_of_gcd_eq_one (by decide : Nat.gcd 2 5 = 1)
    have coprime₅ : Nat.Coprime (5 ^ i) (2 ^ b) :=
      Nat.pow_gcd_pow_of_gcd_eq_one (by decide : Nat.gcd 5 2 = 1)
    have ha := coprime₂.dvd_of_dvd_mul_right (Nat.dvd_trans (Nat.dvd_mul_right _ _) hd)
    have hi := coprime₅.dvd_of_dvd_mul_left (Nat.dvd_trans (Nat.dvd_mul_left _ _) hd)
    exact ⟨(Nat.pow_dvd_pow_iff_le_right (by decide : 1 < 2)).mp ha,
      (Nat.pow_dvd_pow_iff_le_right (by decide : 1 < 5)).mp hi⟩
  · rintro ⟨ha, hi⟩
    exact Nat.mul_dvd_mul (Nat.pow_dvd_pow _ ha) (Nat.pow_dvd_pow _ hi)

private def point (R a i : Nat) (ha : a ≤ 2) (hi : i ≤ R) : Window R :=
  ⟨2 ^ a * 5 ^ i, coordinate_dvd.mpr ⟨ha, hi⟩⟩

private theorem budget_iff {bad : Nat → Prop} {R : Nat}
    (ledger : ∀ m, m ∣ 4 * 5 ^ R → (bad m ↔ m = 10 ∨ m = 20))
    {q n : Window R} :
    BudgetArrow bad q n ↔
      (q.val ∣ n.val ∧ (10 ∣ n.val → 10 ∣ q.val) ∧ (20 ∣ n.val → 20 ∣ q.val)) := by
  constructor
  · rintro ⟨hd, h⟩
    exact ⟨hd,
      fun hn => h 10 ((ledger 10 (Nat.dvd_trans hn n.property)).mpr (Or.inl rfl)) hn,
      fun hn => h 20 ((ledger 20 (Nat.dvd_trans hn n.property)).mpr (Or.inr rfl)) hn⟩
  · rintro ⟨hd, h₁₀, h₂₀⟩
    refine ⟨hd, fun m hm hn => ?_⟩
    rcases (ledger m (Nat.dvd_trans hn n.property)).mp hm with rfl | rfl
    · exact h₁₀ hn
    · exact h₂₀ hn

private theorem vertical_budget {bad : Nat → Prop} {R a i j : Nat} (ha : a ≤ 2)
    (hi : 1 ≤ i) (hij : i ≤ j) (hj : j ≤ R)
    (ledger : ∀ m, m ∣ 4 * 5 ^ R → (bad m ↔ m = 10 ∨ m = 20)) :
    BudgetArrow bad (point R a i ha (Nat.le_trans hij hj)) (point R a j ha hj) := by
  apply (budget_iff ledger).mpr
  change
    (2 ^ a * 5 ^ i ∣ 2 ^ a * 5 ^ j) ∧
    ((2 ^ 1 * 5 ^ 1 ∣ 2 ^ a * 5 ^ j) → (2 ^ 1 * 5 ^ 1 ∣ 2 ^ a * 5 ^ i)) ∧
    ((2 ^ 2 * 5 ^ 1 ∣ 2 ^ a * 5 ^ j) → (2 ^ 2 * 5 ^ 1 ∣ 2 ^ a * 5 ^ i))
  simp only [coordinate_dvd]
  omega

theorem Horizontal.outside_budget {R : Nat} {bad : Nat → Prop} {q n : Window R}
    (ledger : ∀ m, m ∣ 4 * 5 ^ R → (bad m ↔ m = 10 ∨ m = 20))
    (h : Horizontal q n) : ¬ BudgetArrow bad q n := by
  obtain ⟨i, j, hi, hij, _, hq, hn⟩ := h
  intro hb
  have target : 20 ∣ n.val := by
    rw [hn]
    exact coordinate_dvd.mpr ⟨Nat.le_refl 2, Nat.le_trans hi hij⟩
  have source : 2 ^ 2 * 5 ^ 1 ∣ 2 ^ 1 * 5 ^ i := by
    simpa only [hq, pow_one, show (2 : Nat) ^ 2 = 4 by decide] using
      ((budget_iff ledger).mp hb).2.2 target
  exact (by decide : ¬ 2 ≤ 1) (coordinate_dvd.mp source).1

/-- Coherent Enlargements v0.03, saturation on the divisors of 4 * 5^R,
with the over-budget channels supplied by the channel ledger. -/
theorem finite_tower_saturation {R : Nat} (hR : 1 ≤ R) (bad : Nat → Prop)
    (ledger : ∀ m, m ∣ 4 * 5 ^ R → (bad m ↔ m = 10 ∨ m = 20))
    (q n : Window R) :
    (∀ D : Arrows R, Saturated D → (∀ {x y}, BudgetArrow bad x y → D x y) →
      D ⟨10, (point R 1 1 (by decide) hR).property⟩
        ⟨20, (point R 2 1 (by decide) hR).property⟩ → D q n) ↔
      BudgetArrow bad q n ∨ Horizontal q n := by
  constructor
  · intro h
    let D : Arrows R := fun x y => x.val ∣ y.val ∧ (10 ∣ y.val → 10 ∣ x.val)
    have closed : Saturated D := {
      compose := fun h₁ h₂ => ⟨Nat.dvd_trans h₁.1 h₂.1, fun hn => h₁.2 (h₂.2 hn)⟩
      factor := fun hx hy hv =>
        ⟨⟨hx, fun hb => hv.2 (Nat.dvd_trans hb hy)⟩, ⟨hy, fun hn => Nat.dvd_trans (hv.2 hn) hx⟩⟩ }
    have base : ∀ {x y}, BudgetArrow bad x y → D x y := fun hb =>
      ⟨hb.1, ((budget_iff ledger).mp hb).2.1⟩
    obtain ⟨hd, h₁₀⟩ := h D closed base
      ⟨(by decide : 10 ∣ 20), fun _ => Nat.dvd_refl 10⟩
    by_cases h₂₀ : 20 ∣ n.val → 20 ∣ q.val
    · exact Or.inl ((budget_iff ledger).mpr ⟨hd, h₁₀, h₂₀⟩)
    · obtain ⟨a, i, ha, hi, hq⟩ := window_coordinates q
      obtain ⟨b, j, hb, hj, hn⟩ := window_coordinates n
      have h₂₀n : 20 ∣ n.val := by
        by_cases hn : 20 ∣ n.val
        · exact hn
        · exact (h₂₀ (fun hpos => (hn hpos).elim)).elim
      have h₂₀q : ¬ 20 ∣ q.val := fun hpos => h₂₀ (fun _ => hpos)
      have h₁₀q := h₁₀ (Nat.dvd_trans (by decide : 10 ∣ 20) h₂₀n)
      rw [hq, hn, coordinate_dvd] at hd
      rw [hn, show 20 = 2 ^ 2 * 5 ^ 1 by decide, coordinate_dvd] at h₂₀n
      rw [hq, show 20 = 2 ^ 2 * 5 ^ 1 by decide, coordinate_dvd] at h₂₀q
      rw [hq, show 10 = 2 ^ 1 * 5 ^ 1 by decide, coordinate_dvd] at h₁₀q
      have ha' : a = 1 := by omega
      have hb' : b = 2 := by omega
      exact Or.inr ⟨i, j, h₁₀q.2, hd.2, hj, by simpa [ha'] using hq, by simpa [hb'] using hn⟩
  · rintro (hb | ⟨i, j, hi, hij, hj, hq, hn⟩) D closed base seed
    · exact base hb
    · have v := base (vertical_budget (by decide : 2 ≤ 2) (Nat.le_refl 1) (Nat.le_trans hi hij) hj ledger)
      have cross := closed.compose seed v
      have left : 10 ∣ q.val := by
        rw [hq]
        exact coordinate_dvd.mpr ⟨Nat.le_refl 1, hi⟩
      have right : q.val ∣ (point R 2 j (by decide) hj).val := by
        rw [hq]
        exact coordinate_dvd.mpr ⟨(by decide : 1 ≤ 2), hij⟩
      have hn' : n = point R 2 j (by decide) hj := Subtype.ext hn
      rw [hn']
      exact (closed.factor left right cross).2

abbrev Positive := {n : Nat // 0 < n}

def TowerArrow (q n : Positive) : Prop :=
  ∃ i j : Nat, 1 ≤ i ∧ i ≤ j ∧ q.val = 2 * 5 ^ i ∧ n.val = 4 * 5 ^ j

def Generated (bad : Nat → Prop) (q n : Positive) : Prop :=
  ∀ D : Positive → Positive → Prop, Saturated D →
    (∀ {x y}, BudgetArrow bad x y → D x y) → D ⟨10, by decide⟩ ⟨20, by decide⟩ → D q n

theorem budget_saturated (bad : Nat → Prop) :
    Saturated (BudgetArrow bad : Positive → Positive → Prop) where
  compose h g := ⟨Nat.dvd_trans h.1 g.1, fun m hm hn => h.2 m hm (g.2 m hm hn)⟩
  factor hqb hbn h := ⟨⟨hqb, fun m hm hb => h.2 m hm (Nat.dvd_trans hb hbn)⟩,
    ⟨hbn, fun m hm hn => Nat.dvd_trans (h.2 m hm hn) hqb⟩⟩

private theorem enters_tower {bad : Nat → Prop} (bad10 : bad 10) {q n : Positive} {i : Nat}
    (hn : n.val = 2 * 5 ^ i) (h : BudgetArrow bad q n) (hi : 1 ≤ i) :
    ∃ k, 1 ≤ k ∧ k ≤ i ∧ q.val = 2 * 5 ^ k := by
  have qwin : q.val ∣ 4 * 5 ^ i := Nat.dvd_trans h.1
    (hn ▸ coordinate_dvd.mpr ⟨(by decide : 1 ≤ 2), Nat.le_refl i⟩)
  obtain ⟨a, k, _, _, hq⟩ := window_coordinates (⟨q.val, qwin⟩ : Window i)
  change q.val = 2 ^ a * 5 ^ k at hq
  have h10 : 10 ∣ q.val := h.2 10 bad10 (hn ▸ coordinate_dvd.mpr ⟨Nat.le_refl 1, hi⟩)
  have hd : 2 ^ a * 5 ^ k ∣ 2 ^ 1 * 5 ^ i := by simpa only [hq, hn, pow_one] using h.1
  rw [coordinate_dvd] at hd
  rw [hq, show 10 = 2 ^ 1 * 5 ^ 1 by decide, coordinate_dvd] at h10
  have ha : a = 1 := by omega
  exact ⟨k, h10.2, hd.2, by simpa [ha] using hq⟩

private theorem leaves_tower {bad : Nat → Prop} (bad40 : bad 40)
    (badPrime : ∀ p : Nat, p.Prime → p ≠ 2 → p ≠ 5 → bad (5 * p))
    {q n : Positive} {j : Nat} (hj : 1 ≤ j) (hq : q.val = 4 * 5 ^ j)
    (h : BudgetArrow bad q n) :
    ∃ k, j ≤ k ∧ n.val = 4 * 5 ^ k := by
  obtain ⟨c, hc⟩ := h.1
  have h₅n : 5 ∣ n.val := Nat.dvd_trans
    (hq ▸ coordinate_dvd.mpr ⟨(by decide : 0 ≤ 2), hj⟩) h.1
  have only_five {p : Nat} (hp : p.Prime) (hpc : p ∣ c) : p = 5 := by
    by_contra hp5
    by_cases hp2 : p = 2
    · subst p
      have h₄₀n : 40 ∣ n.val := by
        rw [hc, hq]
        exact Nat.dvd_trans (show 40 ∣ (4 * 5 ^ j) * 2 by
          rw [Nat.mul_right_comm, show (4 : Nat) * 2 = 2 ^ 3 by decide]
          exact coordinate_dvd.mpr ⟨Nat.le_refl 3, hj⟩) (Nat.mul_dvd_mul_left _ hpc)
      have h₄₀q := h.2 40 bad40 h₄₀n
      rw [hq, show 40 = 2 ^ 3 * 5 ^ 1 by decide, show (4 : Nat) = 2 ^ 2 by decide,
        coordinate_dvd] at h₄₀q
      omega
    · have hpn : p ∣ n.val := hc ▸ Nat.dvd_mul_left_of_dvd hpc q.val
      have h₅p : 5 * p ∣ n.val :=
        Nat.Prime.dvd_mul_of_dvd_ne (Ne.symm hp5) (by decide) hp h₅n hpn
      have hpq := Nat.dvd_trans (Nat.dvd_mul_left p 5) (h.2 _ (badPrime p hp hp2 hp5) h₅p)
      rw [hq, hp.dvd_mul] at hpq
      exact hpq.elim (fun h4 => hp2 ((Nat.prime_dvd_prime_iff_eq hp Nat.prime_two).mp
          (hp.dvd_of_dvd_pow (show p ∣ 2 ^ 2 from h4))))
        (fun h5 => hp5 ((Nat.prime_dvd_prime_iff_eq hp (by decide : Nat.Prime 5)).mp (hp.dvd_of_dvd_pow h5)))
  have hc0 : c ≠ 0 := fun h0 => n.property.ne' (by simp [hc, h0])
  have hc5 : c = 5 ^ c.factorization 5 := by
    apply Nat.eq_pow_of_factorization_eq_single hc0
    ext p
    by_cases h : p = 5
    · simp [h]
    rw [Finsupp.single_eq_of_ne h]
    by_cases hp : p.Prime
    · exact Nat.factorization_eq_zero_of_not_dvd (fun hd => h (only_five hp hd))
    · exact Nat.factorization_eq_zero_of_not_prime c hp
  exact ⟨j + c.factorization 5, Nat.le_add_right _ _, by rw [hc, hq, pow_add, ← Nat.mul_assoc, ← hc5]⟩

private theorem global_vertical {bad : Nat → Prop} {q n : Positive} {a i j : Nat}
    (ledger : ∀ R m, 1 ≤ R → m ∣ 4 * 5 ^ R → (bad m ↔ m = 10 ∨ m = 20))
    (ha : a ≤ 2) (hi : 1 ≤ i) (hij : i ≤ j) (hq : q.val = 2 ^ a * 5 ^ i)
    (hn : n.val = 2 ^ a * 5 ^ j) : BudgetArrow bad q n := by
  have h := vertical_budget ha hi hij (Nat.le_refl j) (fun m => ledger j m (Nat.le_trans hi hij))
  simpa only [BudgetArrow, point, hq, hn] using h

/-- Exact saturation on the full positive divisibility poset. -/
theorem global_tower_saturation (bad : Nat → Prop)
    (ledger : ∀ R m, 1 ≤ R → m ∣ 4 * 5 ^ R → (bad m ↔ m = 10 ∨ m = 20))
    (bad40 : bad 40)
    (badPrime : ∀ p : Nat, p.Prime → p ≠ 2 → p ≠ 5 → bad (5 * p))
    (q n : Positive) :
    Generated bad q n ↔ BudgetArrow bad q n ∨ TowerArrow q n := by
  let D (x y : Positive) := BudgetArrow bad x y ∨ TowerArrow x y
  have closed : Saturated D := by
    constructor
    · intro x b y h g
      rcases h with h | ⟨i, j, hi, hij, hx, hb⟩ <;>
        rcases g with g | ⟨k, l, hk, hkl, hb', hy⟩
      · exact Or.inl ((budget_saturated bad).compose h g)
      · have bad10 := (ledger 1 10 (by decide) (by decide)).mpr (Or.inl rfl)
        obtain ⟨i, hi, hik, hx⟩ := enters_tower bad10 hb' h hk
        exact Or.inr ⟨i, l, hi, Nat.le_trans hik hkl, hx, hy⟩
      · obtain ⟨k, hjk, hy⟩ := leaves_tower bad40 badPrime (Nat.le_trans hi hij) hb g
        exact Or.inr ⟨i, k, hi, Nat.le_trans hij hjk, hx, hy⟩
      · have hd : 2 ^ 2 * 5 ^ j ∣ 2 ^ 1 * 5 ^ k :=
          dvd_of_eq (hb.symm.trans hb')
        have := (coordinate_dvd.mp hd).1
        omega
    · intro x b y hxb hby h
      rcases h with h | ⟨i, j, hi, hij, hx, hy⟩
      · obtain ⟨h₁, h₂⟩ := (budget_saturated bad).factor hxb hby h
        exact ⟨Or.inl h₁, Or.inl h₂⟩
      · have hwin : b.val ∣ 4 * 5 ^ j := hy ▸ hby
        obtain ⟨a, k, ha, hkj, hb⟩ := window_coordinates (⟨b.val, hwin⟩ : Window j)
        change b.val = 2 ^ a * 5 ^ k at hb
        have coords : 2 ^ 1 * 5 ^ i ∣ 2 ^ a * 5 ^ k := by
          simpa only [hx, hb, pow_one] using hxb
        obtain ⟨ha₁, hik⟩ := coordinate_dvd.mp coords
        by_cases a₁ : a = 1
        · subst a
          exact ⟨Or.inl (global_vertical ledger ha hi hik hx hb),
            Or.inr ⟨k, j, Nat.le_trans hi hik, hkj, hb, hy⟩⟩
        · have a₂ : a = 2 := by omega
          subst a
          exact ⟨Or.inr ⟨i, k, hi, hik, hx, hb⟩,
            Or.inl (global_vertical ledger ha (Nat.le_trans hi hik) hkj hb hy)⟩
  refine ⟨fun h => h D closed Or.inl (Or.inr ⟨1, 1, le_rfl, le_rfl, rfl, rfl⟩), ?_⟩
  rintro (h | ⟨i, j, hi, hij, hq, hn⟩) E sat base seed
  · exact base h
  · have v : BudgetArrow bad (⟨20, by decide⟩ : Positive) n :=
      global_vertical ledger (by decide : 2 ≤ 2) (Nat.le_refl 1) (Nat.le_trans hi hij) rfl hn
    have left : 10 ∣ q.val := by
      rw [hq]
      exact coordinate_dvd.mpr ⟨Nat.le_refl 1, hi⟩
    have right : q.val ∣ n.val := by
      rw [hq, hn]
      exact coordinate_dvd.mpr ⟨(by decide : 1 ≤ 2), hij⟩
    exact (sat.factor left right (sat.compose seed (base v))).2

open Polynomial Finset

noncomputable def OverBudget (z : ℂ) (m : Nat) : Prop :=
  1 < m ∧ ‖(cyclotomic m ℂ).eval 1‖ < ‖(cyclotomic m ℂ).eval z‖

private theorem two_pow_eval_lt {z : ℂ} (h : IsPrimitiveRoot z 5) (a : Nat) :
    ‖(cyclotomic (2 ^ (a + 1)) ℂ).eval z‖ <
      ‖(cyclotomic (2 ^ (a + 1)) ℂ).eval 1‖ := by
  have hz := Complex.norm_eq_one_of_pow_eq_one h.pow_eq_one (by decide)
  have hzne : z ^ (2 ^ a) ≠ 1 := fun he => (by decide : ¬ 5 ∣ 2)
    ((by decide : Nat.Prime 5).dvd_of_dvd_pow ((h.pow_eq_one_iff_dvd _).mp he))
  rw [cyclotomic_prime_pow_eq_geom_sum Nat.prime_two]
  simpa [eval_finsetSum, Finset.sum_range_succ, show ‖(1 : ℂ) + 1‖ = 2 by norm_num] using
    (ChannelValues.norm_one_add_lt_two (by simp [hz] : ‖z ^ (2 ^ a)‖ = 1) hzne)

theorem prime_five_over_budget {z : ℂ} (h : IsPrimitiveRoot z 5) {p : ℕ}
    (hp : p.Prime) (hp5 : p ≠ 5) : OverBudget z (5 * p) := by
  obtain ⟨hval, hend⟩ := ChannelValues.fifth_prime_exit hp hp5 h
  exact ⟨by have := hp.two_le; omega, by simpa [hend] using hval⟩

theorem twenty_over_budget {z : ℂ} (h : IsPrimitiveRoot z 5) : OverBudget z 20 := by
  obtain ⟨hval, hend⟩ := ChannelValues.twenty_exit h
  exact ⟨by decide, by simpa [hend] using hval⟩

theorem forty_over_budget {z : ℂ} (h : IsPrimitiveRoot z 5) : OverBudget z 40 := by
  obtain ⟨hval, hend⟩ := ChannelValues.forty_exit h
  exact ⟨by decide, by simpa [hend] using hval⟩

private theorem eval_of_five_dvd {z : ℂ} (h : IsPrimitiveRoot z 5) {m : Nat} (hm : 5 ∣ m) :
    (cyclotomic (m * 5) ℂ).eval z = (cyclotomic (m * 5) ℂ).eval 1 := by
  rw [← cyclotomic_expand_eq_cyclotomic (by decide : Nat.Prime 5) hm,
    expand_eval, expand_eval, h.pow_eq_one, one_pow]

theorem primitive_fifth_ledger {z : ℂ} (h : IsPrimitiveRoot z 5) {R m : Nat}
    (hm : m ∣ 4 * 5 ^ R) : OverBudget z m ↔ m = 10 ∨ m = 20 := by
  obtain ⟨a, b, ha, _, he⟩ := window_coordinates (⟨m, hm⟩ : Window R)
  change m = 2 ^ a * 5 ^ b at he
  refine ⟨?_, fun hc => hc.elim
    (fun he => he ▸ prime_five_over_budget h Nat.prime_two (by decide)) (fun he => he ▸ twenty_over_budget h)⟩
  rw [he]
  rcases b with _ | (_ | b)
  · simp only [pow_zero, mul_one]
    rcases a with _ | a
    · simp [OverBudget]
    · exact fun hc => ((not_lt_of_ge (two_pow_eval_lt h a).le) hc.2).elim
  · rcases a with _ | (_ | (_ | a))
    · have hz : (cyclotomic 5 ℂ).eval z = 0 :=
        (isRoot_cyclotomic_iff_charZero (by decide : 0 < 5)).mpr h
      change OverBudget z 5 → 5 = 10 ∨ 5 = 20
      intro hc
      have impossible := hc.2
      rw [hz, norm_zero] at impossible
      exact ((not_lt_of_ge (norm_nonneg _)) impossible).elim
    · exact fun _ => Or.inl rfl
    · exact fun _ => Or.inr rfl
    · omega
  · rw [pow_succ (5 : Nat) (b + 1), ← Nat.mul_assoc]
    have hm5 := Nat.dvd_mul_left_of_dvd (dvd_pow_self 5 (by omega : b + 1 ≠ 0)) (2 ^ a)
    exact fun hc => ((lt_irrefl _) ((eval_of_five_dvd h hm5) ▸ hc.2)).elim

theorem primitive_fifth_global_saturation {z : ℂ} (h : IsPrimitiveRoot z 5) (q n : Positive) :
    Generated (OverBudget z) q n ↔ BudgetArrow (OverBudget z) q n ∨ TowerArrow q n :=
  global_tower_saturation _ (fun _ _ _ hm => primitive_fifth_ledger h hm)
    (forty_over_budget h) (fun _ hp _ hp5 => prime_five_over_budget h hp hp5) q n

theorem marked_two_fifths_global_saturation (q n : Positive) :
    let bad := OverBudget (Complex.exp (2 * Real.pi * Complex.I * (2 / 5)))
    Generated bad q n ↔ BudgetArrow bad q n ∨ TowerArrow q n := by
  exact primitive_fifth_global_saturation
    (Complex.isPrimitiveRoot_exp_of_coprime 2 5 (by decide) (by decide)) q n

theorem TowerArrow.outside_budget {bad : Nat → Prop} {q n : Positive}
    (bad20 : bad 20) (h : TowerArrow q n) : ¬ BudgetArrow bad q n := by
  obtain ⟨i, j, hi, hij, hq, hn⟩ := h
  intro hb
  have target : 20 ∣ n.val := hn ▸ coordinate_dvd.mpr ⟨Nat.le_refl 2, Nat.le_trans hi hij⟩
  have source : 2 ^ 2 * 5 ^ 1 ∣ 2 ^ 1 * 5 ^ i := by
    simpa only [hq, pow_one, show (2 : Nat) ^ 2 = 4 by decide] using hb.2 20 bad20 target
  exact (by decide : ¬ 2 ≤ 1) (coordinate_dvd.mp source).1

theorem primitive_fifth_new_arrows {z : ℂ} (h : IsPrimitiveRoot z 5) (q n : Positive) :
    (Generated (OverBudget z) q n ∧ ¬ BudgetArrow (OverBudget z) q n) ↔ TowerArrow q n := by
  rw [primitive_fifth_global_saturation h]
  exact ⟨fun ⟨hb, hn⟩ => hb.resolve_left hn,
    fun ht => ⟨Or.inr ht, ht.outside_budget (twenty_over_budget h)⟩⟩

def Window.toPositive {R : Nat} (q : Window R) : Positive :=
  ⟨q.val, Nat.pos_of_dvd_of_pos q.property (by positivity)⟩

theorem primitive_fifth_restrict_window {z : ℂ} (h : IsPrimitiveRoot z 5) {R : Nat}
    (q n : Window R) :
    Generated (OverBudget z) q.toPositive n.toPositive ↔
      BudgetArrow (OverBudget z) q n ∨ Horizontal q n := by
  rw [primitive_fifth_global_saturation h]
  refine or_congr Iff.rfl ⟨?_, ?_⟩
  · rintro ⟨i, j, hi, hij, hq, hn⟩
    change n.val = 4 * 5 ^ j at hn
    have hd : 2 ^ 2 * 5 ^ j ∣ 2 ^ 2 * 5 ^ R := hn ▸ n.property
    exact ⟨i, j, hi, hij, (coordinate_dvd.mp hd).2, hq, hn⟩
  · rintro ⟨i, j, hi, hij, _, hq, hn⟩
    exact ⟨i, j, hi, hij, hq, hn⟩

theorem dropping_prime_guards_adds_10_60 :
    let bad (m : Nat) := m = 10 ∨ m = 20 ∨ m = 40
    let q : Positive := ⟨10, by decide⟩
    let n : Positive := ⟨60, by decide⟩
    (∀ R m, 1 ≤ R → m ∣ 4 * 5 ^ R → (bad m ↔ m = 10 ∨ m = 20)) ∧
      bad 40 ∧ Generated bad q n ∧ ¬ BudgetArrow bad q n ∧ ¬ TowerArrow q n := by
  dsimp only
  refine ⟨?_, Or.inr (Or.inr rfl), ?_, ?_, ?_⟩
  · intro R m _ hm
    refine ⟨fun hb => ?_, fun hb => hb.imp_right Or.inl⟩
    rcases hb with rfl | rfl | rfl
    · exact Or.inl rfl
    · exact Or.inr rfl
    · have hh : 2 ^ 3 * 5 ^ 1 ∣ 2 ^ 2 * 5 ^ R := hm
      have := (coordinate_dvd.mp hh).1
      omega
  · intro D sat base seed
    apply sat.compose seed (base ⟨(by decide : 20 ∣ 60), ?_⟩)
    rintro m (rfl | rfl | rfl) hm
    · exact (by decide : 10 ∣ 20)
    · exact (by decide : 20 ∣ 20)
    · exact ((by decide : ¬ 40 ∣ 60) hm).elim
  · intro h
    exact (by decide : ¬ 20 ∣ 10) (h.2 20 (Or.inr (Or.inl rfl)) (by decide : 20 ∣ 60))
  · rintro ⟨i, j, _, _, _, hn⟩
    change 60 = 4 * 5 ^ j at hn
    have hd : 3 ∣ 4 * 5 ^ j := hn ▸ (by decide : 3 ∣ 60)
    have hh := (Nat.prime_three.dvd_mul.mp hd).resolve_left (by decide)
    exact (by decide : ¬ 3 ∣ 5) (Nat.prime_three.dvd_of_dvd_pow hh)

end Cyclotomic
