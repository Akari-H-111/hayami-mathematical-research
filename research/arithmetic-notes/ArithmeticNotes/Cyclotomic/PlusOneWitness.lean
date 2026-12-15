import ArithmeticNotes.Cyclotomic.GridWitness

/-!
# A strictly positive five-term sum at every level

Round the second coordinate up from `1/6`. For the first, reflect the
inverse chord angle about `1/2` before taking a strict grid predecessor.
Only real angles are reflected, so the construction also works at odd levels.
The two indices may coincide and need not be coprime to the level.
-/

noncomputable section

open Real Set
open Cyclotomic.GridWitness

namespace Cyclotomic.PlusOneWitness

variable {N : ℕ}

/-- The least integer at least `N/6`. -/
def secondIndex (N : ℕ) : ℕ := (N + 5) / 6

/-- The height to exceed with the reflected squared chord. -/
def height (N : ℕ) : ℝ := 1 - 2 * cos (2 * π * (secondIndex N / (N : ℝ)))

/-- The strict predecessor also handles an exact hit at the reflected angle. -/
def firstIndex (N : ℕ) : ℕ := index N (1 / 2 - angle (height N))

theorem height_spec (hN : 2 ≤ N) :
    secondIndex N < N ∧ height N ∈ Icc (0 : ℝ) 3 ∧ height N ≤ 4 * π / N := by
  have hn : (0 : ℝ) < N := by exact_mod_cast (show 0 < N by omega)
  have hb : N ≤ 6 * secondIndex N ∧ 2 * secondIndex N ≤ N ∧
      6 * secondIndex N ≤ N + 5 := by
    unfold secondIndex
    by_cases h : N = 2 <;> omega
  have hlo : (N : ℝ) ≤ 6 * (secondIndex N : ℝ) := by exact_mod_cast hb.1
  have hhi : 2 * (secondIndex N : ℝ) ≤ N := by exact_mod_cast hb.2.1
  have hup : 6 * (secondIndex N : ℝ) ≤ N + 5 := by exact_mod_cast hb.2.2
  let y := secondIndex N / (N : ℝ)
  have h₁ : 1 / 6 ≤ y := (le_div_iff₀ hn).mpr (by linarith only [hlo])
  have h₂ : y ≤ 1 / 2 := (div_le_iff₀ hn).mpr (by linarith only [hhi])
  have h₃ : y - 1 / 6 ≤ 1 / (N : ℝ) := by
    unfold y
    rw [sub_le_iff_le_add, ← sub_le_iff_le_add', ← sub_div, div_le_iff₀ hn]
    linarith only [hup]
  have hl : π / 3 ≤ 2 * π * y := by
    linarith only [mul_le_mul_of_nonneg_left h₁ pi_pos.le]
  have hr : 2 * π * y ≤ π := by
    linarith only [mul_le_mul_of_nonneg_left h₂ pi_pos.le]
  have hc := cos_le_cos_of_nonneg_of_le_pi (by positivity) hr hl
  have hd := (le_abs_self _).trans (abs_cos_sub_cos_le (π / 3) (2 * π * y))
  rw [abs_of_nonpos (sub_nonpos.mpr hl), cos_pi_div_three] at hd
  rw [cos_pi_div_three] at hc
  refine ⟨by omega, ?_⟩
  change 1 - 2 * cos (2 * π * y) ∈ Icc (0 : ℝ) 3 ∧ 1 - 2 * cos (2 * π * y) ≤ 4 * π / N
  refine ⟨⟨by linarith only [hc], by linarith only [neg_one_le_cos (2 * π * y)]⟩, ?_⟩
  rw [div_eq_mul_inv _ (N : ℝ)] at h₃ ⊢
  linarith only [hd, mul_le_mul_of_nonneg_left h₃ pi_pos.le]

private theorem angle_spec_nonneg {H : ℝ} (hH : H ∈ Icc (0 : ℝ) 3) :
    angle H ∈ Ico (0 : ℝ) (1 / 2) ∧ q (angle H) = H := by
  rcases hH.1.eq_or_lt with he | hp
  · subst H
    norm_num [angle, q]
  obtain ⟨ht, he⟩ := angle_spec ⟨hp, by linarith only [hH.2]⟩
  refine ⟨⟨ht.1.le, ht.2.lt_of_ne ?_⟩, he⟩
  intro h
  rw [h, q_eq_cos, show 2 * π * (1 / 2) = π by ring, cos_pi] at he
  linarith only [he, hH.2]

/-- Reflection turns the strict predecessor into a point strictly above
the target angle, no more than one mesh interval away. -/
theorem reflected_spec (hN : 0 < N) {θ : ℝ} (hθ : θ ∈ Ico (0 : ℝ) (1 / 2)) :
    let t := 1 / 2 - θ
    let s := 1 / 2 - pred N t
    index N t < N ∧ θ < s ∧ s ≤ 1 / 2 ∧ s - θ ≤ 1 / (N : ℝ) := by
  have ht : 0 < 1 / 2 - θ := sub_pos.mpr hθ.2
  obtain ⟨hlt, hgap⟩ := pred_spec hN ht
  refine ⟨index_lt hN ⟨ht, by linarith only [hθ.1]⟩, ?_, sub_le_self _ (pred_nonneg _ _), ?_⟩
  · linarith only [hlt]
  · linarith only [hgap]

/-- The forward chord error includes the square of the mesh increment. -/
theorem forward_error {θ s : ℝ} (hθ : 0 ≤ θ) (hs : θ < s) (htop : s ≤ 1 / 2)
    (hgap : s - θ ≤ 1 / (N : ℝ)) :
    0 < q s - q θ ∧ q s - q θ ≤ 4 * π / N * √(q θ) + 4 * (π / N) ^ 2 := by
  have hs₀ := hθ.trans hs.le
  refine ⟨sub_pos.mpr (q_strictMonoOn ⟨hθ, hs.le.trans htop⟩ ⟨hs₀, htop⟩ hs), ?_⟩
  have hsin : 0 ≤ sin (π * s) := sin_nonneg_of_nonneg_of_le_pi
    (mul_nonneg pi_pos.le hs₀) (by linarith only [mul_le_mul_of_nonneg_left htop pi_pos.le, pi_pos])
  have hd := (le_abs_self _).trans (abs_sin_sub_sin_le (π * s) (π * θ))
  rw [abs_of_nonneg (sub_nonneg.mpr (mul_le_mul_of_nonneg_left hs.le pi_pos.le))] at hd
  have hu : sin (π * s) ≤ sin (π * θ) + π / N := by
    rw [div_eq_mul_inv] at hgap ⊢
    linarith only [hd, mul_le_mul_of_nonneg_left hgap pi_pos.le]
  have hroot : 2 * sin (π * θ) ≤ √(q θ) := by
    apply le_sqrt_of_sq_le
    unfold q
    exact le_of_eq (by ring)
  calc
    q s - q θ ≤ 4 * (sin (π * θ) + π / N) ^ 2 - q θ :=
      sub_le_sub (mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hsin hu 2) (by norm_num)) le_rfl
    _ = 4 * π / N * (2 * sin (π * θ)) + 4 * (π / N) ^ 2 := by unfold q; ring
    _ ≤ _ := add_le_add (mul_le_mul_of_nonneg_left hroot (by positivity)) le_rfl

