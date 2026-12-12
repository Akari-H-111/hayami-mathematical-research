import StokesV5

#check StokesV5.exceptional_hasFoldOfFoldNormalFormAt
#check StokesV5.exceptional_equivariant_charts
#check StokesV5.exceptionalNormalSource_equivariant
#check StokesV5.quotient_hasWhitneyNormalFormAt
#check StokesV5.observationMap_hasExplicitFDerivAt
#check StokesV5.observationJacobian_factorization
#check StokesV5.symmetry_isPlaneWhitneyFoldCriterionAt
#check StokesV5.rationalBranch_isPlaneWhitneyFoldCriterionAt
#check StokesV5.exceptional_not_isPlaneWhitneyFoldCriterionAt
#check StokesV5.symmetry_hasWhitneyNormalFormAt
#check StokesV5.rationalBranch_hasWhitneyNormalFormAt
#check StokesV5.physical_critical_point_normalForm
#check StokesV5.discriminant_contact_cubic_error
#check StokesV5.radialImage_third_boundary_max
#check StokesV5.radialCurve_hasDerivAt_zero
#check StokesV5.exceptional_not_hasWhitneyNormalFormAt
#check StokesV5.full_physical_discriminant
#check StokesV5.exceptional_ordinary_four_jet
#check StokesV5.exceptional_four_jet_rescaling
#check StokesV5.sturm_variations_q17
#check StokesV5.chiralityPolynomial_irreducible_rational
#check StokesV5.auxiliaryThird_boundary_max
#check StokesV5.exists_unique_skeleton_intersection

/-!
# Formalization status

All declarations imported by this module are proved without `sorry`.  Besides
the exact rational polynomial algebra, it formalizes real root barriers using
positive Bernstein expansions: the isolating interval contains exactly one
zero of `pBR`, while `R7`, `B`, and `Q17` have the required fixed signs.
It also formalizes the explicit observation derivative, its Jacobian
factorization, and the plane-to-plane Whitney-fold Jacobian criterion on both
ordinary branches.  The working extension constructs smooth two-sided local
source and target charts conjugating both branches to `(x, y^2)`, classifies
physical critical points away from the exceptional intersection, and proves
the discriminant's cubic contact error and the actual radial image's endpoints,
regular initial derivative, and strict third-coordinate monotonicity.
It also formalizes the displayed Taylor/Big-O remainders, exceptional ordinary
four-jet and rescaling, auxiliary-curve maximum and irreducible quintic,
fixed Sturm variation data, and exact rational numerical enclosures.
The 2026-10-16 extension constructs actual smooth two-sided charts for the
full exceptional germ and an equivariant source chart, and proves the quotient
map has an ordinary Whitney normal form at (1,0). Analyticity, perturbation
persistence, non-finite determinacy and the external classification labels are
written/external results, not Lean theorems. Versal unfolding remains open;
a general Sturm theorem and physical interpretations are not formalized.
The published criterion-level v0.03 archive is unchanged.
-/

namespace StokesV5

example : HasFoldOfFoldNormalFormAt observationMap (0, 0) :=
  exceptional_hasFoldOfFoldNormalFormAt

example : HasWhitneyNormalFormAt quotientObservationMap (1, 0) :=
  quotient_hasWhitneyNormalFormAt

example (c : ℚ) : pB c = nFold c - B c := pB_eq_nFold_sub_B c

example (c : ℚ) : (2 - c) ^ 2 + c * (2 - c) = 2 * (2 - c) :=
  radial_endpoint_norm_identity c

example : ∃! c : ℝ, (613 : ℝ) / 1000 ≤ c ∧ c ≤ (614 : ℝ) / 1000 ∧ pBR c = 0 :=
  exists_unique_pBR_zero_in_isolating_interval

example {u : ℝ} (hu : 0 < u) :
    IsPlaneWhitneyFoldCriterionAt observationMap (0, u) :=
  symmetry_isPlaneWhitneyFoldCriterionAt hu

example {u : ℝ} (hu : 0 < u) :
    HasWhitneyNormalFormAt observationMap (0, u) :=
  symmetry_hasWhitneyNormalFormAt hu

example {t u : ℝ} (ht : t ∈ Set.Ioo (-(Real.pi / 2)) (Real.pi / 2))
    (hu0 : 0 ≤ u) (hu1 : u ≤ 1) (hJ : mapJacobian observationMap (t, u) = 0) :
    (t, u) = (0, 0) ∨ HasWhitneyNormalFormAt observationMap (t, u) :=
  physical_critical_point_normalForm ht hu0 hu1 hJ

