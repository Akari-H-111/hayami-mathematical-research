import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Inverse
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Positivity

/-!
# A strict two-step grid witness

Approximate a height by the value of an increasing function immediately below
its inverse, then repeat for the positive residual. For the squared chord
`q t = 4 sin²(πt)`, the second error gains a factor of the square root of
the first. All grid indices are natural numbers, including at exact grid hits.
-/

noncomputable section

open Real Set

namespace Cyclotomic.GridWitness

variable {N : ℕ} {t : ℝ}

/-- Index immediately below `t` on the level-`N` grid when `N, t > 0`. -/
def index (N : ℕ) (t : ℝ) : ℕ := ⌈(N : ℝ) * t⌉₊ - 1

def pred (N : ℕ) (t : ℝ) : ℝ := (index N t : ℝ) / N

theorem pred_nonneg (N : ℕ) (t : ℝ) : 0 ≤ pred N t := by
  unfold pred
  positivity

/-- The error is in `(0, 1/N]`, including the right endpoint at grid hits. -/
theorem pred_spec (hN : 0 < N) (ht : 0 < t) :
    pred N t < t ∧ t - pred N t ≤ 1 / (N : ℝ) := by
  have hn : (0 : ℝ) < N := by exact_mod_cast hN
  have hp : 1 ≤ ⌈(N : ℝ) * t⌉₊ := Nat.ceil_pos.mpr (mul_pos hn ht)
  unfold pred index
  rw [Nat.cast_sub hp, Nat.cast_one, div_lt_iff₀ hn, sub_le_iff_le_add, ← add_div,
    le_div_iff₀ hn]
  constructor
  · linarith only [Nat.ceil_lt_add_one (mul_pos hn ht).le]
  · linarith only [Nat.le_ceil ((N : ℝ) * t)]

theorem index_lt (hN : 0 < N) (ht : t ∈ Ioc (0 : ℝ) 1) : index N t < N := by
  have hn : (0 : ℝ) < N := by exact_mod_cast hN
  have h := (div_lt_iff₀ hn).mp ((pred_spec hN ht.1).1.trans_le ht.2)
  rw [one_mul] at h
  exact_mod_cast h

/-- Any strictly increasing profile gives a strictly positive remainder. -/
theorem residual_pos {f : ℝ → ℝ} {b : ℝ} (hf : StrictMonoOn f (Icc 0 b))
    (hN : 0 < N) (ht : t ∈ Ioc 0 b) : 0 < f t - f (pred N t) := by
  have h := (pred_spec hN ht.1).1
  exact sub_pos.mpr (hf ⟨pred_nonneg N t, h.le.trans ht.2⟩ ⟨ht.1.le, ht.2⟩ h)

def q (t : ℝ) : ℝ := 4 * sin (π * t) ^ 2

def F (c x y : ℝ) : ℝ := 4 - c - q x - q y

theorem q_eq_cos (t : ℝ) : q t = 2 - 2 * cos (2 * π * t) := by
  rw [mul_assoc, cos_two_mul_eq_one_sub, q]
  ring

theorem F_eq_cos (c x y : ℝ) :
    F c x y = 2 * cos (2 * π * x) + 2 * cos (2 * π * y) - c := by
  rw [F, q_eq_cos, q_eq_cos]
  ring

theorem q_strictMonoOn : StrictMonoOn q (Icc 0 (1 / 2)) := by
  have hmem : ∀ u ∈ Icc (0 : ℝ) (1 / 2), 2 * π * u ∈ Icc 0 π := by
    intro u hu
    constructor
    · exact mul_nonneg (by positivity) hu.1
    · linarith only [mul_le_mul_of_nonneg_left hu.2 pi_pos.le]
  intro x hx y hy hxy
  rw [q_eq_cos, q_eq_cos]
  have h := strictAntiOn_cos (hmem x hx) (hmem y hy)
    (mul_lt_mul_of_pos_left hxy (by positivity))
  linarith only [h]

