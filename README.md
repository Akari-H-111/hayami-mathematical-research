# Hayami Mathematical Research

Ten current papers in three research families (ten published Zenodo preprints), with sources,
computation, formalization and historical evidence kept distinct. By Akari
Hayami (Jian-Yu Huang).

**Read the papers:** [Inverse-Leibniz (3)](papers/inverse-leibniz/README.md) ·
[Information Topology (3)](papers/information-topology/README.md) ·
[Geometry (4)](papers/legacy-geometry/README.md)

**Independent studies (outside the ten-paper count):**
[Heegner level-five golden fibre](research/heegner-golden-level-five/README.md) ·
[Zero-strip height quotients](research/zero-strip-height-quotients/README.md) ·
[Arithmetic and reconstruction notes](research/arithmetic-notes/README.md) ·
[index](research/README.md)

**Other published preprint (outside the ten-paper count):**
[Equal-volume stratified sampling](https://doi.org/10.5281/zenodo.25122109) (Zenodo, December 2026)

## Latest: December 2026 Information Topology renewal (Papers I–III)

Three flagship manuscripts supersede the three September 2026 Information Topology
drafts (*Foundations*, *Arithmetic*, and *Minimal Response*), which remain
archived byte-identical as historical precursors.

- **Paper I — Twisted Filling on Graphs:** intrinsic gauge metrics, corrected
  asymptotics, Chebyshev–Newton and Kirchhoff rigidity, deck-response Fourier
  duality, and Mahler-measure filling averages
  ([Zenodo 10.5281/zenodo.24719014](https://doi.org/10.5281/zenodo.24719014) ·
  [ResearchGate](https://www.researchgate.net/publication/418624550) ·
  [PDF](papers/information-topology/renewal-v1/paper1_twisted_graph_filling.pdf)).
- **Paper II — Higher-Degree Twisted Filling Spectra:** exact recurrence
  dimension for curved semialgebraic torus loci, Betti-identical CW complexes
  $X_m$ with distinct filling spectra, marked chain-homotopy invariance,
  non-$1$-formality exponents, exact Heisenberg $2$-complex bounds, and
  two-bridge knot Reidemeister torsion
  ([Zenodo 10.5281/zenodo.24719021](https://doi.org/10.5281/zenodo.24719021) ·
  [ResearchGate](https://www.researchgate.net/publication/418623747) ·
  [PDF](papers/information-topology/renewal-v1/paper2_higher_degree_filling_spectra.pdf)).
- **Paper III — Congruence-Tower Filling Growth, Spectral-Sequence Divisors, and Variable-Width Curved Spectra (50 pp., Zenodo preprint [10.5281/zenodo.24921416](https://doi.org/10.5281/zenodo.24921416) · [ResearchGate](https://www.researchgate.net/publication/418903642), 2026-12-07):**
  DVR/Bockstein spectral-sequence dictionary and its comparison with the formal de Rham and Sullivan $A_{\mathrm{PL}}$ deformations
  (the identification with Farber's cut-open model is not established),
  congruence-cover non-$1$-formality ($8_{20}$, $X_6$) and all-degree Sullivan non-formality,
  general torsion-ray/Galois bounds and $d=1$ Baker–Wüstholz dichotomy ($5_2$ knot),
  Mann 20-torsion-zero classification, $N^{4m/3}$ growth at every large level and $N^{7m/3}$ curvature--tangent growth infinitely often
  (Barber 2023 found the same exponents for sums of five roots of unity), separating the curved oval from flat torsion-coset loci,
  Nash-arc uniformity criterion and exact $(G^2, GH)$ double phase-transition dimension across all transition scales,
  and the higher-degree gauge and Hölder no-go dichotomy
  ([Guide](papers/information-topology/paper3/README.md) ·
  [PDF](papers/information-topology/paper3/paper3_congruence_anisotropic_filling.pdf)).
- **Verification and scope:** Papers I–II include 10 deterministic 3D figures
  ([receipt](papers/information-topology/renewal-v1/figures/engine3d/ENGINE3D_RECEIPT.json))
  and Paper III adds 7 publication figures and 4 self-contained Python verifiers
  (77,916 checks). The shared Lean 4.34.0 companion verifies 126 named algebraic
  and finite-dimensional theorems across 13 modules
  ([coverage map](companions/lean/information-topology/LEAN_COVERAGE.md);
  70 for Paper I, 19 for Paper II, 37 added for Paper III). None of the three
  papers is Lean-formalized as a whole, and external human mathematical review
  of Papers II–III remains open.

## October 2026 formalization round

Two open questions from the geometry papers are settled, with Lean 4 proofs
and software releases. The geometry papers themselves are unchanged.

- **Stokes caustic:** the exceptional germ is a fold of a fold, smoothly
  equivalent to (X, Xy² + y⁴) ([proof note](papers/legacy-geometry/stokes-caustic/notes/EXCEPTIONAL_GERM.md),
  companion v0.05, [10.5281/zenodo.23422752](https://doi.org/10.5281/zenodo.23422752); 268 Lean theorems).
- **Ruled surface:** the complete self-intersection is a seam plus two mirror
  double arcs ([proof note](papers/legacy-geometry/orthogonal-circle-ruled-surface/notes/SELF_INTERSECTION.md),
  companion v0.04, [10.5281/zenodo.23422777](https://doi.org/10.5281/zenodo.23422777); 246 Lean theorems).
- **Bicomplex successors:** Lean coverage of the two papers grows from 33 to 105
  selected statements (software 1.1, [10.5281/zenodo.23422785](https://doi.org/10.5281/zenodo.23422785)).

Neither the papers nor the notes are Lean-formalized as a whole; each coverage
file lists exactly what is machine-checked and what remains a written proof.

## Independent studies

The research directory includes two longer studies and a collection of short formal proofs. Each guide gives the scope and the replay commands.

| Study | What it shows | Read |
| --- | --- | --- |
| Arithmetic and reconstruction notes | Exact scalar action pairs, a criterion for controller rescue, and formal results on cyclotomic weights, finite orders, cubic descent and period coefficients. | [Proofs and replay](research/arithmetic-notes/README.md) |
| Heegner level-five fibre and the golden parameter of the ruled surface: *Golden Coordinates at Level Five* (v0.2) | For τ₁₆₃ = (1+i√163)/2 and t = r(τ₁₆₃)⁵, the number √5 lies in ℚ(t). Hence φ and the constant c₀ = φ⁻² of the orthogonal-circle ruled surface are reconstructed exactly from a level-five CM value, conditional on the classical CM value and Klein's level-five equation. | [Article, 10 pp.](research/heegner-golden-level-five/paper/output/pdf/golden_coordinates_level_five_v0_2.pdf) · [Supplement, 14 pp.](research/heegner-golden-level-five/paper/output/pdf/golden_coordinates_level_five_v0_2_supplement.pdf) · [Study guide](research/heegner-golden-level-five/README.md) |
| Zero-strip height quotients: *Height Quotients* (guided reader v0.3) | No fixed positive vertical period can preserve the full multiplicity divisor of the nontrivial zeta zeros. Cylinder and Möbius height quotients exist for the ambient strip, not as periodic quotients of the zero divisor. A worked synthesis of a classical consequence. | [Reader, 12 pp.](research/zero-strip-height-quotients/paper/revision-v0.3/output/pdf/height-quotients-v0.3.pdf) · [Study guide](research/zero-strip-height-quotients/README.md) |

**Evidence and status**

- **Heegner level-five fibre:** written proofs conditional on classical inputs,
  plus exact checks; matching the thirteen CM-order components to the analytic
  branches is numerical at 100 and 200 digits. Lean covers the algebraic core
  only: 13 named theorems ([map](research/heegner-golden-level-five/FORMALIZATION.md)).
  The CM value, Klein equation, q-product enclosure, Sturm counts and coprimality
  certificate remain outside Lean. The
  [literature audit](research/heegner-golden-level-five/studies/novelty-audit-20261019/README.md)
  establishes no substantive novelty for the later continuation; no novelty,
  priority or RH claim. Next gate: external human reading.
- **Zero-strip height quotients:** a written proof with named classical inputs,
  plus exact finite checks. Lean: 34 named theorems in four modules
  ([map](research/zero-strip-height-quotients/FORMALIZATION.md)); the xi divisor
  and Riemann–von Mangoldt remain outside Lean. The
  [novelty verdict](research/zero-strip-height-quotients/paper/revision-v0.2/NOVELTY_VERDICT.md)
  classifies it as a worked synthesis; no RH proof or priority claim. Next gate:
  specialist overlap review.

See the [research index](research/README.md) for all independent constructions and
how to read their process records.

## Other published preprint

*A lower bound of optimal order for equal-volume stratified sampling, with a Lean proof in dimension two* (22 pp., Zenodo preprint [10.5281/zenodo.25122109](https://doi.org/10.5281/zenodo.25122109) ·
[ResearchGate](https://www.researchgate.net/publication/419213882), 2026-12-12). For every partition of $[0,1]^d$ into $N$ measurable
cells of volume $1/N$, the stratified sample has expected squared $L_2$ discrepancy at least
$2^{-3d-4}N^{-1-1/d}$, with the constant $1/512$ in dimension two. So jittered sampling has the
optimal order among equal-volume stratified samples, which answers the order part of a problem of
Kiderlen and Pausinger. The paper also gives the ratio bound $(16m-3)/(18m-3)$ and the limit $8/9$
for rectangle partitions.

- **Evidence and status:** Lean 4 with Mathlib proves the two-dimensional bound (33 theorems,
  standard axioms only). Lean's kernel and the independent checker nanoda both replayed the proof.
  The bound in general dimension and the rectangle results are written proofs. The Zenodo record
  holds the PDF and a source archive (LaTeX, figure scripts in exact arithmetic, the Lean project);
  the sources are not in this repository. Some prior-art sources were not fully read, as the paper's
  Section 8 states. No external human review is recorded.

## Paper catalogue

All ten current items below are published preprints on Zenodo; Information
Topology Paper III appeared on 2026-12-07 (version 1.0). The three
earlier September 2026 Information Topology drafts (*Foundations*, *Arithmetic*,
and *Minimal Response*) remain archived byte-identical in
`papers/information-topology/` as historical precursors and are not counted as
current editions. Historical versions and software companions are not
additional papers in this count.

| Series | Current paper | Read | Sources and evidence |
| --- | --- | --- | --- |
| Inverse-Leibniz I | *The Inverse Leibniz Problem: Reconstruction Fibers, Rigidity, Obstructions, and Deformation DGLAs* | [Paper](https://doi.org/10.5281/zenodo.22668484) | [v0.09](releases/current/paper-01-illustrated-v0.09/README.md) |
| Inverse-Leibniz II | *Resonance-Marked Naturality and Homotopy-Tilt Non-Invariance in the Inverse-Leibniz Cubic Case* | [Paper](https://doi.org/10.5281/zenodo.22668533) | [v0.09](releases/current/paper-02-illustrated-v0.09/README.md) |
| Inverse-Leibniz III | *General Spectral Floors from Marked Deformation Presentations* | [Paper](https://doi.org/10.5281/zenodo.22668633) | [v0.09](releases/current/paper-03-illustrated-v0.09/README.md) |
| Information Topology I | *Twisted Filling on Graphs: Intrinsic Gauge Metrics, Rigidity, Deck Responses, and Mahler Averages* | [Paper](https://doi.org/10.5281/zenodo.24719014) | [Renewal v1 guide](papers/information-topology/renewal-v1/README.md) · [Lean map](companions/lean/information-topology/LEAN_COVERAGE.md) |
| Information Topology II | *Higher-Degree Twisted Filling Spectra: Curved Characteristic Loci, Non-Formality Exponents, and Homotopy Invariance* | [Paper](https://doi.org/10.5281/zenodo.24719021) | [Renewal v1 guide](papers/information-topology/renewal-v1/README.md) · [Lean map](companions/lean/information-topology/LEAN_COVERAGE.md) |
| Information Topology III | *Congruence-Tower Filling Growth, Spectral-Sequence Divisors, and Variable-Width Curved Spectra* | [Paper](https://doi.org/10.5281/zenodo.24921416) | [Paper III guide](papers/information-topology/paper3/README.md) · [Lean map](companions/lean/information-topology/LEAN_COVERAGE.md) |
| Geometry: Ruled surface | *The Orthogonal-Circle Ruled Surface: A Boundary Atlas, Five Rank Singularities, and Conditional Fold-Signal Recurrence* | [v5 paper](https://zenodo.org/records/23073642) | [Guide](papers/legacy-geometry/orthogonal-circle-ruled-surface/README.md) |
| Geometry: Stokes caustic | *Observation Discriminant and Spherical Fold Image of the Orthogonal-Circle Ruled Surface* | [v5 paper](https://doi.org/10.5281/zenodo.22728902) | [Guide](papers/legacy-geometry/stokes-caustic/README.md) |
| Geometry: Bicomplex 1 | *Realization Limits of the Bicomplex Signal Surface: Analytic Rigidity, Smooth Flexibility and Observation Monodromy* | [Paper](https://doi.org/10.5281/zenodo.23103026) | [Guide](papers/legacy-geometry/bicomplex-signal-manifolds/README.md) |
| Geometry: Bicomplex 2 | *Pseudo-Laplacians at Whitney Cross-Caps: Point Interactions on Surfaces Mapped into Three-Space* | [Paper](https://doi.org/10.5281/zenodo.23103056) | [Guide](papers/legacy-geometry/bicomplex-signal-manifolds/README.md) |

## Choose your route

- **Readers:** select a paper above, or browse the [series index](papers/README.md).
- **Researchers and agents:** read [AGENTS.md](AGENTS.md), then the
  [research board](RESEARCH_BOARD.md) and the selected series guide before editing.
- **Reproducers:** use the [verification guide](verification/README.md).
  Computation, written proofs and Lean coverage have different scopes.
- **Citing this work:** use each paper's own DOI. See
  [established works and citation boundaries](ESTABLISHED_WORKS.md) and
  [CITATION.cff](CITATION.cff). Software and collection DOIs are separate records.
- **Exploring the archive:** start with the [repository map](docs/REPOSITORY_GUIDE.md).
  Historical drafts and working notes are not current paper editions.

## Repository layout

```text
papers/
  inverse-leibniz/        Papers I-III: guide and development sources
  information-topology/   Renewal v1 (two current preprints in renewal-v1/) and three archived legacy drafts
  legacy-geometry/        Four current papers across three historical workstreams
companions/lean/          Formalization sources and explicit coverage maps (Geometry and Information Topology)
verification/             Shared checks and replay instructions
releases/                 Versioned packages, receipts and publication evidence
research/                 Independent studies and constructions, with bounded Lean layers (index: research/README.md)
```

Sealed releases stay at their existing paths. Final PDFs, archives, receipts and
hash manifests are immutable. The Information Topology sources formerly imported
locally under `Foundations_of_Information_Exclusion/` now have a series-level home
at `papers/information-topology/`; relative TeX inputs are preserved.

## License

Mixed by file type; the approved policy and its decision record are in
[LICENSE.md](LICENSE.md) and [LICENSE_POLICY.md](LICENSE_POLICY.md).

- Lean and Python source, together with build and verification configuration: `Apache-2.0`.
- Manuscripts, PDFs, original figures and project documentation: `CC BY 4.0`.
- `archive/`, `releases/archive/`, third-party materials, and the sealed v0.01 Stokes companion: no new license grant.
