import Mathlib.Analysis.Calculus.Deriv.Inv
import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.Analysis.Complex.Polynomial.Basic
import Mathlib.RingTheory.RootsOfUnity.Complex
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring

/-!
# Exceptional fibers of the stationary Laurent family

For the coordinatewise power map of exponent `N` on the open complex torus,
we test the level equation and the four actual complex coordinate derivatives.
At a fixed exceptional value the solutions form one power-map fiber. Choosing
one root identifies this fiber with four independent roots of unity.

The base discriminant and general power-map counts also occur in SelfSimilarCY,
`CriticalLocus` and `CoveringDeck`. Here we compute the exceptional set directly
at every positive exponent, including `N = D ^ n`. No compactification is used.
-/

namespace ExceptionalFiber

noncomputable section

abbrev Torus := Fin 4 → ℂˣ

/-- The Laurent potential after raising each coordinate to the power `N`. -/
def potential (N : ℕ) (κ : ℂ) (x : Fin 4 → ℂ) : ℂ :=
  (∑ i, x i ^ N) + κ / (∏ i, x i ^ N)

/-- The level equation together with vanishing of all four coordinate derivatives. -/
def CriticalOnLevel (N : ℕ) (κ c : ℂ) (z : Torus) : Prop :=
  potential N κ (fun i => z i) = c ∧
    ∀ i, HasDerivAt
      (fun t => potential N κ (Function.update (fun j => (z j : ℂ)) i t)) 0 (z i : ℂ)

variable {N : ℕ} {κ c : ℂ}

/-- The coordinate derivative factors into a nonzero scalar for positive `N`
and the difference between the corresponding and reciprocal monomials. -/
theorem hasDerivAt_coordinate (N : ℕ) (κ : ℂ) (z : Torus) (i : Fin 4) :
    HasDerivAt (fun t => potential N κ (Function.update (fun j => (z j : ℂ)) i t))
      ((N : ℂ) * (z i : ℂ) ^ (N - 1) / (z i : ℂ) ^ N *
        ((z i : ℂ) ^ N - κ / ∏ j, (z j : ℂ) ^ N)) (z i : ℂ) := by
  let x := fun j => (z j : ℂ)
  let s := Finset.univ.erase i
  let p := ∏ j ∈ s, x j ^ N
  have hp : p ≠ 0 := Finset.prod_ne_zero_iff.mpr fun j _ => pow_ne_zero N (z j).ne_zero
  have hi : x i ≠ 0 := (z i).ne_zero
  have hs (t : ℂ) : potential N κ (Function.update x i t) =
      (t ^ N + ∑ j ∈ s, x j ^ N) + κ / (t ^ N * p) := by
    have hu : (fun j => Function.update x i t j ^ N) =
        Function.update (fun j => x j ^ N) i (t ^ N) :=
      Function.comp_update (fun v => v ^ N) x i t
    unfold potential
    simp only [hu, Finset.sum_update_of_mem (Finset.mem_univ i),
      Finset.prod_update_of_mem (Finset.mem_univ i), Finset.sdiff_singleton_eq_erase, p, s]
  have h := hasDerivAt_pow N (x i)
  have hd := (h.add_const (∑ j ∈ s, x j ^ N)).fun_add
    ((hasDerivAt_const (x i) κ).fun_div (h.mul_const p) (mul_ne_zero (pow_ne_zero _ hi) hp))
  rw [funext hs]
  convert hd using 1
  rw [← Finset.mul_prod_erase _ _ (Finset.mem_univ i)]
  change (N : ℂ) * x i ^ (N - 1) / x i ^ N * (x i ^ N - κ / (x i ^ N * p)) = _
  field_simp
  ring

/-- The coordinate tests are equivalent to the four Laurent equations. -/
theorem criticalOnLevel_iff_equations (hN : 0 < N) (κ c : ℂ) (z : Torus) :
    CriticalOnLevel N κ c z ↔
      potential N κ (fun i => z i) = c ∧
        ∀ i, (z i : ℂ) ^ N = κ / ∏ j, (z j : ℂ) ^ N := by
  refine and_congr_right fun _ => forall_congr' fun i => ?_
  have hd := hasDerivAt_coordinate N κ z i
  have hn : (N : ℂ) ≠ 0 := Nat.cast_ne_zero.mpr hN.ne'
  constructor
  · intro h
    exact sub_eq_zero.mp ((mul_eq_zero.mp (hd.unique h)).resolve_left
      (div_ne_zero (mul_ne_zero hn (pow_ne_zero _ (z i).ne_zero))
        (pow_ne_zero _ (z i).ne_zero)))
  · intro h
    rwa [h, sub_self, mul_zero] at hd