/-- Inverse of `q` on its increasing half-period. -/
def angle (H : ℝ) : ℝ := arcsin (√H / 2) / π

theorem angle_spec {H : ℝ} (hH : H ∈ Ioc (0 : ℝ) 4) :
    angle H ∈ Ioc (0 : ℝ) (1 / 2) ∧ q (angle H) = H := by
  have hs : 0 < √H / 2 := half_pos (sqrt_pos.mpr hH.1)
  have hu : √H ≤ 2 := (sqrt_le_left (by norm_num)).mpr (by linarith only [hH.2])
  unfold angle
  refine ⟨⟨div_pos (arcsin_pos.mpr hs) pi_pos, (div_le_iff₀ pi_pos).mpr ?_⟩, ?_⟩
  · linarith only [arcsin_le_pi_div_two (√H / 2)]
  · rw [q, mul_div_cancel₀ _ pi_pos.ne', sin_arcsin (by linarith only [hs])
      (by linarith only [hu])]
    linarith only [sq_sqrt hH.1.le]

/-- The first step uses the uniform Lipschitz constant of the cosine. -/
theorem first_error (hN : 0 < N) (ht : 0 < t) :
    q t - q (pred N t) ≤ 4 * π / N := by
  obtain ⟨hlt, hgap⟩ := pred_spec hN ht
  have h := (le_abs_self _).trans (abs_cos_sub_cos_le (2 * π * pred N t) (2 * π * t))
  rw [abs_of_nonpos (sub_nonpos.mpr (mul_le_mul_of_nonneg_left hlt.le (by positivity)))] at h
  rw [q_eq_cos, q_eq_cos]
  rw [div_eq_mul_inv] at hgap ⊢
  linarith only [h, mul_le_mul_of_nonneg_left hgap pi_pos.le]

/-- Factoring the difference of squares saves a factor `√(q t)`
when the height in the second step is small. -/
theorem second_error (hN : 0 < N) (ht : t ∈ Ioc (0 : ℝ) (1 / 2)) :
    q t - q (pred N t) ≤ 4 * π / N * √(q t) := by
  obtain ⟨hlt, hgap⟩ := pred_spec hN ht.1
  have hle := mul_le_mul_of_nonneg_left hlt.le pi_pos.le
  have h0 := mul_nonneg pi_pos.le (pred_nonneg N t)
  have htop : π * t ≤ π / 2 := by
    linarith only [mul_le_mul_of_nonneg_left ht.2 pi_pos.le]
  have hsin := sin_le_sin_of_le_of_le_pi_div_two
    (show -(π / 2) ≤ π * pred N t by linarith only [h0, pi_pos]) htop hle
  have hdiff : sin (π * t) - sin (π * pred N t) ≤ π / N := by
    have h := (le_abs_self _).trans (abs_sin_sub_sin_le (π * t) (π * pred N t))
    rw [abs_of_nonneg (sub_nonneg.mpr hle)] at h
    rw [div_eq_mul_inv] at hgap ⊢
    linarith only [h, mul_le_mul_of_nonneg_left hgap pi_pos.le]
  have hsum : sin (π * t) + sin (π * pred N t) ≤ √(q t) := by
    have he : (2 * sin (π * t)) ^ 2 = q t := by
      unfold q
      ring
    apply le_trans _ (le_sqrt_of_sq_le he.le)
    linarith only [hsin]
  calc
    q t - q (pred N t) =
        4 * ((sin (π * t) - sin (π * pred N t)) * (sin (π * t) + sin (π * pred N t))) := by
      unfold q
      ring
    _ ≤ 4 * (π / N * √(q t)) := by
      apply mul_le_mul_of_nonneg_left _ (by norm_num)
      exact mul_le_mul_of_nonneg hdiff hsum (sub_nonneg.mpr hsin) (sqrt_nonneg _)
    _ = _ := by ring

