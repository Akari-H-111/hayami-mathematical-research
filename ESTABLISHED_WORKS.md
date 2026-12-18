# Established works and citation boundaries

Reader navigation updated: 2026-12-01. See the [nine-paper catalogue](README.md)
for titles and direct reading links, and the [research board](RESEARCH_BOARD.md)
for current work. These inventories record evidence scopes; they are not a new
whole-paper mathematical or live-platform audit.

## Current papers

| Family | Current editions | Citation and evidence boundary |
| --- | --- | --- |
| [Inverse-Leibniz](papers/inverse-leibniz/README.md) | Papers I-III, illustrated v0.09, sealed published preprints | Individual paper DOIs: `10.5281/zenodo.22668484`, `10.5281/zenodo.22668533`, `10.5281/zenodo.22668633`. Shared-material collection DOI: `10.5281/zenodo.22663942`. Fixed contractions, marking and finite-order hypotheses remain essential. |
| [Information Topology](papers/information-topology/README.md) | Renewal v1 Papers I-II (28 pp. each), published Zenodo preprints (2026-12-01), and Paper III (50 pp.), published Zenodo preprint (2026-12-07); three September 2026 legacy drafts archived byte-identical | Zenodo preprints `10.5281/zenodo.24719014` (Paper I, RG `418624550`) and `10.5281/zenodo.24719021` (Paper II, RG `418623747`) and `10.5281/zenodo.24921416` (Paper III, RG `418903642`; own PDF and source ZIP), with shared source archive and 89-theorem partial Lean 4.34.0 companion (70 Paper I, 19 Paper II; neither paper is wholly Lean-formalized). External human review of Paper II remains open. The three archived legacy drafts have no DOI, and finite checks do not certify limsup, Hausdorff-dimension or asymptotic claims. |
| [Ruled surface](papers/legacy-geometry/orthogonal-circle-ruled-surface/README.md) | Published v5 paper and companion v0.04 (2026-10-17) | Paper DOI `10.5281/zenodo.23073642`, v0.04 software `10.5281/zenodo.23422777` (earlier v0.03 `10.5281/zenodo.23073654`), and software concept `10.5281/zenodo.23073653`. Release v0.04 contains 246 named Lean theorems of its own, including self-intersection results. On later `main`, 312 named Lean declarations are Lean-verified, including signature and axiom checks, with no written proofs counted. That higher count adds closed-fiber theorems along with previously proved lemmas newly brought under audit. Analytic Whitney charts remain proved only in writing, outside Lean. |
| [Stokes caustic](papers/legacy-geometry/stokes-caustic/README.md) | Published v5 paper and companion v0.05 (2026-10-17) | Paper DOI `10.5281/zenodo.22728902`, v0.05 software `10.5281/zenodo.23422752` (earlier v0.04 `10.5281/zenodo.23057630` and criterion-level v0.03, which stopped at fold criteria), and software concept `10.5281/zenodo.22726976`. Release v0.05 contains 268 named Lean theorems of its own. Lean proves the full smooth normal form `(X, X*y^2 + y^4)` with reflection-equivariant charts, but only for the specific exceptional germ of the Stokes v5 observation map. Restricted symmetry-breaking versality was outside the v0.05 Lean normal-form result. On later `main`, 279 named Lean declarations are Lean-verified, including signature and axiom checks, adding quintic identities with no written proofs counted. Separately on `main`, written proofs outside Lean analyze a selected odd quintic member using smooth division and vector-field integration. Neither the Lean formalization nor these written proofs provide a general classification of germs. |
| [Bicomplex successors](papers/legacy-geometry/bicomplex-signal-manifolds/README.md) | Two published successor preprints and software 1.1 (2026-10-17) | Paper DOIs `10.5281/zenodo.23103026` and `10.5281/zenodo.23103056`, and software 1.1 `10.5281/zenodo.23422785` (earlier 1.0 `10.5281/zenodo.23103299`). Release 1.1 contains 105 selected named Lean theorems of its own. On later `main`, 201 named Lean declarations are Lean-verified, including signature and axiom checks, with no written proofs counted. Those Lean declarations include results showing that scalar energy and mass tend to zero on one fixed ball under coefficient hypotheses, with no geometric chart constructed. Neither paper is wholly formalized in Lean, as some operator and PDE arguments rely on written proofs or outside literature. |

