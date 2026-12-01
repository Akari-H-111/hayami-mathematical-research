import InfoTop.WedgeRow
import Mathlib.RingTheory.MvPolynomial.Symmetric.NewtonIdentities
import Mathlib.RingTheory.Polynomial.Vieta
import Mathlib.Algebra.Polynomial.Roots
import Mathlib.Algebra.Polynomial.BigOperators

/-!
# Chebyshev–Newton rigidity of the wedge

* `esymm_eq_of_psum_eq`, `multiset_eq_of_psum_eq`: in characteristic zero, the power sums
  `p_1, …, p_d` of `d` numbers determine their elementary symmetric functions (Newton's
  identities), hence the multiset of the numbers.
* `sum_eval_eq_of_chebyshev`: if `Σ_j T_k(c_j) = Σ_j T_k(c'_j)` for `1 ≤ k ≤ d`, then
  `Σ_j P(c_j) = Σ_j P(c'_j)` for every real polynomial `P` of degree `≤ d`. The proof is the
  triangular inversion that uses the leading coefficient `2^{k-1}` of `T_k`.
* `multiset_eq_of_chebyshev_sums`: the Chebyshev sums `k = 1, …, d` determine the multiset.
* `cos_multiset_eq_of_bSq`: `b_1, …, b_d` of the wedge determine the multiset
  `{cos 2πx_j}`, and `bSq_eq_of_cos_multiset_eq` and `bSq_all_of_first_d` show that this
  multiset in turn determines every `b_q`.
-/

namespace InfoTop

open Finset Polynomial

section Newton

variable {K : Type*} [Field K] [CharZero K] {d : ℕ}

omit [CharZero K] in
theorem aeval_psum (x : Fin d → K) (k : ℕ) :
    MvPolynomial.aeval x (MvPolynomial.psum (Fin d) K k) = ∑ j, x j ^ k := by
  simp [MvPolynomial.psum, map_sum, map_pow, MvPolynomial.aeval_X]

