import Mathlib.RingTheory.Polynomial.Cyclotomic.Eval
import Mathlib.RingTheory.Polynomial.Cyclotomic.Expand
import Mathlib.RingTheory.RootsOfUnity.Complex
import Mathlib.Analysis.Convex.StrictConvexSpace
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
Channel inequalities for Coherent Enlargements of Cyclotomic-Budget Categories, v0.03.
Source manuscript SHA-256: 3d6e5a5a1053a2e957006b5c6003081b0835d789e68591ec1a7dcbc16df9cb1a.
The prime-product and index-40 exit inequalities extend its finite channel ledger.
-/

namespace ChannelValues

open Finset Polynomial

lemma norm_one_add_lt_two {z : ℂ} (hz : ‖z‖ = 1) (hne : z ≠ 1) : ‖1+z‖ < 2 := by
  have hle : ‖1+z‖ ≤ 2 := by simpa only [norm_one, hz, one_add_one_eq_two] using norm_add_le (1 : ℂ) z
  apply lt_of_le_of_ne hle
  intro heq
  have hh : ‖(1 : ℂ)+z‖ = ‖(1 : ℂ)‖+‖z‖ := by simpa only [norm_one, hz, one_add_one_eq_two] using heq
  have he : (1 : ℂ) = z := eq_of_norm_eq_of_norm_add_eq (by simp [hz]) hh
  exact hne he.symm

lemma norm_geom_sum_lt {z : ℂ} (hz : ‖z‖ = 1) (hne : z ≠ 1)
    {n : ℕ} (hn : 2 ≤ n) : ‖∑ i ∈ range n, z^i‖ < n := by
  obtain ⟨k, rfl⟩ := Nat.exists_eq_add_of_le hn
  induction k with
  | zero => simpa [sum_range_succ] using norm_one_add_lt_two hz hne
  | succ k ih =>
    rw [show 2+(k+1) = (2+k)+1 by omega, sum_range_succ]
    have hpow : ‖z^(2+k)‖ = 1 := by simp [norm_pow, hz]
    calc
      ‖(∑ i ∈ range (2+k), z^i)+z^(2+k)‖ ≤
          ‖∑ i ∈ range (2+k), z^i‖+‖z^(2+k)‖ := norm_add_le _ _
      _ < (2+k : ℕ)+1 := by rw [hpow]; linarith [ih (by omega)]
      _ = ((2+k)+1 : ℕ) := by norm_cast

lemma eval_prime_mul_identity {p q : ℕ} (hp : p.Prime) (hq : q.Prime)
    (hpq : p ≠ q) (z : ℂ) (hz : z^q = 1) :
    (cyclotomic (q*p) ℂ).eval z * (∑ i ∈ range p, z^i) = p := by
  have : Fact p.Prime := ⟨hp⟩
  have hdiv : ¬ q ∣ p := by
    intro h
    exact hpq ((Nat.prime_dvd_prime_iff_eq hq hp).mp h).symm
  have h := congrArg (Polynomial.eval z)
    (cyclotomic_expand_eq_cyclotomic_mul hq hdiv ℂ)
  simp only [expand_eval, hz, eval_mul, eval_one_cyclotomic_prime] at h
  simpa [cyclotomic_prime, eval_finsetSum, Nat.mul_comm] using h.symm

lemma eval_one_prime_mul {p q : ℕ} (hp : p.Prime) (hq : q.Prime)
    (hpq : p ≠ q) : (cyclotomic (q*p) ℂ).eval 1 = 1 := by
  have h := eval_prime_mul_identity hp hq hpq 1 (by simp)
  simp only [one_pow, sum_const, card_range, nsmul_eq_mul, mul_one] at h
  have hp0 : (p : ℂ) ≠ 0 := by exact_mod_cast hp.ne_zero
  exact (mul_right_cancel₀ hp0) (h.trans (one_mul (p : ℂ)).symm)

theorem prime_mul_exit {p q : ℕ} (hp : p.Prime) (hq : q.Prime)
    (hpq : p ≠ q) {z : ℂ} (hz : IsPrimitiveRoot z q) :
    1 < ‖(cyclotomic (q*p) ℂ).eval z‖ := by
  have hn := hz.norm'_eq_one hq.ne_zero
  have hs := norm_geom_sum_lt hn (hz.ne_one hq.one_lt) hp.two_le
  have he := congrArg norm (eval_prime_mul_identity hp hq hpq z hz.pow_eq_one)
  rw [norm_mul, Complex.norm_natCast] at he
  have hnon := norm_nonneg (∑ i ∈ range p, z^i)
  by_contra h
  have hle : ‖(cyclotomic (q*p) ℂ).eval z‖ ≤ 1 := le_of_not_gt h
  nlinarith

