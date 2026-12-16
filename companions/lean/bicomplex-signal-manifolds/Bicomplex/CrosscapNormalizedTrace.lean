import Bicomplex.CrosscapHessian
import Bicomplex.CrosscapMetricComparison

/-!
# Normalized trace near a zero minimum

In the notation of Hasegawa et al., arXiv:1409.0281, Definition 2.5 and
Proposition 2.7, an adjusted chart at an admissible rank-one point has
F(0) = G(0) = 0. Here the coefficients are scalar functions. Taylor's
estimate gives the quadratic bound on G needed to control the trace of
the matrix with entries E, F/R, G/R² for R² = x² + y².
-/

namespace Bicomplex

open Filter
open scoped Topology

variable {E F G : ℝ × ℝ → ℝ} {D : ℝ × ℝ → (ℝ × ℝ) →L[ℝ] ℝ}
  {H : (ℝ × ℝ) →L[ℝ] (ℝ × ℝ) →L[ℝ] ℝ}

/-- The Taylor remainder at a zero minimum and the bilinear operator norm
control G, including when its Hessian is singular. -/
theorem crosscap_quadratic_upper (h0 : G 0 = 0) (hmin : IsLocalMin G 0)
    (hG : ∀ᶠ u in 𝓝 0, HasFDerivAt G (D u) u) (hH : HasFDerivAt D H 0) :
    ∀ᶠ z in 𝓝 0, |G z| ≤ (1 + ‖H‖ / 2) * (z.1 ^ 2 + z.2 ^ 2) := by
  have hm : ∀ᶠ z in 𝓝 0, G 0 ≤ G z := hmin
  filter_upwards [hm, crosscap_half_hessian_remainder hmin hG hH zero_lt_one] with z hz hr
  rw [h0, sub_zero] at hr
  rw [h0] at hz
  have hb : H z z ≤ ‖H‖ * ‖z‖ * ‖z‖ :=
    (le_abs_self _).trans (by simpa only [Real.norm_eq_abs] using H.le_opNorm₂ z z)
  rw [abs_of_nonneg hz]
  calc
    G z ≤ (1 + ‖H‖ / 2) * ‖z‖ ^ 2 := by linarith only [(abs_le.mp hr).2, hb]
    _ ≤ _ := mul_le_mul_of_nonneg_left (crosscap_prod_norm_sq_le z) (by positivity)

/-- The upper bound for the normalized trace is independent of z. -/
theorem crosscap_normalized_trace_upper (hE : ContinuousAt E 0)
    (h0 : G 0 = 0) (hmin : IsLocalMin G 0)
    (hG : ∀ᶠ u in 𝓝 0, HasFDerivAt G (D u) u) (hH : HasFDerivAt D H 0) :
    ∀ᶠ z in 𝓝[≠] (0 : ℝ × ℝ), E z + G z / (z.1 ^ 2 + z.2 ^ 2) ≤
      |E 0| + 1 + (1 + ‖H‖ / 2) := by
  have he := hE.tendsto.eventually_le_const
    ((le_abs_self (E 0)).trans_lt (lt_add_one _))
  have hg := crosscap_quadratic_upper h0 hmin hG hH
  filter_upwards [(he.and hg).filter_mono nhdsWithin_le_nhds, self_mem_nhdsWithin]
    with z hz hn
  have hs := (sq_pos_of_pos (norm_pos_iff.mpr hn)).trans_le (crosscap_prod_norm_sq_le z)
  exact add_le_add hz.1 ((div_le_iff₀ hs).mpr ((le_abs_self _).trans hz.2))

/-- The determinant and trace estimates hold together. They give energy and
mass comparisons for every pair of scalar arguments at each punctured point. -/
theorem crosscap_eventually_normalized_density_bounds
    {Dδ : ℝ × ℝ → (ℝ × ℝ) →L[ℝ] ℝ} {Hδ : (ℝ × ℝ) →L[ℝ] (ℝ × ℝ) →L[ℝ] ℝ}
    {a b c : ℝ} (hE : ContinuousAt E 0) (hF : F 0 = 0)
    (h0 : G 0 = 0) (hmin : IsLocalMin G 0)
    (hG : ∀ᶠ u in 𝓝 0, HasFDerivAt G (D u) u) (hH : HasFDerivAt D H 0)
    (hδmin : IsLocalMin (fun z => E z * G z - F z ^ 2) 0)
    (hδ : ∀ᶠ u in 𝓝 0, HasFDerivAt (fun z => E z * G z - F z ^ 2) (Dδ u) u)
    (hHδ : HasFDerivAt Dδ Hδ 0)
    (hq : ∀ x y, Hδ (x, y) (x, y) = a * x ^ 2 + 2 * b * x * y + c * y ^ 2)
    (hne : a * c - b ^ 2 ≠ 0) :
    let d := (a * c - b ^ 2) / (4 * (a + c))
    let T := |E 0| + 1 + (1 + ‖H‖ / 2)
    ∀ᶠ z in 𝓝[≠] (0 : ℝ × ℝ),
      let s := z.1 ^ 2 + z.2 ^ 2
      let R := Real.sqrt s
      let B := F z / R
      let C := G z / s
      let m := Real.sqrt (E z * C - B ^ 2)
      0 < d ∧ 0 < T ∧ 0 < E z ∧ d ≤ E z * C - B ^ 2 ∧ E z + C ≤ T ∧
      (Real.sqrt d * R ≤ m * R ∧ m * R ≤ T / 2 * R) ∧
      ∀ u v : ℝ,
        let q := (C * u ^ 2 - 2 * B * u * v + E z * v ^ 2) / m
        Real.sqrt d / T * (u ^ 2 + v ^ 2) * R ≤ q * R ∧
          q * R ≤ T / Real.sqrt d * (u ^ 2 + v ^ 2) * R := by
  intro d T
  have hl := crosscap_hessian_eventually_lower (by simp [h0, hF]) hδmin hδ hHδ hq hne
  have hm : ∀ᶠ z in 𝓝 0, G 0 ≤ G z := hmin
  filter_upwards [hl, crosscap_normalized_trace_upper hE h0 hmin hG hH,
    hm.filter_mono nhdsWithin_le_nhds, self_mem_nhdsWithin] with z hd ht hg hn
  intro s R B C m
  have hs : 0 < s := (sq_pos_of_pos (norm_pos_iff.mpr hn)).trans_le (crosscap_prod_norm_sq_le z)
  have hdet : d ≤ E z * C - B ^ 2 := by
    unfold C B R
    rw [div_pow, Real.sq_sqrt hs.le, ← mul_div_assoc, ← sub_div]
    exact hd.2
  rw [h0] at hg
  have he : 0 < E z := pos_of_mul_pos_left
    ((sq_nonneg B).trans_lt (sub_pos.mp (hd.1.trans_le hdet))) (div_nonneg hg hs.le)
  have h := crosscap_normalized_density_bounds he hd.1 hdet ht (Real.sqrt_nonneg s)
  exact ⟨hd.1, by unfold T; positivity, he, hdet, ht, (h 0 0).2, fun u v => (h u v).1⟩

end Bicomplex
