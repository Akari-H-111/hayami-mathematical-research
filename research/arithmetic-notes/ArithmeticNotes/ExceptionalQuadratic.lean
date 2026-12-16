import ArithmeticNotes.ExceptionalDifferential

/-!
# Nondegeneracy of the exceptional Laurent Hessian

At a critical point, differentiating `DF(y)[y * k]` in the direction `x * h`
gives the ambient Hessian on `x * h` and `x * k`. The extra term from the
varying vector field vanishes because `DF(x) = 0`. We eliminate the reciprocal
monomial from the first derivative using the potential itself.

For the base potential compare Hori–Vafa, *Mirror Symmetry*, §5.3, (5.8)–(5.9).
Here the exponent is the coordinate power, and the ambient dimension is four.
-/

open Filter Topology

namespace ExceptionalFiber

variable {N : ℕ} {κ c : ℂ} {x : Fin 4 → ℂ} {z : Torus}

private theorem fderiv_potential_mul (hN : 0 < N) (κ : ℂ) (hx : ∀ i, x i ≠ 0) (k : Fin 4 → ℂ) :
    fderiv ℂ (potential N κ) x (x * k) =
      (N : ℂ) * ((∑ i, x i ^ N * (k i + ∑ j, k j)) - potential N κ x * ∑ j, k j) := by
  rw [(hasFDerivAt_potential N κ hx).fderiv]
  simp only [sum_apply, smul_apply, smul_eq_mul,
    ContinuousLinearMap.proj_apply, Pi.mul_apply]
  trans ∑ i, (N : ℂ) * ((x i ^ N - κ / ∏ j, x j ^ N) * k i)
  · refine Finset.sum_congr rfl fun i _ => ?_
    have hi := hx i
    rw [← pow_sub_one_mul hN.ne' (x i)]
    field_simp
  unfold potential
  simp only [sub_mul, mul_add, Finset.sum_add_distrib, Finset.sum_sub_distrib,
    ← Finset.sum_mul, ← Finset.mul_sum]
  ring

private theorem fderiv_weighted_sum (hN : 0 < N) (x h w : Fin 4 → ℂ) :
    fderiv ℂ (fun y : Fin 4 → ℂ => ∑ i, y i ^ N * w i) x (x * h) =
      ∑ i, (N : ℂ) * x i ^ N * h i * w i := by
  rw [fderiv_fun_sum (A := fun i (y : Fin 4 → ℂ) => y i ^ N * w i) (by fun_prop)]
  simp only [sum_apply]
  refine Finset.sum_congr rfl fun i _ => ?_
  have hd := hasFDerivAt_apply (𝕜 := ℂ) i x
  rw [fderiv_mul_const (c := fun y : Fin 4 → ℂ => y i ^ N) (hd.differentiableAt.pow N),
    fderiv_fun_pow _ hd.differentiableAt, hd.fderiv]
  simp only [smul_apply, ContinuousLinearMap.proj_apply,
    Pi.mul_apply, nsmul_eq_mul, smul_eq_mul]
  rw [← pow_sub_one_mul hN.ne' (x i)]
  ring

/-- The complex total derivative is differentiable everywhere on the open torus. -/
theorem differentiableAt_fderiv_potential (N : ℕ) (κ : ℂ) (hx : ∀ i, x i ≠ 0) :
    DifferentiableAt ℂ (fderiv ℂ (potential N κ)) x := by
  have hp : (∏ i, x i ^ N) ≠ 0 := Finset.prod_ne_zero_iff.mpr fun i _ => pow_ne_zero N (hx i)
  have hc : ContDiffAt ℂ 2 (potential N κ) x := by
    unfold potential
    fun_prop
  exact (hc.fderiv_right (m := 1) le_rfl).differentiableAt one_ne_zero

private theorem hessian_apply_mul (hN : 0 < N) (hx : ∀ i, x i ≠ 0)
    (hcrit : fderiv ℂ (potential N κ) x = 0) (h k : Fin 4 → ℂ) :
    fderiv ℂ (fderiv ℂ (potential N κ)) x (x * h) (x * k) =
      (N : ℂ) * ∑ i, (N : ℂ) * x i ^ N * h i * (k i + ∑ j, k j) := by
  have hd := differentiableAt_fderiv_potential N κ hx
  have he : (fun y => fderiv ℂ (potential N κ) y (y * k)) =ᶠ[𝓝 x]
      (fun y => (N : ℂ) * ((∑ i, y i ^ N * (k i + ∑ j, k j)) - potential N κ y * ∑ j, k j)) := by
    have hn : ∀ᶠ y in 𝓝 x, ∀ i, y i ≠ 0 :=
      eventually_all.mpr fun i => (continuous_apply i).continuousAt.eventually_ne (hx i)
    exact hn.mono fun _ hy => fderiv_potential_mul hN κ hy k
  have hm : DifferentiableAt ℂ (fun y : Fin 4 → ℂ => y * k) x := by fun_prop
  have hf := differentiableAt_potential N κ hx
  have heq := he.fderiv_eq (𝕜 := ℂ)
  rw [fderiv_clm_apply hd hm, fderiv_const_mul (by fun_prop),
    fderiv_fun_sub (by fun_prop) (hf.mul_const _), fderiv_mul_const hf, hcrit] at heq
  simpa [fderiv_weighted_sum hN x h (fun i => k i + ∑ j, k j)] using
    DFunLike.congr_fun heq (x * h)

/-- In the affine coordinates `zᵢ(1 + xᵢ)`, the ambient complex Hessian at
a critical point has matrix `(c / 5) N² (I + J)`, with `J` all ones. -/
theorem hessian_potential_normalized (hN : 0 < N) (hz : CriticalOnLevel N κ c z)
    (h k : Fin 4 → ℂ) :
    fderiv ℂ (fderiv ℂ (potential N κ)) (fun i => z i)
      (fun i => (z i : ℂ) * h i) (fun i => (z i : ℂ) * k i) =
      c / 5 * (N : ℂ) ^ 2 * ((∑ i, h i * k i) + (∑ i, h i) * ∑ j, k j) := by
  have hc := ((criticalOnLevel_iff_fderiv N κ c z).mp hz).2
  have hs := ((criticalOnLevel_iff hN κ c z).mp hz).2
  refine (hessian_apply_mul hN (fun i => (z i).ne_zero) hc h k).trans ?_
  simp only [hs, mul_add, mul_assoc, Finset.sum_add_distrib, ← Finset.mul_sum, ← Finset.sum_mul]
  ring

/-- The ambient Hessian has trivial kernel at every critical point on the torus. -/
theorem hessian_potential_eq_zero_iff (hN : 0 < N) (hz : CriticalOnLevel N κ c z)
    (v : Fin 4 → ℂ) :
    fderiv ℂ (fderiv ℂ (potential N κ)) (fun i => z i) v = 0 ↔ v = 0 := by
  refine ⟨fun hv => ?_, fun he => by rw [he, map_zero]⟩
  have hs : c / 5 ≠ 0 := by
    rw [← ((criticalOnLevel_iff hN κ c z).mp hz).2 0]
    exact pow_ne_zero N (z 0).ne_zero
  have ha := mul_ne_zero hs (pow_ne_zero 2 (Nat.cast_ne_zero.mpr hN.ne' : (N : ℂ) ≠ 0))
  let h := fun i => v i / (z i : ℂ)
  have hvh : (fun i => (z i : ℂ) * h i) = v :=
    funext fun i => mul_div_cancel₀ _ (z i).ne_zero
  have he (i : Fin 4) : h i + ∑ j, h j = 0 := by
    have hi := hessian_potential_normalized hN hz h (Pi.single i 1)
    rw [hvh, hv] at hi
    simpa [Pi.single_apply, ha] using hi.symm
  have hsum : (∑ i, h i) = 0 := by
    have heq := Finset.sum_congr (s₁ := Finset.univ) rfl (fun i _ => he i)
    simp only [Finset.sum_add_distrib, Finset.sum_const, Finset.card_univ, Fintype.card_fin,
      nsmul_eq_mul] at heq
    linear_combination heq / 5
  rw [← hvh]
  funext i
  simp [show h i = 0 by simpa [hsum] using he i]

end ExceptionalFiber