theorem fifth_prime_exit {p : ℕ} (hp : p.Prime) (hp5 : p ≠ 5)
    {z : ℂ} (hz : IsPrimitiveRoot z 5) :
    1 < ‖(cyclotomic (5*p) ℂ).eval z‖ ∧ (cyclotomic (5*p) ℂ).eval 1 = 1 :=
  ⟨prime_mul_exit hp (by decide : Nat.Prime 5) hp5 hz, eval_one_prime_mul hp (by decide : Nat.Prime 5) hp5⟩

lemma eval_twice {n : ℕ} (hn : 2 ∣ n) (z : ℂ) :
    (cyclotomic (n*2) ℂ).eval z = (cyclotomic n ℂ).eval (z^2) := by
  rw [← cyclotomic_expand_eq_cyclotomic Nat.prime_two hn, expand_eval]

lemma eval_forty (z : ℂ) :
    (cyclotomic 40 ℂ).eval z = (cyclotomic 10 ℂ).eval (z^4) := by
  calc
    _ = (cyclotomic 20 ℂ).eval (z^2) := eval_twice (n := 20) (by decide) z
    _ = (cyclotomic 10 ℂ).eval ((z^2)^2) := eval_twice (n := 10) (by decide) (z^2)
    _ = _ := by rw [← pow_mul]

theorem forty_exit {z : ℂ} (hz : IsPrimitiveRoot z 5) :
    1 < ‖(cyclotomic 40 ℂ).eval z‖ ∧ (cyclotomic 40 ℂ).eval 1 = 1 := by
  constructor
  · rw [eval_forty]
    exact prime_mul_exit (q := 5) Nat.prime_two (by decide) (by decide)
      (hz.pow_of_coprime 4 (by norm_num))
  · rw [eval_forty, one_pow]
    exact eval_one_prime_mul (q := 5) Nat.prime_two (by decide) (by decide)

theorem twenty_exit {z : ℂ} (hz : IsPrimitiveRoot z 5) :
    1 < ‖(cyclotomic 20 ℂ).eval z‖ ∧ (cyclotomic 20 ℂ).eval 1 = 1 := by
  constructor
  · rw [show 20 = 10*2 by rfl, eval_twice (n := 10) (by decide)]
    exact prime_mul_exit (q := 5) Nat.prime_two (by decide) (by decide)
      (hz.pow_of_coprime 2 (by norm_num))
  · rw [show 20 = 10*2 by rfl, eval_twice (n := 10) (by decide), one_pow]
    exact eval_one_prime_mul (q := 5) Nat.prime_two (by decide) (by decide)

lemma fifth_expansion (m b : ℕ) (z : ℂ) :
    (cyclotomic (m*5^(b+2)) ℂ).eval z =
      (cyclotomic (m*5^(b+1)) ℂ).eval (z^5) := by
  have hd : 5 ∣ m*5^(b+1) := by
    refine ⟨m*5^b, ?_⟩
    rw [pow_succ]
    ring
  rw [show m*5^(b+2) = (m*5^(b+1))*5 by rw [show b+2 = (b+1)+1 by omega, pow_succ]; ring]
  rw [← cyclotomic_expand_eq_cyclotomic (by decide : Nat.Prime 5) hd, expand_eval]

lemma fifth_tower_budget (m b : ℕ) :
    (cyclotomic (m*5^(b+1)) ℂ).eval 1 = (cyclotomic (m*5) ℂ).eval 1 := by
  induction b with
  | zero => simp
  | succ b ih => simpa only [fifth_expansion, one_pow] using ih

theorem five_power_channel_values {z : ℂ} (hz : z^5 = 1) (b : ℕ) :
    (cyclotomic (5^(b+2)) ℂ).eval z = 5 ∧
      (cyclotomic (2*5^(b+2)) ℂ).eval z = 1 ∧
      (cyclotomic (4*5^(b+2)) ℂ).eval z = 1 := by
  have h (m : ℕ) : (cyclotomic (m*5^(b+2)) ℂ).eval z =
      (cyclotomic (m*5) ℂ).eval 1 := by
    rw [fifth_expansion, hz, fifth_tower_budget]
  constructor
  · simpa only [one_mul] using (h 1).trans (by
      have : Fact (Nat.Prime 5) := ⟨by decide⟩
      simp only [one_mul, eval_one_cyclotomic_prime, Nat.cast_ofNat])
  constructor
  · exact (h 2).trans (by simpa using eval_one_prime_mul (q := 5) Nat.prime_two (by decide) (by decide))
  · apply (h 4).trans
    change (cyclotomic (10*2) ℂ).eval 1 = 1
    rw [eval_twice (by decide), one_pow]
    exact eval_one_prime_mul (q := 5) Nat.prime_two (by decide) (by decide)

