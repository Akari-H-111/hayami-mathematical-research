import InfoTop.ResponseCore
import InfoTop.ResponseCollapse
import InfoTop.ResponseIteration
import InfoTop.ResponseFunctor
import InfoTop.GreenFilling
import InfoTop.WedgeRow
import InfoTop.ReverseDivisibility
import InfoTop.ChebyshevNewton
import InfoTop.HigherDegreeCore
import InfoTop.CurvedLocus
import InfoTop.GaugeNoGo
import InfoTop.CoverFourier
import InfoTop.HeisenbergSpectrum

/-! Axiom audit: one `#print axioms` line for every public theorem of the companion. -/

-- ResponseCore
#print axioms InfoTop.seed_le_response
#print axioms InfoTop.response_invariant
#print axioms InfoTop.response_le
#print axioms InfoTop.response_of_intertwine

-- ResponseCollapse
#print axioms InfoTop.response_id
#print axioms InfoTop.response_full_seed
#print axioms InfoTop.response_of_fixed

-- ResponseIteration
#print axioms InfoTop.responseIter_zero
#print axioms InfoTop.responseIter_le_succ
#print axioms InfoTop.mark_mem_responseIter_succ
#print axioms InfoTop.responseIter_mono
#print axioms InfoTop.responseIter_le_response
#print axioms InfoTop.iSup_responseIter
#print axioms InfoTop.response_eq_of_stable
#print axioms InfoTop.responseIter_finrank_lt
#print axioms InfoTop.response_eq_responseIter_finrank

-- ResponseFunctor
#print axioms InfoTop.descend_comp_mkQ
#print axioms InfoTop.response_descend
#print axioms InfoTop.comap_response_descend
#print axioms InfoTop.response_descend_seed_indep
#print axioms InfoTop.isStrict_id
#print axioms InfoTop.isStrict_comp
#print axioms InfoTop.response_map_eq
#print axioms InfoTop.response_map_le
#print axioms InfoTop.responseMap_id
#print axioms InfoTop.responseMap_comp
#print axioms InfoTop.ex_preservesBoundary
#print axioms InfoTop.ex_e1_not_seed_mod_B
#print axioms InfoTop.ex_responseIter_zero_ne_top
#print axioms InfoTop.ex_responseIter_one_eq_top
#print axioms InfoTop.ex_strict_growth

-- GreenFilling
#print axioms InfoTop.star_dotProduct_self
#print axioms InfoTop.star_dotProduct_conjTranspose_mulVec
#print axioms InfoTop.greenFiller_fills
#print axioms InfoTop.greenFiller_sqNorm
#print axioms InfoTop.sqNorm_filler
#print axioms InfoTop.green_min_norm
#print axioms InfoTop.inv_diag_pos
#print axioms InfoTop.dirichletMin_apply_self
#print axioms InfoTop.mulVec_dirichletMin
#print axioms InfoTop.star_dotProduct_mulVec_dirichletMin
#print axioms InfoTop.dirichletMin_value
#print axioms InfoTop.dirichlet_lower_bound
#print axioms InfoTop.dirichlet_duality

-- WedgeRow
#print axioms InfoTop.normSq_exp_sub_one
#print axioms InfoTop.norm_sq_holonomy_sub_one
#print axioms InfoTop.bSq_eq_sum_cos
#print axioms InfoTop.bSq_eq_chebyshev
#print axioms InfoTop.row_filling
#print axioms InfoTop.wedge_filling
#print axioms InfoTop.bSq_signed_perm
#print axioms InfoTop.bSq_add_int

-- ReverseDivisibility
#print axioms InfoTop.geomS_mul_sub_one
#print axioms InfoTop.geomS_mul_geomS_pow
#print axioms InfoTop.norm_geomS_le
#print axioms InfoTop.holonomy_pow
#print axioms InfoTop.norm_holonomy
#print axioms InfoTop.wedgeBoundary_arithMap
#print axioms InfoTop.arithMap_comp
#print axioms InfoTop.arithMap_one
#print axioms InfoTop.norm_arithMap_apply_le
#print axioms InfoTop.arithMap_nonexpansive

