import Std

/-!
Exact rational coefficients from foundations/ramanujan-periods in Math_Research_Archive_Local.
Source: verify_ramanujan_period_bridge_v0_01.py
(SHA-256 652deb53bdee8f2cfa54e46cc2a457a68fe85f3da34fff06125ad507e6336eff).
The definitions use finite products and factorials. The conclusions concern coefficients.
-/

namespace ArithmeticNotes.Periods

def factorial : Nat → Rat
  | 0 => 1
  | n+1 => ((n : Rat)+1)*factorial n

def pochhammer (a : Rat) : Nat → Rat
  | 0 => 1
  | n+1 => (a+(n : Rat))*pochhammer a n

theorem factorial_ne_zero (n : Nat) : factorial n ≠ 0 := by
  induction n with
  | zero => simp [factorial]
  | succ n ih =>
    rw [factorial]
    have hn : (n : Rat)+1 ≠ 0 := by
      have h : ((n+1 : Nat) : Rat) ≠ 0 := by
        intro hz
        have := Rat.natCast_eq_zero_iff.mp hz
        omega
      simpa using h
    exact fun h => (Rat.mul_eq_zero.mp h).elim hn ih

theorem factorial_four_step (n : Nat) :
    factorial (4*(n+1)) =
      (4*(n : Rat)+4)*(4*(n : Rat)+3)*(4*(n : Rat)+2)*(4*(n : Rat)+1)*factorial (4*n) := by
  rw [show 4*(n+1) = 4*n+4 from by omega]
  simp only [factorial]
  grind

theorem factorial_five_step (n : Nat) :
    factorial (5*(n+1)) =
      (5*(n : Rat)+5)*(5*(n : Rat)+4)*(5*(n : Rat)+3)*(5*(n : Rat)+2)*
        (5*(n : Rat)+1)*factorial (5*n) := by
  rw [show 5*(n+1) = 5*n+5 from by omega]
  simp only [factorial]
  grind

theorem factorial_four_pochhammer (n : Nat) :
    factorial (4*n) = (256 : Rat)^n * factorial n *
      pochhammer (1/4) n * pochhammer (1/2) n * pochhammer (3/4) n := by
  induction n with
  | zero => simp [factorial, pochhammer]
  | succ n ih =>
    rw [factorial_four_step, ih, factorial]
    simp only [pochhammer, Rat.pow_succ]
    grind

theorem factorial_five_pochhammer (n : Nat) :
    factorial (5*n) = (3125 : Rat)^n * factorial n *
      pochhammer (1/5) n * pochhammer (2/5) n *
      pochhammer (3/5) n * pochhammer (4/5) n := by
  induction n with
  | zero => simp [factorial, pochhammer]
  | succ n ih =>
    rw [factorial_five_step, ih, factorial]
    simp only [pochhammer, Rat.pow_succ]
    grind

def ramanujanCoeff (n : Nat) : Rat :=
  pochhammer (1/4) n * pochhammer (1/2) n * pochhammer (3/4) n / factorial n ^ 3

def mirrorCoeff (n : Nat) : Rat := factorial (5*n) / factorial n ^ 5

def hadamardCoeff (n : Nat) : Rat :=
  (3125 : Rat)^n * pochhammer (1/5) n * pochhammer (2/5) n *
    pochhammer (3/5) n * pochhammer (4/5) n /
    (pochhammer (1/4) n * pochhammer (1/2) n * pochhammer (3/4) n * factorial n)

theorem ramanujan_factorial_normalization (n : Nat) :
    factorial (4*n) / factorial n ^ 4 = (256 : Rat)^n * ramanujanCoeff n := by
  rw [factorial_four_pochhammer]
  have hf := factorial_ne_zero n
  unfold ramanujanCoeff
  grind

theorem ramanujan_recurrence (n : Nat) :
    ((n : Rat)+1)^3 * ramanujanCoeff (n+1) =
      ((n : Rat)+1/4)*((n : Rat)+1/2)*((n : Rat)+3/4)*ramanujanCoeff n := by
  have hf := factorial_ne_zero n
  have hn : (n : Rat)+1 ≠ 0 := by
    have h : ((n+1 : Nat) : Rat) ≠ 0 := by
      intro hz
      have := Rat.natCast_eq_zero_iff.mp hz
      omega
    simpa using h
  unfold ramanujanCoeff
  simp only [pochhammer, factorial]
  grind

theorem pochhammer_ne_zero (a : Rat) (ha : 0 < a) (n : Nat) : pochhammer a n ≠ 0 := by
  induction n with
  | zero => simp [pochhammer]
  | succ n ih =>
    rw [pochhammer]
    have h : a ≤ a+(n : Rat) := by
      simpa only [Rat.add_zero] using
        (Rat.add_le_add_left (c := a)).mpr (Rat.natCast_nonneg (a := n))
    have hz : a+(n : Rat) ≠ 0 := by
      intro he
      rw [he] at h
      exact (Rat.not_le.mpr ha) h
    exact fun he => (Rat.mul_eq_zero.mp he).elim hz ih

theorem hadamard_coefficient_identity (n : Nat) :
    ramanujanCoeff n * hadamardCoeff n = mirrorCoeff n := by
  have hf := factorial_ne_zero n
  have hq := pochhammer_ne_zero (1/4) (by decide +kernel) n
  have hh := pochhammer_ne_zero (1/2) (by decide +kernel) n
  have ht := pochhammer_ne_zero (3/4) (by decide +kernel) n
  unfold ramanujanCoeff hadamardCoeff mirrorCoeff
  rw [factorial_five_pochhammer]
  grind

theorem mirror_recurrence (n : Nat) :
    ((n : Rat)+1)^4 * mirrorCoeff (n+1) =
      5*(5*(n : Rat)+1)*(5*(n : Rat)+2)*(5*(n : Rat)+3)*(5*(n : Rat)+4)*mirrorCoeff n := by
  have hf := factorial_ne_zero n
  have hsucc := factorial_ne_zero (n+1)
  have hn : (n : Rat)+1 ≠ 0 := by
    have h : ((n+1 : Nat) : Rat) ≠ 0 := by
      intro hz
      have := Rat.natCast_eq_zero_iff.mp hz
      omega
    simpa using h
  have hf5 : factorial n ^ 5 ≠ 0 := by
    intro h
    exact hf (Lean.Grind.Field.of_pow_eq_zero _ _ h)
  have hs5 : factorial (n+1) ^ 5 ≠ 0 := by
    intro h
    exact hsucc (Lean.Grind.Field.of_pow_eq_zero _ _ h)
  unfold mirrorCoeff
  rw [factorial_five_step]
  simp only [factorial] at hsucc hs5 ⊢
  grind

theorem ramanujan_special_point : (256 : Rat)/396^4 = 1/99^4 := by grind

theorem first_coefficients :
    ramanujanCoeff 0 = 1 ∧ ramanujanCoeff 1 = 3/32 ∧
      mirrorCoeff 0 = 1 ∧ mirrorCoeff 1 = 120 ∧ hadamardCoeff 1 = 1280 := by
  simp [ramanujanCoeff, mirrorCoeff, hadamardCoeff, factorial, pochhammer, Rat.pow_succ]
  grind

-- Equal middle entries force step zero in an arithmetic progression.
theorem conifold_tuple_not_arithmetic_progression :
    ¬ ∃ c d : Rat, c = 0 ∧ c+d = 1 ∧ c+2*d = 1 ∧ c+3*d = 2 := by
  grind

end ArithmeticNotes.Periods
