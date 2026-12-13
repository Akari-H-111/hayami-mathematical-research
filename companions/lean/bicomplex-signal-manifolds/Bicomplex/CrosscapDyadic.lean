import Bicomplex.CrosscapCutoff

namespace Bicomplex
noncomputable section
open MeasureTheory Real Filter
open scoped Topology

theorem crosscap_dyadic_energy_bound :
    ∃ C : ℝ, ∀ N : ℕ, 0 < N →
      (∫⁻ p, ENNReal.ofReal (crosscapRadialEnergy (smoothLogCutoff (((1:ℝ)/2)^N)) p)) ≤
          ENNReal.ofReal (C / N) := by
  obtain ⟨M,hM⟩ := crosscap_smooth_shell_energy_bound
  refine ⟨48*M^2/(log 2)^2, fun N hN => ?_⟩
  let a (k : ℕ) := ((1:ℝ)/2)^(N+k)
  let ε := ((1:ℝ)/2)^N
  have he : 0 < ε := by unfold ε; positivity
  have he1 : ε < 1 := pow_lt_one₀ (by norm_num) (by norm_num) hN.ne'
  rw [crosscap_radial_energy_eq_band he he1]
  have hlog : log (1/ε) = N * log 2 := by
    unfold ε
    rw [one_div, ← inv_pow, one_div, inv_inv, log_pow]
  have h0 : a 0 = ε := by simp [a, ε]
  have hend : a N = ε^2 := by simp [a, ε, pow_add, sq]
  have ha : Antitone a := fun _ _ h =>
    pow_le_pow_of_le_one (by norm_num) (by norm_num) (Nat.add_le_add_left h N)
  let shell (j k : ℕ) := {p | crosscapRadius p ∈ Set.Icc (a k) (a j)}
  let E := fun p => ENNReal.ofReal (crosscapRadialEnergy (smoothLogCutoff ε) p)
  let b := 48*M^2 / (N * log 2)^2
  have hb : 0 ≤ b := by unfold b; positivity
  have step (k : ℕ) (hk : k < N) :
      (∫⁻ p in shell k (k+1), E p) ≤ ENNReal.ofReal b := by
    have hlo : ε^2 ≤ a (k+1) := hend ▸ ha (show k+1 ≤ N from hk)
    have hhi : a k ≤ ε := (ha (Nat.zero_le k)).trans_eq h0
    refine (hM ε _ _ he he1 hlo (ha (Nat.le_succ k)) hhi).trans_eq ?_
    have hstep : a (k+1) = a k / 2 := by
      simp only [a, ← Nat.add_assoc, pow_succ, div_eq_mul_inv, one_mul]
    have hp : 0 < a k := by unfold a; positivity
    have hL : 0 < log 2 := log_pos (by norm_num)
    rw [hstep, hlog]
    congr 1
    unfold b
    field_simp
    ring
  have total (k : ℕ) (hk : 1 ≤ k) (hkN : k ≤ N) :
      (∫⁻ p in shell 0 k, E p) ≤ ENNReal.ofReal (k*b) := by
    induction k, hk using Nat.le_induction with
    | base => simpa using step 0 hN
    | succ k hk ih =>
      have cover : shell 0 (k+1) ⊆ shell 0 k ∪ shell k (k+1) := by
        intro p hp
        rcases le_total (a k) (crosscapRadius p) with hl | hu
        · exact .inl ⟨hl,hp.2⟩
        · exact .inr ⟨hp.1,hu⟩
      calc
        _ ≤ ∫⁻ p in shell 0 k ∪ shell k (k+1), E p := lintegral_mono_set cover
        _ ≤ _ := (lintegral_union_le E _ _).trans
          ((add_le_add (ih (Nat.le_of_succ_le hkN)) (step k hkN)).trans_eq (by
            rw [← ENNReal.ofReal_add (by positivity) hb, Nat.cast_succ, add_mul, one_mul]))
  have ht := total N hN le_rfl
  unfold shell at ht
  rw [hend, h0] at ht
  refine ht.trans_eq ?_
  congr 1
  unfold b
  have hL : 0 < log 2 := log_pos (by norm_num)
  field_simp

theorem crosscap_dyadic_energy_tendsto_zero :
    Tendsto (fun N : ℕ =>
      ∫⁻ p, ENNReal.ofReal (crosscapRadialEnergy (smoothLogCutoff (((1:ℝ)/2)^N)) p))
      atTop (𝓝 0) := by
  obtain ⟨C,hC⟩ := crosscap_dyadic_energy_bound
  have h := ENNReal.tendsto_ofReal (tendsto_const_div_atTop_nhds_zero_nat C)
  rw [ENNReal.ofReal_zero] at h
  exact tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds h
    (Eventually.of_forall fun _ => bot_le) ((eventually_gt_atTop 0).mono fun N hN => hC N hN)

end
end Bicomplex