-- ChebyshevNewton
#print axioms InfoTop.aeval_psum
#print axioms InfoTop.esymm_eq_of_psum_eq
#print axioms InfoTop.multiset_eq_of_psum_eq
#print axioms InfoTop.sum_eval_eq_of_chebyshev
#print axioms InfoTop.multiset_eq_of_chebyshev_sums
#print axioms InfoTop.cos_multiset_eq_of_bSq
#print axioms InfoTop.bSq_eq_of_cos_multiset_eq
#print axioms InfoTop.bSq_all_of_first_d

-- HigherDegreeCore
#print axioms InfoTop.homotopy_filler_boundary
#print axioms InfoTop.homotopy_filler_norm_le
#print axioms InfoTop.fillsWith_of_homotopy
#print axioms InfoTop.koszul_anticommutator
#print axioms InfoTop.conjPairing_self
#print axioms InfoTop.koszul_torus
#print axioms InfoTop.heisGram_trace
#print axioms InfoTop.heisGram_minor_sum
#print axioms InfoTop.heisD2_det
#print axioms InfoTop.heisGram_det
#print axioms InfoTop.charDet_fin_three
#print axioms InfoTop.heisGram_charDet
#print axioms InfoTop.lam_sum
#print axioms InfoTop.lam_prod
#print axioms InfoTop.lamPlus_pos
#print axioms InfoTop.lamMinus_eq
#print axioms InfoTop.heisGram_charDet_eq_zero_iff
#print axioms InfoTop.heisS2_le_eight
#print axioms InfoTop.lamMinus_bounds

-- CurvedLocus
#print axioms InfoTop.curve_slice
#print axioms InfoTop.G_sub_H
#print axioms InfoTop.golden_zero
#print axioms InfoTop.sixth_quarter_zero
#print axioms InfoTop.order_three_zero
#print axioms InfoTop.curvature_bracket_pos
#print axioms InfoTop.curved_slice_witness_bound
#print axioms InfoTop.bulge_row_norm_sq
#print axioms InfoTop.bulge_comparison

-- GaugeNoGo
#print axioms InfoTop.norm_one_sub_conj
#print axioms InfoTop.heis_D1_mul_D2
#print axioms InfoTop.torus_D1_mul_D2
#print axioms InfoTop.exists_phase_conj
#print axioms InfoTop.diagonal_mem_unitaryGroup
#print axioms InfoTop.one_face_torus_diag_collapse
#print axioms InfoTop.fillsWith_of_isometric_intertwine
#print axioms InfoTop.norm_euclConj
#print axioms InfoTop.euclConj_euclConj
#print axioms InfoTop.matCLM_map_conj
#print axioms InfoTop.matCLM_map_conj_symm
#print axioms InfoTop.conj_matrix_gram_equiv
#print axioms InfoTop.heis_fillsWith_conj_iff
#print axioms InfoTop.torus_fillsWith_conj_iff

-- CoverFourier
#print axioms InfoTop.char_orthogonality
#print axioms InfoTop.zmodPi_char_orthogonality
#print axioms InfoTop.dft_translate
#print axioms InfoTop.dft_conv
#print axioms InfoTop.char_dual_orthogonality
#print axioms InfoTop.dft_parseval
#print axioms InfoTop.dft_norm_sq
#print axioms InfoTop.blockDiag_apply
#print axioms InfoTop.fillsWith_blockDiag_iff

-- HeisenbergSpectrum
#print axioms InfoTop.heisD2_eq_transpose
#print axioms InfoTop.heisGram_eq_map_conj
#print axioms InfoTop.heisPaperGram_charDet_eq_zero_iff
#print axioms InfoTop.lamMinus_pos
#print axioms InfoTop.lamMinus_lt_lamPlus
