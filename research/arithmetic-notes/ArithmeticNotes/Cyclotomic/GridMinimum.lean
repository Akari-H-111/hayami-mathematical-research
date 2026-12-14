import ArithmeticNotes.Cyclotomic.GridWitness
import Mathlib.Data.Finset.Max
import Mathlib.Data.Finset.Prod

/-!
# The least nonzero absolute grid value

Paper III, §3 (strict convexity and every-level growth), defines `g_c(N)`
using both signs of `F_c` and omitting exact zeros. We use representatives
`0 ≤ a,b < N` and the two-step witness to bound this minimum. The last
theorem assumes the spectral identity of Paper III (eq:p3-fill-g) in the
integral cases. It does not construct the complexes or prove that identity.
-/

noncomputable section

open Real
open Cyclotomic.GridWitness

namespace Cyclotomic.GridMinimum

variable {c x : ℝ} {N : ℕ}

/-- Absolute values on the full square grid, with zero removed. -/
def values (c : ℝ) (N : ℕ) : Finset ℝ :=
  (((Finset.range N) ×ˢ (Finset.range N)).image fun p =>
    |F c (p.1 / (N : ℝ)) (p.2 / (N : ℝ))|).erase 0

theorem values_finite (c : ℝ) (N : ℕ) : (values c N : Set ℝ).Finite :=
  (values c N).finite_toSet

theorem mem_values_iff :
    x ∈ values c N ↔ ∃ a b : ℕ, a < N ∧ b < N ∧
      F c (a / (N : ℝ)) (b / (N : ℝ)) ≠ 0 ∧
      |F c (a / (N : ℝ)) (b / (N : ℝ))| = x := by
  unfold values
  rw [Finset.mem_erase, Finset.mem_image]
  constructor
  · rintro ⟨hx, ⟨a, b⟩, hab, rfl⟩
    obtain ⟨ha, hb⟩ := Finset.mem_product.mp hab
    exact ⟨a, b, Finset.mem_range.mp ha, Finset.mem_range.mp hb, abs_ne_zero.mp hx, rfl⟩
  · rintro ⟨a, b, ha, hb, hn, rfl⟩
    exact ⟨abs_ne_zero.mpr hn, (a, b),
      Finset.mem_product.mpr ⟨Finset.mem_range.mpr ha, Finset.mem_range.mpr hb⟩, rfl⟩

private theorem exists_mem_le (hc : 0 < c) (hc' : c < 4) (hN : 2 ≤ N) :
    ∃ x ∈ values c N, x ≤ 8 * π ^ (3 / 2 : ℝ) * (N : ℝ) ^ (-(3 / 2 : ℝ)) := by
  obtain ⟨a, b, ha, hb, hp, hu⟩ := exists_grid_witness hc hc' hN
  rw [← F_eq_cos] at hp hu
  exact ⟨_, mem_values_iff.mpr ⟨a, b, ha, hb, hp.ne', rfl⟩, (abs_of_pos hp).le.trans hu⟩

theorem values_nonempty (hc : 0 < c) (hc' : c < 4) (hN : 2 ≤ N) :
    (values c N).Nonempty := by
  obtain ⟨x, hx, _⟩ := exists_mem_le hc hc' hN
  exact ⟨x, hx⟩

/-- Paper III's `g_c(N)`. In the stated range the infimum is a minimum. -/
def g (c : ℝ) (N : ℕ) : ℝ := sInf (values c N : Set ℝ)

theorem g_isLeast (hc : 0 < c) (hc' : c < 4) (hN : 2 ≤ N) :
    IsLeast (values c N : Set ℝ) (g c N) := by
  have h := (values c N).isLeast_min' (values_nonempty hc hc' hN)
  rw [g, h.csInf_eq]
  exact h

theorem g_attained (hc : 0 < c) (hc' : c < 4) (hN : 2 ≤ N) :
    ∃ a b : ℕ, a < N ∧ b < N ∧ F c (a / (N : ℝ)) (b / (N : ℝ)) ≠ 0 ∧
      |F c (a / (N : ℝ)) (b / (N : ℝ))| = g c N :=
  mem_values_iff.mp (g_isLeast hc hc' hN).1

theorem g_pos (hc : 0 < c) (hc' : c < 4) (hN : 2 ≤ N) : 0 < g c N := by
  obtain ⟨a, b, _, _, hn, he⟩ := g_attained hc hc' hN
  exact he ▸ abs_pos.mpr hn

/-- Uniform in the real parameter, including levels with exact zeros. -/
theorem g_le (hc : 0 < c) (hc' : c < 4) (hN : 2 ≤ N) :
    g c N ≤ 8 * π ^ (3 / 2 : ℝ) * (N : ℝ) ^ (-(3 / 2 : ℝ)) := by
  obtain ⟨x, hx, hu⟩ := exists_mem_le hc hc' hN
  exact ((g_isLeast hc hc' hN).2 hx).trans hu

/-- Conditional transfer to the filling cost for the three parameters
of Paper III. The positive integral power is part of the geometric setup. -/
theorem fill_lower_of_eq {m : ℕ} {fill : ℝ} (hc : c ∈ ({1, 2, 3} : Set ℝ))
    (_hm : 1 ≤ m) (hN : 2 ≤ N) (hfill : fill = g c N ^ (-(m : ℤ))) :
    (8 * π ^ (3 / 2 : ℝ)) ^ (-(m : ℤ)) * (N : ℝ) ^ (3 * (m : ℝ) / 2) ≤ fill := by
  have ⟨hc₀, hc₄⟩ : 0 < c ∧ c < 4 := by
    rcases hc with rfl | rfl | rfl <;> norm_num
  have h := inv_anti₀ (pow_pos (g_pos hc₀ hc₄ hN) m)
    (pow_le_pow_left₀ (g_pos hc₀ hc₄ hN).le (g_le hc₀ hc₄ hN) m)
  rw [hfill, zpow_neg, zpow_natCast, zpow_neg, zpow_natCast,
    show 3 * (m : ℝ) / 2 = 3 / 2 * (m : ℝ) by ring, rpow_mul_natCast (by positivity)]
  rwa [mul_pow, rpow_neg (by positivity), inv_pow, mul_inv, inv_inv] at h

end Cyclotomic.GridMinimum
