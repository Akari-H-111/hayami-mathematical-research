import InfoTop.WedgeRow
import Mathlib.Algebra.Ring.GeomSum

/-!
# The reverse-divisibility diagram of the wedge

`S_k(z) = 1 + z + ⋯ + z^{k-1}`. Wrapping each loop of the wedge `k` times gives the chain map
`T_{q,k} : C(kq)_1 → C(q)_1`, `(T_{q,k} c)_j = S_k(z_{q,j}) c_j`.

* `geomS_mul_sub_one`: `(z - 1) S_k(z) = z^k - 1`.
* `geomS_mul_geomS_pow`: `S_k(z) S_l(z^k) = S_{kl}(z)`.
* `norm_geomS_le`: `‖S_k(z)‖ ≤ k` when `‖z‖ = 1`.
* `wedgeBoundary_arithMap`: the chain identity `∂_q T_{q,k} = ∂_{kq}`.
* `arithMap_comp`, `arithMap_one`: `T_{q,k} T_{kq,l} = T_{q,kl}` and `T_{q,1} = id`.
* `arithMap_nonexpansive`: `q^2 ‖T_{q,k} c‖_2^2 ≤ (kq)^2 ‖c‖_2^2`, i.e. the maps are
  nonexpansive for the scale-weighted norms `‖c‖_q = q ‖c‖_2`.
-/

namespace InfoTop

open Finset

/-- `S_k(z) = 1 + z + ⋯ + z^{k-1}`. -/
def geomS {R : Type*} [Semiring R] (k : ℕ) (z : R) : R :=
  ∑ i ∈ range k, z ^ i

theorem geomS_mul_sub_one {R : Type*} [Ring R] (k : ℕ) (z : R) :
    (z - 1) * geomS k z = z ^ k - 1 :=
  mul_geom_sum z k

theorem geomS_mul_geomS_pow {R : Type*} [CommSemiring R] (k l : ℕ) (z : R) :
    geomS k z * geomS l (z ^ k) = geomS (k * l) z := by
  induction l with
  | zero => simp [geomS]
  | succ l ih =>
    have e1 : geomS (l + 1) (z ^ k) = geomS l (z ^ k) + (z ^ k) ^ l :=
      Finset.sum_range_succ _ _
    have e2 : geomS (k * (l + 1)) z = geomS (k * l) z + ∑ i ∈ range k, z ^ (k * l + i) := by
      rw [Nat.mul_succ]
      exact Finset.sum_range_add _ _ _
    rw [e1, e2, mul_add, ih]
    congr 1
    simp only [geomS, Finset.sum_mul]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [← pow_mul, pow_add, mul_comm]

theorem norm_geomS_le (k : ℕ) {z : ℂ} (hz : ‖z‖ = 1) : ‖geomS k z‖ ≤ k := by
  calc ‖geomS k z‖ ≤ ∑ i ∈ range k, ‖z ^ i‖ := norm_sum_le _ _
    _ = k := by simp [norm_pow, hz]

theorem holonomy_pow {d : ℕ} (x : Fin d → ℝ) (q k : ℕ) (j : Fin d) :
    holonomy x q j ^ k = holonomy x (k * q) j := by
  rw [holonomy, holonomy, ← Complex.exp_nat_mul]
  congr 1
  push_cast
  ring

theorem norm_holonomy {d : ℕ} (x : Fin d → ℝ) (q : ℕ) (j : Fin d) : ‖holonomy x q j‖ = 1 :=
  Complex.norm_exp_ofReal_mul_I _

/-- The arithmetic chain map `T_{q,k} : C(kq)_1 → C(q)_1`. -/
noncomputable def arithMap {d : ℕ} (x : Fin d → ℝ) (q k : ℕ) (c : Fin d → ℂ) : Fin d → ℂ :=
  fun j => geomS k (holonomy x q j) * c j

/-- The chain identity `∂_{q,x} T_{q,k} = ∂_{kq,x}`. -/
theorem wedgeBoundary_arithMap {d : ℕ} (x : Fin d → ℝ) (q k : ℕ) (c : Fin d → ℂ) :
    wedgeBoundary x q (arithMap x q k c) = wedgeBoundary x (k * q) c := by
  simp only [wedgeBoundary, arithMap]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [← mul_assoc, geomS_mul_sub_one, holonomy_pow]

/-- Composition law `T_{q,k} T_{kq,l} = T_{q,kl}`. -/
theorem arithMap_comp {d : ℕ} (x : Fin d → ℝ) (q k l : ℕ) (c : Fin d → ℂ) :
    arithMap x q k (arithMap x (k * q) l c) = arithMap x q (k * l) c := by
  funext j
  simp only [arithMap]
  rw [← holonomy_pow, ← mul_assoc, geomS_mul_geomS_pow]

theorem arithMap_one {d : ℕ} (x : Fin d → ℝ) (q : ℕ) (c : Fin d → ℂ) :
    arithMap x q 1 c = c := by
  funext j
  simp [arithMap, geomS]

/-- Coordinatewise bound `‖(T_{q,k} c)_j‖ ≤ k ‖c_j‖`. -/
theorem norm_arithMap_apply_le {d : ℕ} (x : Fin d → ℝ) (q k : ℕ) (c : Fin d → ℂ)
    (j : Fin d) : ‖arithMap x q k c j‖ ≤ k * ‖c j‖ := by
  rw [arithMap, norm_mul]
  exact mul_le_mul_of_nonneg_right (norm_geomS_le k (norm_holonomy x q j)) (norm_nonneg _)

/-- Nonexpansiveness for the scale-weighted norms: `(q ‖T_{q,k} c‖_2)^2 ≤ (kq ‖c‖_2)^2`. -/
theorem arithMap_nonexpansive {d : ℕ} (x : Fin d → ℝ) (q k : ℕ) (c : Fin d → ℂ) :
    (q : ℝ) ^ 2 * ∑ j, ‖arithMap x q k c j‖ ^ 2 ≤ ((k * q : ℕ) : ℝ) ^ 2 * ∑ j, ‖c j‖ ^ 2 := by
  have h : ∑ j, ‖arithMap x q k c j‖ ^ 2 ≤ (k : ℝ) ^ 2 * ∑ j, ‖c j‖ ^ 2 := by
    rw [Finset.mul_sum]
    refine Finset.sum_le_sum fun j _ => ?_
    rw [← mul_pow]
    exact pow_le_pow_left₀ (norm_nonneg _) (norm_arithMap_apply_le x q k c j) 2
  calc (q : ℝ) ^ 2 * ∑ j, ‖arithMap x q k c j‖ ^ 2
      ≤ (q : ℝ) ^ 2 * ((k : ℝ) ^ 2 * ∑ j, ‖c j‖ ^ 2) :=
        mul_le_mul_of_nonneg_left h (by positivity)
    _ = ((k * q : ℕ) : ℝ) ^ 2 * ∑ j, ‖c j‖ ^ 2 := by push_cast; ring

end InfoTop
