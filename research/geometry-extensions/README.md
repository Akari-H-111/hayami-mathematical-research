# Geometry extensions, 12 December 2026

These working results extend three published companions. The original papers,
software archives and their theorem inventories retain their release dates.

## Ruled surface

[The shorter proof](Ruled.md) recovers the double pairs from two divided
differences. It gives the transverse crossings and analytic Whitney charts.
[ClosedFibers](../../companions/lean/ruled-surface-v5/RuledV5/ClosedFibers.lean)
uses the older normalization instead. Its main theorem is `closed_fiber_iff`.
The relation consists of the diagonal, the seam and the two reflected
families. The coalescent labels have singleton fibers.

[DoubleRegularity](../../companions/lean/ruled-surface-v5/RuledV5/DoubleRegularity.lean)
proves that the image parameter is recovered from the first coordinate.
[DoubleArc](../../companions/lean/ruled-surface-v5/RuledV5/DoubleArc.lean)
uses the signed parameter $s$ with $v=\sqrt5-2-s^2$.
[ArcAtlas](../../companions/lean/ruled-surface-v5/RuledV5/ArcAtlas.lean)
identifies the compact embedded arcs with the closures of the double
loci. It proves that the two velocity components cannot both vanish.
At the angular edge the completed coordinate has nonzero derivative.
At the center, the first image coordinate has zero derivative and positive
second derivative.
The proof of the full two-dimensional analytic normal form is written.

## Stokes

[The quintic proof](Quintic.md) computes the extended smooth tangent quotient
and constructs the parameter-dependent equivalences. The directions $y,y^3$
give a minimal two-parameter unfolding. Keeping the even part fixed and
allowing only perturbations $y^5H(x,y^2)$ gives zero parameters at $H=1$.
The earlier infinite-dimensional obstruction at $H=0$ remains in force.

[Odd powers](OddPowers.md) gives a second proof for $m=2k+1$ with $k\ge 2$.
The minimum is $k$ in the full category and $k-2$ in the restricted one.
Both proofs use smooth division with parameters.
[OddVersality](../../companions/lean/stokes-caustic-v5/StokesV5/OddVersality.lean)
checks derivative, trace and polynomial identities for the quintic case.
Smooth division and integration of the vector fields remain written steps.

## Bicomplex

[Operator coverage](Operators.md) gives the hypotheses of the Hilbert-space
results and lists the remaining analysis. It also links to the explicit
quadrature lift and the smooth bump construction.
[Local geometry and spectrum](Whitney.md) derives the sharp logarithmic
orders for the metric and radii of a full Whitney germ, the leading Weyl
term for the fixed-boundary extensions, and smooth cutoffs of vanishing
energy. These are written proofs. The Weyl argument uses the paper's
arclength and counting results and the regular Dirichlet Weyl law.

## Audit inventory

| Project | Earlier entries | New theorems | Existing lemmas added to the audit | Total |
| --- | ---: | ---: | ---: | ---: |
| Ruled | 246 | 62 | 3 | 311 |
| Stokes | 268 | 10 | 0 | 278 |
| Bicomplex | 105 | 27 | 0 | 132 |

All three projects now require a matching status check and axiom audit for
every listed name. The three Ruled lemmas already had proofs in
`DoubleFamily.lean`. The new arc proofs reuse them across modules.

## Replay

From the repository root, use Python with SymPy and the pinned Lean 4.33.1
environments. The Lean projects depend on their siblings in the order below.

```sh
python3 -B research/geometry-extensions/verify.py
python3 -B companions/lean/stokes-caustic-v5/verify_lean.py
python3 -B companions/lean/ruled-surface-v5/verify_lean.py
python3 -B companions/lean/bicomplex-signal-manifolds/verify_lean.py
python3 -B verification/verify_navigation.py
```

The first command checks rational identities and a finite sample of odd
weighted jets. The three Lean verifiers check the builds, theorem inventories,
proof holes and axiom dependencies. The navigation check covers the registered
guides and protected source files.