lemma ten_identity {z : ℂ} (hz : z^5 = 1) :
    (cyclotomic 10 ℂ).eval z * (1+z) = 2 := by
  simpa [sum_range_succ] using
    eval_prime_mul_identity (q := 5) Nat.prime_two (by decide) (by decide) z hz

lemma four_eval (z : ℂ) : (cyclotomic 4 ℂ).eval z = 1+z^2 := by
  have h := cyclotomic_prime_pow_eq_geom_sum (R := ℂ) (n := 1) Nat.prime_two
  norm_num [sum_range_succ] at h
  rw [h]
  simp

theorem four_twenty_norm_product {z : ℂ} (hz : z^5 = 1) :
    ‖(cyclotomic 4 ℂ).eval z‖ * ‖(cyclotomic 20 ℂ).eval z‖ = 2 := by
  rw [show 20 = 10*2 by rfl, eval_twice (by decide), four_eval]
  have hz2 : (z^2)^5 = 1 := by rw [← pow_mul, mul_comm 2 5, pow_mul, hz, one_pow]
  have he := congrArg norm (ten_identity hz2)
  norm_num only [norm_mul, Complex.norm_ofNat] at he
  linarith

noncomputable def mark : ℂ := Complex.exp (((4*Real.pi/5 : ℝ) : ℂ)*Complex.I)

theorem mark_primitive : IsPrimitiveRoot mark 5 := by
  unfold mark
  have he : (((4*Real.pi/5 : ℝ) : ℂ)*Complex.I) =
      2*(Real.pi : ℂ)*Complex.I*((2 : ℂ)/5) := by push_cast; ring
  rw [he]
  exact Complex.isPrimitiveRoot_exp_of_coprime 2 5 (by decide) (by decide)

lemma mark_re : mark.re = -(1+Real.sqrt 5)/4 := by
  unfold mark
  rw [Complex.exp_ofReal_mul_I_re, show 4*Real.pi/5 = Real.pi-Real.pi/5 by ring,
    Real.cos_pi_sub, Real.cos_pi_div_five]
  ring

noncomputable def phi : ℝ := (1+Real.sqrt 5)/2

lemma phi_bounds : 1 < phi ∧ phi < 2 := by
  have hs := Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 5)
  have hn := Real.sqrt_nonneg (5 : ℝ)
  unfold phi
  constructor <;> nlinarith

lemma phi_square : phi^2 = phi+1 := by
  have hs := Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 5)
  unfold phi
  nlinarith

lemma norm_one_add_sq {z : ℂ} (hz : ‖z‖ = 1) :
    ‖1+z‖^2 = 2+2*z.re := by
  rw [Complex.sq_norm, Complex.normSq_add]
  simp [Complex.normSq_eq_norm_sq, hz, one_add_one_eq_two]

theorem norm_two_at_mark : ‖(cyclotomic 2 ℂ).eval mark‖ = phi-1 := by
  rw [cyclotomic_two]
  simp only [eval_add, eval_X, eval_one]
  rw [add_comm]
  have hn := mark_primitive.norm'_eq_one (by decide)
  have hs := norm_one_add_sq hn
  rw [mark_re] at hs
  have hphi := phi_square
  have hbound := phi_bounds.1
  have hp : Real.sqrt 5 = 2*phi-1 := by unfold phi; ring
  rw [hp] at hs
  nlinarith [norm_nonneg (1+mark)]

theorem norm_four_at_mark : ‖(cyclotomic 4 ℂ).eval mark‖ = phi := by
  rw [four_eval]
  have hn := mark_primitive.norm'_eq_one (by decide)
  have he : 1+mark^2 = mark*((2*mark.re : ℝ) : ℂ) := by
    have hc : mark * starRingEnd ℂ mark = 1 := by
      simpa only [hn, one_pow, Complex.ofReal_one] using Complex.mul_conj' mark
    have ha := Complex.add_conj mark
    calc
      1+mark^2 = mark*(mark+starRingEnd ℂ mark) := by rw [mul_add, hc]; ring
      _ = _ := by rw [ha]
  rw [he, norm_mul, hn, one_mul, Complex.norm_real, Real.norm_eq_abs, mark_re]
  have hp := phi_bounds.1
  have hr : 2*(-(1+Real.sqrt 5)/4) = -phi := by unfold phi; ring
  rw [hr, abs_neg, abs_of_pos (by linarith : 0 < phi)]

theorem norm_ten_at_mark : ‖(cyclotomic 10 ℂ).eval mark‖ = 2*phi := by
  have h := congrArg norm (ten_identity mark_primitive.pow_eq_one)
  norm_num only [norm_mul, Complex.norm_ofNat] at h
  have hs : ‖1+mark‖ = phi-1 := by
    simpa [cyclotomic_two, add_comm] using norm_two_at_mark
  rw [hs] at h
  have hp := phi_square
  have hb := phi_bounds.1
  nlinarith