/-- A point on a critical level maps to the diagonal with value `c / 5`,
and every lift of this diagonal on the discriminant is critical. -/
theorem criticalOnLevel_iff (hN : 0 < N) (κ c : ℂ) (z : Torus) :
    CriticalOnLevel N κ c z ↔
      c ^ 5 = 5 ^ 5 * κ ∧ ∀ i, (z i : ℂ) ^ N = c / 5 := by
  rw [criticalOnLevel_iff_equations hN]
  let a := κ / ∏ j, (z j : ℂ) ^ N
  have hp : (∏ j, (z j : ℂ) ^ N) ≠ 0 :=
    Finset.prod_ne_zero_iff.mpr fun j _ => pow_ne_zero N (z j).ne_zero
  constructor
  · rintro ⟨hc, hz⟩
    change ∀ i, (z i : ℂ) ^ N = a at hz
    change (∑ i, (z i : ℂ) ^ N) + a = c at hc
    have hc' : c = 5 * a := by
      rw [← hc, Finset.sum_congr rfl (fun i _ => hz i)]
      simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
      ring
    have hk : a * (∏ j, (z j : ℂ) ^ N) = κ := div_mul_cancel₀ _ hp
    rw [Finset.prod_congr rfl (fun i _ => hz i), Finset.prod_const,
      Finset.card_univ, Fintype.card_fin, ← pow_succ'] at hk
    rw [hc', mul_pow, hk]
    exact ⟨rfl, fun i => by rw [hz i]; ring⟩
  · rintro ⟨hc, hz⟩
    have ha : κ / (∏ j, (z j : ℂ) ^ N) = c / 5 := by
      rw [div_eq_iff hp, Finset.prod_congr rfl (fun i _ => hz i),
        Finset.prod_const, Finset.card_univ, Fintype.card_fin, ← pow_succ',
        div_pow, hc]
      ring
    unfold potential
    rw [ha, Finset.sum_congr rfl (fun i _ => hz i)]
    refine ⟨?_, hz⟩
    simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
    ring

/-- After choosing `r` above `c / 5`, dividing every coordinate by `r` gives
a bijection with the four independent root-of-unity choices. -/
def criticalEquivRoots (hN : 0 < N) (hc : c ^ 5 = 5 ^ 5 * κ)
    (r : ℂˣ) (hr : (r : ℂ) ^ N = c / 5) :
    {z : Torus // CriticalOnLevel N κ c z} ≃ (Fin 4 → rootsOfUnity N ℂ) where
  toFun z i := ⟨z.val i / r, by
    rw [mem_rootsOfUnity', Units.val_div_eq_div_val, div_pow,
      ((criticalOnLevel_iff hN κ c z.val).mp z.property).2 i, ← hr]
    exact div_self (pow_ne_zero N r.ne_zero)⟩
  invFun u := ⟨fun i => (u i).val * r, by
    refine (criticalOnLevel_iff hN κ c _).mpr ⟨hc, fun i => ?_⟩
    rw [Units.val_mul, mul_pow, (mem_rootsOfUnity' _ _).mp (u i).property, one_mul, hr]⟩
  left_inv z := Subtype.ext (funext fun i => div_mul_cancel (z.val i) r)
  right_inv u := funext fun i => Subtype.ext (mul_div_cancel_right (u i).val r)

/-- Exactly `N ^ 4` points solve the level and derivative equations over
a nonzero parameter on the discriminant. -/
theorem card_criticalOnLevel (hN : 0 < N) (hκ : κ ≠ 0) (hc : c ^ 5 = 5 ^ 5 * κ) :
    Nat.card {z : Torus // CriticalOnLevel N κ c z} = N ^ 4 := by
  have h5 : (5 : ℂ) ≠ 0 := by norm_num
  have hc0 : c ≠ 0 := (pow_ne_zero_iff (by decide : 5 ≠ 0)).mp
    (hc.symm ▸ mul_ne_zero (pow_ne_zero 5 h5) hκ)
  obtain ⟨r, hr⟩ := IsAlgClosed.exists_pow_nat_eq (c / 5) hN
  have hr0 : r ≠ 0 := (pow_ne_zero_iff hN.ne').mp (hr.symm ▸ div_ne_zero hc0 h5)
  let : NeZero N := ⟨hN.ne'⟩
  rw [Nat.card_congr (criticalEquivRoots hN hc (Units.mk0 r hr0) hr),
    Nat.card_fun, Complex.card_rootsOfUnity, Nat.card_fin]

theorem finite_criticalOnLevel (hN : 0 < N) (hκ : κ ≠ 0) (hc : c ^ 5 = 5 ^ 5 * κ) :
    Finite {z : Torus // CriticalOnLevel N κ c z} :=
  Nat.finite_of_card_ne_zero (by
    rw [card_criticalOnLevel hN hκ hc]
    exact pow_ne_zero _ hN.ne')

end

end ExceptionalFiber