Cite the mathematical paper for its results and the version-specific software
record when using its formalization or reproducibility package. Concept and
collection DOIs are not interchangeable with paper DOIs. See
[CITATION.cff](CITATION.cff) for repository citation metadata.

## Other published preprint

- *A lower bound of optimal order for equal-volume stratified sampling, with a Lean proof in dimension two*, Zenodo preprint [`10.5281/zenodo.25122109`](https://doi.org/10.5281/zenodo.25122109) (version 1.0, 2026-12-12;
  ResearchGate [`419213882`](https://www.researchgate.net/publication/419213882)). Outside the ten-paper catalogue; its sources are
  not in this repository. The record holds the 22-page PDF (CC BY 4.0) and a source
  archive (Apache-2.0 for the Lean files and scripts). Lean 4 with Mathlib proves the
  two-dimensional bound (33 theorems), replayed by Lean's kernel and by nanoda; the
  general-dimension bound and the rectangle theorems are written proofs. No external
  human review is recorded.

## Historical and independent evidence

The [research index](research/README.md) lists the independent studies and
constructions under `research/`. The first four entries below are independent of
the nine-paper catalogue; the last two document legacy reconstruction and version
history for papers that are in it.

- [Independent transfer v0.05](research/independent_transfer_v0_05/RESEARCH_LOG.md):
  a new degree-two splitting and fixed projection with exact-rational replay;
  arities 4-22 vanish in that completion and frozen arity 23 is nonzero. This is
  not recovery of the missing historical contraction.
- [Feedback matrices v0.06](research/feedback_matrices_v0_06/RESEARCH_LOG.md):
  exact entry, right-hand-side, solution, inverse and determinant checks for a
  new reproducible feedback system; the historical `34 x 560` entries remain missing.
- [Heegner level-five golden fibre](research/heegner-golden-level-five/README.md):
  *Golden Coordinates at Level Five*, v0.2 portrait article (10 pages) and
  14-page supplement; the v0.1 atlas is a frozen checkpoint. A public research
  archive with no DOI, Zenodo record or `releases/` package, and no recorded
  external human reading. Written proofs depend on the classical CM value and
  Klein's level-five equation; exact checks replay, and matching the thirteen
  CM-order components to the analytic branches is numerical at 100 and 200
  digits. `LEAN-PASSED` covers the algebraic core only
  (13 named theorems; see the [formalization map](research/heegner-golden-level-five/FORMALIZATION.md)).
  The [literature audit](research/heegner-golden-level-five/studies/novelty-audit-20261019/README.md)
  establishes no substantive novelty for the later continuation. No novelty,
  priority or RH claim; do not cite it as a published paper.
- [Zero-strip height quotients](research/zero-strip-height-quotients/README.md):
  *Height Quotients*, guided reader v0.3 (12 pages); v0.1 and v0.2 are preserved
  checkpoints. A public research archive with no DOI, Zenodo record or
  `releases/` package, and no recorded external human reading. The classical no-go for a periodic zeta zero divisor and the height
  quotient audit rest on named inputs (local finiteness of the xi divisor,
  Riemann–von Mangoldt). `LEAN-PASSED` covers 34 named theorems in four modules
  and constructs neither the xi divisor nor its count (see the
  [formalization map](research/zero-strip-height-quotients/FORMALIZATION.md)).
  The [novelty verdict](research/zero-strip-height-quotients/paper/revision-v0.2/NOVELTY_VERDICT.md)
  classifies it as a worked synthesis. No RH proof or priority claim; specialist
  overlap review is pending, and it should not be cited as a published paper.
- [Legacy reconstruction](verification/legacy-reconstruction/README.md):
  historical final-PDF hashes, authority classification, claim ledgers and finite
  CAS baseline. Ruled v4 and Bicomplex v12 source ancestors are not recovered
  final sources. Stokes v5 has a content-aligned recovered source candidate.
- [Bicomplex version history](papers/legacy-geometry/bicomplex-signal-manifolds/README.md):
  the two successors replace the historical v11/v12 preprint for current reading;
  intermediate working notes and sealed local checkpoints are not extra papers.

## Status vocabulary

`PUBLISHED` records platform publication evidence at its recorded date.
`SEALED` means a particular immutable local package with hashes and acceptance
records. `LEAN-PASSED` and `CAS-PASSED` apply only to the specified modules or
checks. `PDF-LOCKED` records historical source authority, not mathematical truth.
Research sources shared on GitHub do not acquire a DOI or sealed status by being
committed. See each workstream's original receipt for its precise scope and date.