private theorem bound_eq (hN : 0 < N) :
    4 * π / N * √(4 * π / N) + 4 * (π / N) ^ 2 =
      8 * π ^ (3 / 2 : ℝ) * (N : ℝ) ^ (-(3 / 2 : ℝ)) + 4 * π ^ 2 * (N : ℝ) ^ (-2 : ℝ) := by
  have hn : (0 : ℝ) < N := by exact_mod_cast hN
  have hs : √(4 : ℝ) = 2 := (sqrt_eq_iff_eq_sq (by norm_num) (by norm_num)).mpr (by norm_num)
  rw [sqrt_div (by positivity), sqrt_mul (by norm_num), hs, sqrt_eq_rpow, sqrt_eq_rpow,
    rpow_neg hn.le, rpow_neg hn.le, rpow_two, show (3 / 2 : ℝ) = 1 / 2 + 1 by norm_num,
    rpow_add_one pi_pos.ne', rpow_add_one hn.ne']
  ring

/-- Explicit indices for a strictly positive sum, for both parities of `N`. -/
theorem explicit_witness (hN : 2 ≤ N) :
    let a := firstIndex N
    let b := secondIndex N
    a < N ∧ b < N ∧
      1 + 2 * cos (2 * π * (a / (N : ℝ))) + 2 * cos (2 * π * (b / (N : ℝ))) ∈
        Ioc (0 : ℝ) (8 * π ^ (3 / 2 : ℝ) * (N : ℝ) ^ (-(3 / 2 : ℝ)) +
          4 * π ^ 2 * (N : ℝ) ^ (-2 : ℝ)) := by
  have hn : 0 < N := by omega
  obtain ⟨hb, hH, hu⟩ := height_spec hN
  obtain ⟨hθ, he⟩ := angle_spec_nonneg hH
  obtain ⟨ha, hlt, htop, hgap⟩ := reflected_spec hn hθ
  obtain ⟨hp, hbound⟩ := forward_error hθ.1 hlt htop hgap
  rw [he] at hp hbound
  let x := firstIndex N / (N : ℝ)
  have hsum : 1 + 2 * cos (2 * π * x) + 2 * cos (2 * π * (secondIndex N / (N : ℝ))) =
      q (1 / 2 - x) - height N := by
    rw [q_eq_cos, show 2 * π * (1 / 2 - x) = π - 2 * π * x by ring, cos_pi_sub, height]
    ring
  refine ⟨ha, hb, ?_⟩
  rw [hsum, ← bound_eq hn]
  exact ⟨hp, hbound.trans (add_le_add (mul_le_mul_of_nonneg_left (sqrt_le_sqrt hu)
    (by positivity)) le_rfl)⟩

/-- A positive symmetric five-term sum of size `O(N^(-3/2))` at every level. -/
theorem exists_plus_one_witness (hN : 2 ≤ N) :
    ∃ a b : ℕ, a < N ∧ b < N ∧
      1 + 2 * cos (2 * π * (a / (N : ℝ))) + 2 * cos (2 * π * (b / (N : ℝ))) ∈
        Ioc (0 : ℝ) (8 * π ^ (3 / 2 : ℝ) * (N : ℝ) ^ (-(3 / 2 : ℝ)) +
          4 * π ^ 2 * (N : ℝ) ^ (-2 : ℝ)) :=
  ⟨firstIndex N, secondIndex N, explicit_witness hN⟩

end Cyclotomic.PlusOneWitness