theorem norm_twenty_at_mark : ‖(cyclotomic 20 ℂ).eval mark‖ = 2/phi := by
  have h := four_twenty_norm_product mark_primitive.pow_eq_one
  rw [norm_four_at_mark] at h
  have hp : phi ≠ 0 := ne_of_gt (lt_trans (by norm_num) phi_bounds.1)
  apply (eq_div_iff hp).mpr
  nlinarith

theorem eval_five_at_mark : (cyclotomic 5 ℂ).eval mark = 0 :=
  (mark_primitive.isRoot_cyclotomic (by decide)).eq_zero

theorem norm_forty_at_mark : ‖(cyclotomic 40 ℂ).eval mark‖ = 2*phi := by
  have hn := mark_primitive.norm'_eq_one (by decide)
  have hc : mark * starRingEnd ℂ mark = 1 := by
    simpa only [hn, one_pow, Complex.ofReal_one] using Complex.mul_conj' mark
  have he : mark^4 = starRingEnd ℂ mark := by
    apply mul_left_cancel₀ (mark_primitive.ne_zero (by decide))
    calc
      mark*mark^4 = mark^5 := by ring
      _ = 1 := mark_primitive.pow_eq_one
      _ = mark*starRingEnd ℂ mark := hc.symm
  have hs : ‖1+mark^4‖ = phi-1 := by
    rw [he]
    have hconj := Complex.norm_conj (1+mark)
    simp only [map_add, map_one] at hconj
    rw [hconj]
    simpa [cyclotomic_two, add_comm] using norm_two_at_mark
  have hpow : (mark^4)^5 = 1 := by
    rw [← pow_mul, mul_comm 4 5, pow_mul, mark_primitive.pow_eq_one, one_pow]
  have h := congrArg norm (ten_identity hpow)
  norm_num only [norm_mul, Complex.norm_ofNat] at h
  rw [hs] at h
  rw [eval_forty]
  have hp := phi_square
  have hb := phi_bounds.1
  nlinarith

theorem five_power_channel_budgets (b : ℕ) :
    (cyclotomic (5^(b+2)) ℂ).eval 1 = 5 ∧
      (cyclotomic (2*5^(b+2)) ℂ).eval 1 = 1 ∧
      (cyclotomic (4*5^(b+2)) ℂ).eval 1 = 1 :=
  five_power_channel_values (by simp) b

lemma eval_one_prime_mul_real {p q : ℕ} (hp : p.Prime) (hq : q.Prime)
    (hpq : p ≠ q) : (cyclotomic (q*p) ℝ).eval 1 = 1 := by
  have : Fact p.Prime := ⟨hp⟩
  have hdiv : ¬ q ∣ p := by
    intro h
    exact hpq ((Nat.prime_dvd_prime_iff_eq hq hp).mp h).symm
  have h := congrArg (Polynomial.eval (1 : ℝ))
    (cyclotomic_expand_eq_cyclotomic_mul hq hdiv ℝ)
  simp only [expand_eval, one_pow, eval_mul, eval_one_cyclotomic_prime] at h
  have hp0 : (p : ℝ) ≠ 0 := by exact_mod_cast hp.ne_zero
  apply mul_right_cancel₀ hp0
  simpa only [Nat.mul_comm] using h.symm.trans (one_mul (p : ℝ)).symm

theorem prime_mul_exceeds_real_budget {p q : ℕ} (hp : p.Prime) (hq : q.Prime)
    (hpq : p ≠ q) {z : ℂ} (hz : IsPrimitiveRoot z q) :
    (cyclotomic (q*p) ℝ).eval 1 < ‖(cyclotomic (q*p) ℂ).eval z‖ := by
  rw [eval_one_prime_mul_real hp hq hpq]
  exact prime_mul_exit hp hq hpq hz

lemma eval_one_forty_real : (cyclotomic 40 ℝ).eval 1 = 1 := by
  rw [show 40 = 20*2 by rfl,
    ← cyclotomic_expand_eq_cyclotomic Nat.prime_two (by decide : 2 ∣ 20),
    expand_eval, one_pow, show 20 = 10*2 by rfl,
    ← cyclotomic_expand_eq_cyclotomic Nat.prime_two (by decide : 2 ∣ 10),
    expand_eval, one_pow]
  exact eval_one_prime_mul_real (q := 5) Nat.prime_two (by decide) (by decide)

theorem forty_exceeds_real_budget {z : ℂ} (hz : IsPrimitiveRoot z 5) :
    (cyclotomic 40 ℝ).eval 1 < ‖(cyclotomic 40 ℂ).eval z‖ := by
  rw [eval_one_forty_real]
  exact (forty_exit hz).1

end ChannelValues