/-- Newton's identities: equal power sums `p_1..p_d` give equal `e_0..e_d`. -/
theorem esymm_eq_of_psum_eq (x y : Fin d → K)
    (h : ∀ k, 1 ≤ k → k ≤ d → ∑ j, x j ^ k = ∑ j, y j ^ k) :
    ∀ k, k ≤ d → (univ.val.map x).esymm k = (univ.val.map y).esymm k := by
  intro k
  induction k using Nat.strong_induction_on with
  | _ k ih =>
    intro hk
    rcases Nat.eq_zero_or_pos k with rfl | hpos
    · simp [Multiset.esymm]
    have key : ∀ z : Fin d → K, (k : K) * (univ.val.map z).esymm k =
        (-1) ^ (k + 1) * ∑ a ∈ Finset.antidiagonal k with a.1 < k,
          (-1) ^ a.1 * (univ.val.map z).esymm a.1 * ∑ j, z j ^ a.2 := by
      intro z
      have e := congrArg (MvPolynomial.aeval z) (MvPolynomial.mul_esymm_eq_sum (Fin d) K k)
      simpa [map_mul, map_sum, map_pow, MvPolynomial.aeval_esymm_eq_multiset_esymm,
        aeval_psum] using e
    have hsum : (k : K) * (univ.val.map x).esymm k = (k : K) * (univ.val.map y).esymm k := by
      rw [key x, key y]
      congr 1
      refine Finset.sum_congr rfl fun a ha => ?_
      rw [Finset.mem_filter, Finset.mem_antidiagonal] at ha
      rw [ih a.1 ha.2 (by omega), h a.2 (by omega) (by omega)]
    exact mul_left_cancel₀ (Nat.cast_ne_zero.mpr hpos.ne') hsum

/-- In characteristic zero, `p_1..p_d` determine the multiset of `d` numbers. -/
theorem multiset_eq_of_psum_eq (x y : Fin d → K)
    (h : ∀ k, 1 ≤ k → k ≤ d → ∑ j, x j ^ k = ∑ j, y j ^ k) :
    univ.val.map x = univ.val.map y := by
  have hcard : ∀ z : Fin d → K, Multiset.card (univ.val.map z) = d := by
    intro z
    simp
  have hpoly : ((univ.val.map x).map fun t => X - C t).prod
      = ((univ.val.map y).map fun t => X - C t).prod := by
    ext n
    by_cases hn : n ≤ d
    · rw [Multiset.prod_X_sub_C_coeff _ (by rw [hcard]; exact hn),
        Multiset.prod_X_sub_C_coeff _ (by rw [hcard]; exact hn), hcard, hcard,
        esymm_eq_of_psum_eq x y h (d - n) (Nat.sub_le d n)]
    · have hn' : d < n := not_le.mp hn
      have hdeg : ∀ z : Fin d → K,
          ((univ.val.map z).map fun t => X - C t).prod.natDegree < n := by
        intro z
        rw [natDegree_multiset_prod_X_sub_C_eq_card, hcard]
        exact hn'
      rw [coeff_eq_zero_of_natDegree_lt (hdeg x), coeff_eq_zero_of_natDegree_lt (hdeg y)]
  have := congrArg Polynomial.roots hpoly
  rwa [roots_multiset_prod_X_sub_C, roots_multiset_prod_X_sub_C] at this

end Newton

section Chebyshev

variable {d : ℕ}

/-- Triangular inversion: equal Chebyshev sums for `1 ≤ k ≤ d` give equal sums of every
polynomial of degree `≤ d`. -/
theorem sum_eval_eq_of_chebyshev (c c' : Fin d → ℝ)
    (h : ∀ k : ℕ, 1 ≤ k → k ≤ d →
      ∑ j, (Chebyshev.T ℝ (k : ℤ)).eval (c j) = ∑ j, (Chebyshev.T ℝ (k : ℤ)).eval (c' j)) :
    ∀ n, n ≤ d → ∀ P : ℝ[X], P.natDegree ≤ n → ∑ j, P.eval (c j) = ∑ j, P.eval (c' j) := by
  intro n
  induction n with
  | zero =>
    intro _ P hP
    rw [eq_C_of_natDegree_le_zero hP]
    simp
  | succ n ih =>
    intro hn P hP
    set T := Chebyshev.T ℝ ((n + 1 : ℕ) : ℤ)
    have hTdeg : T.natDegree = n + 1 := by
      rw [Chebyshev.natDegree_T]
      rfl
    have hTlc : T.leadingCoeff ≠ 0 := by
      rw [Chebyshev.leadingCoeff_T]
      exact pow_ne_zero _ two_ne_zero
    set a := P.coeff (n + 1) / T.leadingCoeff
    set Q := P - C a * T
    have hQ : Q.natDegree ≤ n := by
      rw [natDegree_le_iff_coeff_eq_zero]
      intro N hN
      simp only [Q, coeff_sub, coeff_C_mul]
      rcases Nat.lt_or_ge (n + 1) N with hN' | hN'
      · rw [coeff_eq_zero_of_natDegree_lt (hP.trans_lt hN'),
          coeff_eq_zero_of_natDegree_lt (hTdeg ▸ hN')]
        ring
      · have hNe : N = n + 1 := by omega
        rw [hNe, ← hTdeg, coeff_natDegree, hTdeg]
        simp only [a]
        field_simp
        ring
    have hPQ : P = Q + C a * T := by simp [Q]
    rw [hPQ]
    simp only [eval_add, eval_mul, eval_C, Finset.sum_add_distrib, ← Finset.mul_sum]
    rw [ih (by omega) Q hQ, h (n + 1) (by omega) hn]

/-- The Chebyshev sums for `k = 1, …, d` determine the multiset of `d` real numbers. -/
theorem multiset_eq_of_chebyshev_sums (c c' : Fin d → ℝ)
    (h : ∀ k : ℕ, 1 ≤ k → k ≤ d →
      ∑ j, (Chebyshev.T ℝ (k : ℤ)).eval (c j) = ∑ j, (Chebyshev.T ℝ (k : ℤ)).eval (c' j)) :
    univ.val.map c = univ.val.map c' := by
  apply multiset_eq_of_psum_eq
  intro k _ hk
  have := sum_eval_eq_of_chebyshev c c' h k hk (X ^ k) (by simp)
  simpa using this

/-- Wedge rigidity: `b_1, …, b_d` determine the multiset `{cos 2πx_j}`. -/
theorem cos_multiset_eq_of_bSq (x y : Fin d → ℝ)
    (h : ∀ k : ℕ, 1 ≤ k → k ≤ d → bSq x k = bSq y k) :
    univ.val.map (fun j => Real.cos (2 * Real.pi * x j))
      = univ.val.map (fun j => Real.cos (2 * Real.pi * y j)) := by
  apply multiset_eq_of_chebyshev_sums
  intro k hk1 hkd
  have e := h k hk1 hkd
  rw [bSq_eq_chebyshev, bSq_eq_chebyshev] at e
  linarith

/-- Conversely, the multiset `{cos 2πx_j}` determines every `b_q`. -/
theorem bSq_eq_of_cos_multiset_eq (x y : Fin d → ℝ)
    (h : univ.val.map (fun j => Real.cos (2 * Real.pi * x j))
      = univ.val.map (fun j => Real.cos (2 * Real.pi * y j))) (q : ℕ) :
    bSq x q = bSq y q := by
  have hs : ∀ z : Fin d → ℝ, ∑ j, (Chebyshev.T ℝ (q : ℤ)).eval (Real.cos (2 * Real.pi * z j))
      = ((univ.val.map (fun j => Real.cos (2 * Real.pi * z j))).map
          (fun t => (Chebyshev.T ℝ (q : ℤ)).eval t)).sum := by
    intro z
    rw [Multiset.map_map]
    rfl
  rw [bSq_eq_chebyshev, bSq_eq_chebyshev, hs x, hs y, h]

/-- Exact rigidity: `b_1, …, b_d` determine `b_q` for every `q`. -/
theorem bSq_all_of_first_d (x y : Fin d → ℝ)
    (h : ∀ k : ℕ, 1 ≤ k → k ≤ d → bSq x k = bSq y k) (q : ℕ) : bSq x q = bSq y q :=
  bSq_eq_of_cos_multiset_eq x y (cos_multiset_eq_of_bSq x y h) q

end Chebyshev

end InfoTop
