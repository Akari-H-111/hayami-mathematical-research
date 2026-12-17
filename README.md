# Hayami Mathematical Research

By Akari Hayami (Jian-Yu Huang).

This repository holds ten current preprints across [Inverse-Leibniz](papers/inverse-leibniz/README.md), [Information Topology](papers/information-topology/README.md), and [Geometry](papers/legacy-geometry/README.md), plus [independent studies](research/README.md). Proofs, checks, and archives stay separate.

## Featured preprints

The December 2026 Information Topology series supersedes three archived September drafts:

- **Papers I–II (`papers/information-topology/renewal-v1/`):** Twisted graph filling, gauge metrics, rigidity, Mahler averages, higher-degree spectra, and homotopy invariance ([guide](papers/information-topology/renewal-v1/README.md), Paper I [Zenodo](https://doi.org/10.5281/zenodo.24719014)/[PDF](papers/information-topology/renewal-v1/paper1_twisted_graph_filling.pdf), Paper II [Zenodo](https://doi.org/10.5281/zenodo.24719021)/[PDF](papers/information-topology/renewal-v1/paper2_higher_degree_filling_spectra.pdf)).
- **Paper III (`papers/information-topology/paper3/`):** Published separately on 2026-12-07 on congruence-tower growth, spectral-sequence divisors, and curved spectra ([guide](papers/information-topology/paper3/README.md), [Zenodo](https://doi.org/10.5281/zenodo.24921416)/[PDF](papers/information-topology/paper3/paper3_congruence_anisotropic_filling.pdf)).

## What has been verified?

These checks cover bounded statements, not full papers. **Lean verified** gives audit/coverage counts, **Written proof** paper results, **Open** questions, review gates, or Lean gaps.

| Subject | Lean verified | Written proof | Open |
|---|---|---|---|
| [Information Topology I–III](papers/information-topology/README.md) | 126 reported in 13 modules ([coverage](companions/lean/information-topology/LEAN_COVERAGE.md), Lean 4.34.0, not re-run) | Twisted filling, gauge metrics, higher-degree spectra, congruence growth | External review (II–III), Farber model link |
| [Stokes caustic](papers/legacy-geometry/stokes-caustic/README.md) | 279 named audits (Lean 4.33.1), quintic identities | v5, [exceptional germ](papers/legacy-geometry/stokes-caustic/notes/EXCEPTIONAL_GERM.md), smooth division, integration | Lean gap: smooth division, vector-field integration |
| [Ruled surface](papers/legacy-geometry/orthogonal-circle-ruled-surface/README.md) | 312 named audits (Lean 4.33.1), closed fibers | v5, [self-intersection](papers/legacy-geometry/orthogonal-circle-ruled-surface/notes/SELF_INTERSECTION.md), analytic Whitney charts | Invariant boundary-observation convention |
| [Bicomplex manifolds](papers/legacy-geometry/bicomplex-signal-manifolds/README.md) | 194 named audits (Lean 4.33.1), conditional fixed-ball crosscap vanishing of scalar energy/mass under coefficient hypotheses (lemma constructs no chart) | Papers, Whitney metric, Weyl bounds | Lean gap: Whitney-metric Friedrichs operator |
| [Arithmetic notes](research/arithmetic-notes/README.md) | 196 named theorem/lemma `#print axioms` checks (Lean 4.34.0) | Cyclotomic uniqueness, orders, cubic check | Analytic period identification, global Selmer descent |

## Paper catalogue

Ten current preprints across three families ([papers/](papers/README.md)):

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

## Independent studies

Outside the ten-paper count, [research/](research/README.md) holds [arithmetic notes](research/arithmetic-notes/README.md), [geometry extensions](research/geometry-extensions/README.md), [Heegner level-five](research/heegner-golden-level-five/README.md), [zero-strip height quotients](research/zero-strip-height-quotients/README.md), and exact constructions. Separately, [equal-volume stratified sampling](https://doi.org/10.5281/zenodo.25122109) (2026-12-12) archives its sources on Zenodo, outside this repository.

## Reproduce the results

From the repository root, verify links and guides:

```sh
python3 -B verification/verify_navigation.py
```

Mathematical and Lean checks live in [verification/README.md](verification/README.md), [geometry extensions](research/geometry-extensions/README.md), and [arithmetic notes](research/arithmetic-notes/README.md).

## Archived work

The three September 2026 Information Topology drafts (*Foundations*, *Arithmetic*, *Minimal Response*) stay unchanged in `papers/information-topology/`. Immutable releases live in `releases/`. See [repository guide](docs/REPOSITORY_GUIDE.md) and [research board](RESEARCH_BOARD.md).

## Citation and license

Cite each paper by its Zenodo DOI ([ESTABLISHED_WORKS.md](ESTABLISHED_WORKS.md)). Per [LICENSE.md](LICENSE.md) and [LICENSE_POLICY.md](LICENSE_POLICY.md): code and verification configuration use `Apache-2.0`, manuscripts, PDFs, figures, and documentation use `CC BY 4.0`, and `archive/`, `releases/archive/`, third-party materials, and the sealed v0.01 Stokes companion carry no new grant.