end StokesV5
#check StokesV5.oddSecond_hasDerivAt_y
#check StokesV5.oddSecond_hasDerivAt_x
#check StokesV5.oddCritical_base_derivative
#check StokesV5.oddCritical_base_value
#check StokesV5.oddCritical_trace_generators
#check StokesV5.oddCritical_perturbed_value
#check StokesV5.oddCritical_ratio_identity
#check StokesV5.oddPower_pivot
#check StokesV5.oddCritical_target_trace_factor
#check StokesV5.oddCritical_trace_jet
#check StokesV5.oddCritical_restricted_trace_jet
#check StokesV5.planeCLM_apply
#check StokesV5.linearJacobian_comp
#check StokesV5.smoothChart_jacobian_ne_zero
#check StokesV5.mapJacobian_contDiffAt
#check StokesV5.smooth_eventually_differentiable
#check StokesV5.mapJacobian_comp
#check StokesV5.mapJacobian_square_comp
#check StokesV5.AB_delta_identities
#check StokesV5.AR_hasDerivAt
#check StokesV5.AR_pos_on_open_unit
#check StokesV5.AR_t_bigO_sq
#check StokesV5.AR_t_expansion
#check StokesV5.BR_hasDerivAt
#check StokesV5.BR_neg_on_physical
#check StokesV5.BR_t_expansion
#check StokesV5.B_at_cLo_ne_zero
#check StokesV5.B_at_one_ne_zero
#check StokesV5.B_mul_uFold
#check StokesV5.auxiliaryChirality_hasDerivAt
#check StokesV5.auxiliaryChirality_strictAntiOn
#check StokesV5.auxiliaryD_pos
#check StokesV5.auxiliaryImage_third
#check StokesV5.auxiliaryImage_third_squared
#check StokesV5.auxiliaryMaximum_outside_physical
#check StokesV5.auxiliaryMaximum_spec
#check StokesV5.auxiliaryRadiusSquared_identity
#check StokesV5.auxiliaryThirdSquared_hasDerivAt
#check StokesV5.auxiliaryThirdSquared_strictAnti_after
#check StokesV5.auxiliaryThirdSquared_strictMono_before
#check StokesV5.auxiliary_endpoint
#check StokesV5.boundary_q_decimal_bounds
#check StokesV5.certificatePB_eval
#check StokesV5.certificateQ17_eval
#check StokesV5.certificateR7_eval
#check StokesV5.chiralityPolynomial_irreducible_mod13
#check StokesV5.chiralityPolynomial_monic
#check StokesV5.componentZero_not_rational_branch
#check StokesV5.component_zero_iff
#check StokesV5.coordinate_x_bigO
#check StokesV5.coordinate_y_bigO
#check StokesV5.cos_qChart_bigO_sq
#check StokesV5.cos_taylor_quartic
#check StokesV5.cos_tendsto_one
#check StokesV5.critical_branches_transverse_at_zero
#check StokesV5.curveRadius_at_zero
#check StokesV5.curveRadius_continuousAt_zero
#check StokesV5.curveRadius_eq_radialRadius
#check StokesV5.curveRadius_t_expansion
#check StokesV5.delta_bigO_sq
#check StokesV5.delta_half_angle
#check StokesV5.discriminantE_deriv_neg
#check StokesV5.discriminantE_hasDerivAt
#check StokesV5.discriminantE_strictAntiOn_physical
#check StokesV5.discriminant_coefficients_at_one
#check StokesV5.discriminant_endpoint_M_decimal_bounds
#check StokesV5.discriminant_endpoint_N_decimal_bounds
#check StokesV5.discriminant_hasDerivAt_one
#check StokesV5.discriminant_quadratic_contact
#check StokesV5.exceptionalInverseU_bigO
#check StokesV5.exceptionalInverse_contDiffAt_zero
#check StokesV5.exceptionalJetError_affine_x
#check StokesV5.exceptionalJetSlope_bigO
#check StokesV5.exceptionalSource_isSmoothChart
#check StokesV5.exceptional_coordinate_identity
#check StokesV5.exceptional_coordinate_jet
#check StokesV5.exceptional_inverse_left
#check StokesV5.exceptional_inverse_right
#check StokesV5.exceptional_jacobian_expansion
#check StokesV5.exceptional_kernel_transversality_fails
#check StokesV5.exceptional_weighted_expansions
#check StokesV5.exists_unique_auxiliary_chirality
#check StokesV5.exists_unique_pBR_zero_in_isolating_interval
#check StokesV5.factorizedJacobianAtU_hasDerivAt
#check StokesV5.factorizedJacobianMap_hasFDerivAt_onFold
#check StokesV5.fderiv_observationJacobian_kernelVector
#check StokesV5.foldFactor_hasFDerivAt
#check StokesV5.foldM_contDiffAt
#check StokesV5.foldM_delta_expansion
#check StokesV5.foldM_exact_contact
#check StokesV5.foldM_exact_delta
#check StokesV5.foldM_hasDerivAt_one
#check StokesV5.foldM_qC_expression
#check StokesV5.foldM_reduced
#check StokesV5.foldNDerivative_pos
#check StokesV5.foldN_contDiffAt
#check StokesV5.foldN_delta_expansion
#check StokesV5.foldN_exact_contact
#check StokesV5.foldN_exact_delta
#check StokesV5.foldN_hasDerivAt
#check StokesV5.foldRemainder_contDiffAt_diagonal
#check StokesV5.foldRemainder_diagonal
#check StokesV5.foldRemainder_diagonal_neg
#check StokesV5.gauss_translation_invariant
#check StokesV5.inverseQCube_continuousAt_zero
#check StokesV5.inverseQCube_expansion
#check StokesV5.inverse_curveRadius_t_expansion
#check StokesV5.jacobianConstant_expansion
#check StokesV5.jacobianPrefactor_differentiableAt
#check StokesV5.jacobianRaw_reduce
#check StokesV5.jacobianSlope_expansion
#check StokesV5.jetScalingSource_isSmoothChart
#check StokesV5.jetScalingTarget_isSmoothChart
#check StokesV5.kernelJacobianDerivative_uFoldR
#check StokesV5.kernelVector_ne_zero_of_cos_lt
#check StokesV5.linearJacobian_observationDerivative
#check StokesV5.mapJacobian_observationMap
#check StokesV5.mapJacobian_observationMap_eventuallyEq
#check StokesV5.mapJacobian_observationMap_hasFDerivAt_symmetry
#check StokesV5.near_one_chart
#check StokesV5.numerator_exact_quadratic
#check StokesV5.observationDerivative_kernelVector
#check StokesV5.observationDerivative_kernel_exact
#check StokesV5.observationDerivative_nonzero_of_cos_lt
#check StokesV5.observationDerivative_symmetry_apply
#check StokesV5.observationDerivative_symmetry_kernel
#check StokesV5.observationDerivative_symmetry_nonzero
#check StokesV5.observationJacobian_hasFDerivAt_onFold
#check StokesV5.observationJacobian_symmetry_hasDerivAt
#check StokesV5.observationJacobian_zero_of_foldEquation
#check StokesV5.observationM_contDiffAt
#check StokesV5.observationM_hasFDerivAt
#check StokesV5.observationM_phase_form
#check StokesV5.observationM_reduced
#check StokesV5.observationMap_critical_iff
#check StokesV5.observationMap_differentiableAt
#check StokesV5.observationMap_even
#check StokesV5.observationMap_fderiv_eq
#check StokesV5.observationMap_hasFDerivAt
#check StokesV5.observationMap_rational_branch
#check StokesV5.observationMap_symmetry
#check StokesV5.observationN_hasFDerivAt
#check StokesV5.observationN_second_deriv_symmetry
#check StokesV5.observationN_slice_hasDerivAt
#check StokesV5.observationNumerator_hasFDerivAt
#check StokesV5.observation_weighted_jets
#check StokesV5.ordinary_coordinates_bigO
#check StokesV5.ordinary_physical_rational_normalForm
#check StokesV5.pBR_deriv
#check StokesV5.pBR_deriv_pos_on_unit
#check StokesV5.pBR_eq_neg_AR_sub_BR
#check StokesV5.pBR_nonneg_iff_boundary_le
#check StokesV5.pBR_strictMonoOn_unit
#check StokesV5.pB_at_cHi_pos
#check StokesV5.pB_at_cLo_neg
#check StokesV5.pB_eq_nFold_sub_B
#check StokesV5.pB_zero_at_boundary_iff
#check StokesV5.phaseCoeff_contDiffAt_one
#check StokesV5.phaseCoeff_t_expansion
#check StokesV5.physicalBoundary_decimal_bounds
#check StokesV5.physicalBoundary_mem_unit
#check StokesV5.physicalBoundary_spec
#check StokesV5.physicalBoundary_unique_on_unit
#check StokesV5.physical_critical_locus_iff
#check StokesV5.physical_foldEquation_iff
#check StokesV5.pow_bigO_zero
#check StokesV5.q17R_pos_on_three_fifths
#check StokesV5.qC_contDiffAt
#check StokesV5.qC_delta_expansion
#check StokesV5.qC_exact_fourth
#check StokesV5.qC_exact_quadratic
#check StokesV5.qC_exact_second
#check StokesV5.qChart_comp_hasFDerivAt
#check StokesV5.qChart_ne_zero
#check StokesV5.qChart_pos
#check StokesV5.qChart_sq
#check StokesV5.qChart_t_expansion
#check StokesV5.r7R_neg_on_unit
#check StokesV5.radialCurve_first_expansion
#check StokesV5.radialCurve_second_expansion
#check StokesV5.radialCurve_third
#check StokesV5.radialCurve_third_boundary_max
#check StokesV5.radialCurve_third_expansion
#check StokesV5.radialImage_at_boundary
#check StokesV5.radialImage_at_one
#check StokesV5.radialImage_mirror
#check StokesV5.radialImage_third
#check StokesV5.radialImage_third_sq
#check StokesV5.radialImage_third_strictAntiOn
#check StokesV5.radialImage_unit
#check StokesV5.radialNPoly_eval
#check StokesV5.radialQPoly_eval
#check StokesV5.radialRPoly_pos
#check StokesV5.radialRPoly_sum_squares
#check StokesV5.radialRadiusSquared_continuousAt_one
#check StokesV5.radialRadiusSquared_delta_expansion
#check StokesV5.radialRadiusSquared_eq
#check StokesV5.radialRadiusSquared_exact_delta
#check StokesV5.radialRadiusSquared_pos
#check StokesV5.radialRadius_delta_expansion
#check StokesV5.radialThirdSquared_at_boundary
#check StokesV5.radialThirdSquared_at_one
#check StokesV5.radialThirdSquared_hasDerivAt
#check StokesV5.radialThirdSquared_nonneg
#check StokesV5.radialThirdSquared_strictAntiOn
#check StokesV5.radialThird_boundary_max
#check StokesV5.radialThird_deriv_neg
#check StokesV5.radialThird_no_interior_critical
#check StokesV5.radialThird_strictAntiOn
#check StokesV5.radial_derivative_certificate
#check StokesV5.radial_endpoint_norm_identity
#check StokesV5.radial_normalization_expansion
#check StokesV5.radial_translation_changes_map
#check StokesV5.rationalBranch_kernel_and_nonzero
#check StokesV5.rationalBranch_kernel_transverse
#check StokesV5.rationalCriticalGraph_hasDerivAt_zero
#check StokesV5.rational_discriminant_at_boundary
#check StokesV5.reduced_exact_fold_factor
#check StokesV5.reduced_linear_critical
#check StokesV5.rowCLM_apply
#check StokesV5.sin_bigO_id
#check StokesV5.sin_taylor_cubic
#check StokesV5.skeletonEPoly_eval
#check StokesV5.skeleton_fold_intersection_iff
#check StokesV5.smoothChart_of_rows
#check StokesV5.spherical_endpoint_decimal_bounds
#check StokesV5.sturm_variations_pB
#check StokesV5.sturm_variations_r7
#check StokesV5.surfaceFold_at_zero
#check StokesV5.surfaceFold_first_expansion
#check StokesV5.surfaceFold_hasDerivAt_zero
#check StokesV5.surfaceFold_is_ruledSurface
#check StokesV5.surfaceFold_second_expansion
#check StokesV5.surfaceFold_third_expansion
#check StokesV5.symmetryCriticalGraph_hasDerivAt_zero
#check StokesV5.symmetry_discriminant_image
#check StokesV5.symmetry_kernel_transverse
#check StokesV5.symmetry_normalForm_identity
#check StokesV5.symmetry_second_order_fold_determinant
#check StokesV5.uFoldR_at_boundary
#check StokesV5.uFoldR_at_one
#check StokesV5.uFoldR_foldEquation
#check StokesV5.uFoldR_mem_unit_iff
#check StokesV5.uFold_delta_expansion
#check StokesV5.uFold_exact_delta
#check StokesV5.uFold_is_jacobian_root
#check StokesV5.uFold_t_bigO_sq
#check StokesV5.uFold_t_expansion
#check StokesV5.weighted_fst_bigO
#check StokesV5.weighted_snd_bigO
#check StokesV5.observationMap_factors
#check StokesV5.exceptional_exact_fold_factor
#check StokesV5.exceptional_remainder_boundary_difference
#check StokesV5.exceptional_coefficients_at_one
#check StokesV5.exceptionalRemainder_contDiffAt
#check StokesV5.exceptionalRho_contDiffAt