private theorem constant_eq (hN : 0 < N) :
    4 * π / N * √(4 * π / N) = 8 * π ^ (3 / 2 : ℝ) * (N : ℝ) ^ (-(3 / 2 : ℝ)) := by
  have hn : (0 : ℝ) < N := by exact_mod_cast hN
  have hs : √(4 : ℝ) = 2 := (sqrt_eq_iff_eq_sq (by norm_num) (by norm_num)).mpr (by norm_num)
  rw [sqrt_div (by positivity), sqrt_mul (by norm_num), hs, sqrt_eq_rpow, sqrt_eq_rpow,
    rpow_neg hn.le, show (3 / 2 : ℝ) = 1 / 2 + 1 by norm_num, rpow_add_one pi_pos.ne',
    rpow_add_one hn.ne']
  ring

/-- One rounding step for a target height in `(0,4]`. The residual is
strictly positive, stays in the same interval, and satisfies both error bounds. -/
theorem step {H : ℝ} (hN : 0 < N) (hH : H ∈ Ioc (0 : ℝ) 4) :
    let r := H - q (pred N (angle H))
    index N (angle H) < N ∧ r ∈ Ioc (0 : ℝ) 4 ∧
      r ≤ 4 * π / N ∧ r ≤ 4 * π / N * √H := by
  obtain ⟨ht, he⟩ := angle_spec hH
  have hp := residual_pos q_strictMonoOn hN ht
  have h₁ := first_error hN ht.1
  have h₂ := second_error hN ht
  rw [he] at hp h₁ h₂
  refine ⟨index_lt hN ⟨ht.1, ht.2.trans (by norm_num)⟩, ⟨hp, ?_⟩, h₁, h₂⟩
  exact (sub_le_self H (show 0 ≤ q _ by unfold q; positivity)).trans hH.2

/-- First round below the inverse at `4 - c`, then round below the inverse
at the remaining height. This works even if either inverse is a grid point. -/
theorem explicit_witness {c : ℝ} (hc : 0 < c) (hc' : c < 4) (hN : 2 ≤ N) :
    let β := angle (4 - c)
    let y := pred N β
    let H := 4 - c - q y
    let α := angle H
    let x := pred N α
    index N β < N ∧ index N α < N ∧ q β = 4 - c ∧ 0 < H ∧ q α = H ∧
      0 < F c x y ∧ F c x y ≤ 8 * π ^ (3 / 2 : ℝ) * (N : ℝ) ^ (-(3 / 2 : ℝ)) := by
  have hn : 0 < N := by omega
  have ht : 4 - c ∈ Ioc (0 : ℝ) 4 := ⟨sub_pos.mpr hc', sub_le_self _ hc.le⟩
  obtain ⟨hy, hH, h₁, _⟩ := step hn ht
  obtain ⟨hx, hr, _, h₂⟩ := step hn hH
  refine ⟨hy, hx, (angle_spec ht).2, hH.1, (angle_spec hH).2, ?_⟩
  rw [F, sub_right_comm]
  refine ⟨hr.1, h₂.trans ?_⟩
  rw [← constant_eq hn]
  exact mul_le_mul_of_nonneg_left (sqrt_le_sqrt h₁) (by positivity)

/-- Every level admits bounded natural indices witnessing the estimate for
the cosine family in Paper III. -/
theorem exists_grid_witness {c : ℝ} (hc : 0 < c) (hc' : c < 4) (hN : 2 ≤ N) :
    ∃ a b : ℕ, a < N ∧ b < N ∧
      2 * cos (2 * π * (a / (N : ℝ))) + 2 * cos (2 * π * (b / (N : ℝ))) - c ∈
        Ioc (0 : ℝ) (8 * π ^ (3 / 2 : ℝ) * (N : ℝ) ^ (-(3 / 2 : ℝ))) := by
  obtain ⟨hy, hx, _, _, _, hp, hu⟩ := explicit_witness hc hc' hN
  rw [F_eq_cos] at hp hu
  exact ⟨_, _, hx, hy, hp, hu⟩

end Cyclotomic.GridWitness
