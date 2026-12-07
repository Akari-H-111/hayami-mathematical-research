import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Tactic

namespace TowerRecovery

theorem order_classification {r m N : ℕ} (hr : 0 < r) :
    r / Nat.gcd r N = m ↔
      ∃ d : ℕ, 0 < d ∧ d ∣ N ∧ r = m * d ∧ Nat.Coprime m (N / d) := by
  constructor
  · intro h
    refine ⟨Nat.gcd r N, Nat.gcd_pos_of_pos_left N hr, Nat.gcd_dvd_right r N, ?_, ?_⟩
    · rw [← h]
      exact (Nat.div_mul_cancel (Nat.gcd_dvd_left r N)).symm
    · rw [← h]
      exact Nat.coprime_div_gcd_div_gcd (Nat.gcd_pos_of_pos_left N hr)
  · rintro ⟨d, hd, hdN, rfl, hc⟩
    have hN : N = (N / d) * d := (Nat.div_mul_cancel hdN).symm
    have hg : Nat.gcd (m * d) N = d := by
      rw [hN, Nat.gcd_mul_right, hc.gcd_eq_one, one_mul]
    rw [hg, Nat.mul_div_cancel m hd]

theorem witness_unique {r m N d : ℕ} (hdN : d ∣ N) (h : r = m * d) (hc : Nat.Coprime m (N / d)) :
    d = Nat.gcd r N := by
  rw [h, ← Nat.div_mul_cancel hdN, Nat.gcd_mul_right, hc.gcd_eq_one, one_mul]

theorem prime_power_classification {r m p a : ℕ} (hr : 0 < r) (hp : Nat.Prime p) :
    r / Nat.gcd r (p ^ a) = m ↔
      ∃ k ≤ a, r = m * p ^ k ∧ (k = a ∨ ¬ p ∣ m) := by
  rw [order_classification hr]
  constructor
  · rintro ⟨d, hd, hdN, hrm, hc⟩
    obtain ⟨k, hka, rfl⟩ := (Nat.dvd_prime_pow hp).mp hdN
    refine ⟨k, hka, hrm, ?_⟩
    by_cases h : k = a
    · exact Or.inl h
    · right
      rw [Nat.pow_div hka hp.pos] at hc
      have hne : a - k ≠ 0 := by omega
      have hcp : Nat.Coprime m p := Nat.Coprime.coprime_dvd_right (dvd_pow_self p hne) hc
      exact (hp.coprime_iff_not_dvd.mp hcp.symm)
  · rintro ⟨k, hka, hrm, hcase⟩
    refine ⟨p ^ k, pow_pos hp.pos _, Nat.pow_dvd_pow p hka, hrm, ?_⟩
    rw [Nat.pow_div hka hp.pos]
    rcases hcase with h | h
    · subst k
      simp
    · exact hp.coprime_pow_of_not_dvd h

theorem prime_power_dividing {r m p a : ℕ} (hr : 0 < r) (hp : Nat.Prime p)
    (hpm : p ∣ m) :
    r / Nat.gcd r (p ^ a) = m ↔ r = m * p ^ a := by
  rw [prime_power_classification hr hp]
  constructor
  · rintro ⟨k, hk, heq, h | h⟩
    · simpa [h] using heq
    · exact False.elim (h hpm)
  · intro h
    exact ⟨a, le_refl a, h, Or.inl rfl⟩

theorem prime_power_coprime {r m p a : ℕ} (hr : 0 < r) (hp : Nat.Prime p)
    (hpm : ¬ p ∣ m) :
    r / Nat.gcd r (p ^ a) = m ↔ ∃ k ≤ a, r = m * p ^ k := by
  rw [prime_power_classification hr hp]
  constructor
  · rintro ⟨k, hk, heq, _⟩
    exact ⟨k, hk, heq⟩
  · rintro ⟨k, hk, heq⟩
    exact ⟨k, hk, heq, Or.inr hpm⟩

example : 12 / Nat.gcd 12 (2 ^ 2) = 3 := by decide

end TowerRecovery
