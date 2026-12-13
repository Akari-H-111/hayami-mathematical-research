# Paper II operator extension

The statements refer to [Pseudo-Laplacians at Whitney Cross-Caps](../../papers/legacy-geometry/bicomplex-signal-manifolds/successor/Pseudo_Laplacians_Whitney_Cross_Caps.tex), Theorems 5.1 and 5.2 in the point-trace section, Theorem 6.3 on geometric boundary coordinates, and Proposition 8.1 on the free outer boundary. The source labels are `thm:trace`, `thm:triple`, `thm:boundary` and `prop:outer`.

See [OperatorExtension.lean](../../companions/lean/bicomplex-signal-manifolds/Bicomplex/OperatorExtension.lean).

## Hypotheses

- The reference operator has a normed domain `D` and a Hilbert space `H`. Inclusion, action and trace are continuous complex-linear maps. The inclusion is injective and the action is symmetric.
- The trace onto `K` is surjective. Its kernel is dense under inclusion into `H`. For the paper, `D` is the graph-norm domain of the Friedrichs operator, `H` is the metric `L²` space, and `K = ℂᵏ`.
- Every reference resolvent used in a statement supplies a bounded inverse between `H` and `D` for the indicated shift. The anchor is real. The Dirichlet kernel and buckling results use the inverse at zero.
- `pointTrace_defect_eq_range`, `pointTrace_adjoint_coordinates` and `pointTrace_buckling_eigenspace_eq_map` no longer assume finite-dimensional `K`. The resolvent criterion, compactness and buckling multiplicity still use finite-dimensional `K`. Compactness also assumes the reference resolvent is compact on `H`.

## Findings

| Status | Lean declarations | Statement |
| --- | --- | --- |
| PROVED-COND | `pointTrace_defect_eq_range`, `pointTrace_adjoint_coordinates`, `pointTrace_defect_finrank` | The Green map is the Hilbert adjoint of `τR_{z̄}`. Its range is the defect space. At a real anchor, the graph of the adjoint of the restricted operator has unique regular and Green coordinates. The defect dimension is `k` for `K = ℂᵏ`. |
| PROVED-COND | `pointTrace_extension_graph`, `pointTrace_green_identity`, `pointTrace_krein_resolvent`, `pointTrace_resolvent_exists_iff` | The boundary condition `τu = Θa` defines a partial operator on `H`. The Weyl map is `M_z = (z−η)τR_zG_η`. When the reference resolvent exists at `z` and `z̄`, the extension has a bounded shifted inverse exactly when `Θ−M_z` is invertible. The inverse is the reference resolvent plus `G_z(Θ−M_z)⁻¹τR_z`. |
| PROVED-COND | `pointTrace_resolvent_correction_range`, `pointTrace_resolvent_correction_finrank`, `pointTrace_krein_resolvent_compact` | When the shifted inverse exists, the correction has range `ran G_z`. Its rank is exactly `k` for the paper's surjective trace onto `ℂᵏ`. With a compact reference resolvent the extension resolvent is compact. |
| PROVED-COND | `pointTraceEigenspaceEquiv`, `pointTrace_eigenvalue_multiplicity` | At the same reference parameters, `G_z` identifies the boundary kernel `ker(Θ−M_z)` with the eigenspace. This gives geometric multiplicity, including coincident boundary modes. |
| PROVED-COND | `pointTrace_krein_von_neumann_graph`, `pointTrace_krein_kernel_eq_range`, `pointTrace_krein_kernel_multiplicity` | At anchor zero with `Θ=0`, the graph has the domain and action from the paper's Krein–von Neumann theorem. Its kernel is `ran G₀` and has dimension `k` for `K = ℂᵏ`. |
| PROVED-COND | `pointTrace_buckling_eigenspace_eq_map`, `pointTrace_buckling_multiplicity` | For the zero-anchor extension and any nonzero `λ`, the map `v ↦ λ⁻¹Fv` identifies the weak buckling solution space of the point restriction with the eigenspace. The parameter `λ` may belong to the reference spectrum. |

## Realization and capacity

[RealizationExtension.lean](../../companions/lean/bicomplex-signal-manifolds/Bicomplex/RealizationExtension.lean)
constructs the quadrature state for every physical label. It verifies both
component powers and the complete three-coordinate readout directly.

[SmoothCapacity.lean](../../companions/lean/bicomplex-signal-manifolds/Bicomplex/SmoothCapacity.lean)
constructs smooth bumps that equal one near zero and have compact support.
Their squared integrals tend to zero for finite Borel measures without an
atom at zero. The [dyadic construction](Whitney.md#smooth-source-cutoffs)
uses the adapted metric to control energy as well. That estimate is a
written proof.

## Residual gaps

- OPEN IN LEAN. Construct the Friedrichs operator for the Whitney metric and establish the compact embedding, point traces, trace surjectivity and density of the restricted domain.
- OPEN IN LEAN. Prove the Green asymptotic and construct the regular-part matrix `B_η`. In the paper's geometric boundary condition `b=Ca`, the Lean input is `Θ=C−B_η`. The formula then uses `Θ−M_z=C−B_η−M_z` and `τR_z=G_{z̄}^*`.
- OPEN IN LEAN. Prove the self-adjoint classification of all extensions, the Krein–von Neumann extremal characterization, and the counting bound. The zero-anchor results use the domain and action that the paper obtains from the abstract Krein–von Neumann theorem.
- OPEN IN LEAN. For the free outer boundary, formalize the reduced compact resolvent and the buckling correspondence on that domain. For the point-trace reference setting, the infinite-dimensional defect range, adjoint coordinates and buckling eigenspace are proved by `pointTrace_defect_eq_range`, `pointTrace_adjoint_coordinates` and `pointTrace_buckling_eigenspace_eq_map`. The checked buckling statements target the fixed-boundary point restriction.
