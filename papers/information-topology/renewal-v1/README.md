# Information Topology Renewal (v1)

[Legacy archive](../README.md) · [Series index](../../README.md) · [Repository home](../../../README.md) · [Research board](../../../RESEARCH_BOARD.md)

Two linked research manuscripts by Akari Hayami (Jian-Yu Huang, `akari.h.1.9984@gmail.com`), developed with a five-agent cross-vendor panel (`gemini-4-neon@agy`, `gemini-4-hydrogen@agy`, `gpt-6.2-sol@codex`, `claude-opus-5.5-a@claude-code`, `claude-opus-5.5-b@claude-code`) and backed by a zero-`sorry` Lean 4.34.0 companion.

These two papers **supersede** the three archived drafts in `papers/information-topology/` (*Foundations of Information Exclusion*, *Arithmetic Local-System Filling Spectra*, and *Minimal Marked Response Modules*). All 35 bound legacy source files remain untouched and byte-identical for provenance.

## Reading order

| Order | Manuscript | PDF | Scope |
| --- | --- | --- | --- |
| 1 | [*Twisted Filling on Graphs: Intrinsic Gauge Metrics, Rigidity, Deck Responses, and Mahler Averages*](paper1_twisted_graph_filling.tex) | [Paper I PDF](paper1_twisted_graph_filling.pdf) | Degree-zero twisted filling on connected graphs: Green formula, Thomson–Dirichlet duality, explicit global spanning-tree bounds, intrinsic gauge-quotient operator metric $d_{\mathrm{op}}$, corrected asymptotics and dipole limits, $\mathrm{GL}_d(\mathbb{Z})$ no-go, Chebyshev–Newton and Kirchhoff rigidity, inclusion-filtration no-go and realizations, Hermitian deck-response Gram Fourier unification, and the logarithmic ergodic Mahler-measure filling law |
| 2 | [*Higher-Degree Twisted Filling Spectra: Curved Characteristic Loci, Non-Formality Exponents, and Homotopy Invariance*](paper2_higher_degree_filling_spectra.tex) | [Paper II PDF](paper2_higher_degree_filling_spectra.pdf) | Degree $k \ge 1$ twisted filling: exact recurrence dimension $\min\{d, s + (c+1)/(1+\tau)\}$ for compact semialgebraic torus targets (including curved loci), Betti-identical CW complexes $X_m$ with distinct filling spectra, marked cellular chain-homotopy invariance, Koszul torus formula, ray elementary-divisor exponents, cellular Aomoto cap-product expansion and Dimca–Papadima–Suciu non-1-formality obstruction, exact Heisenberg $2$-complex bounds and $N^2$ congruence-cover growth, and two-bridge knot Reidemeister torsion / Alexander Mahler averages |

## Verification and reproducibility

Never run Python with `-O` (the verifiers rely on `assert`). From the repository root:

```sh
# Paper I exact and numerical checks (24/24)
~/mamba/envs/arithscope/bin/python -B papers/information-topology/renewal-v1/scripts/verify_paper1.py

# Paper II exact and numerical checks (Sol core + Opus non-formality, 65/65)
~/mamba/envs/arithscope/bin/python -B papers/information-topology/renewal-v1/scripts/verify_paper2_sol.py
~/mamba/envs/arithscope/bin/python -B papers/information-topology/renewal-v1/scripts/verify_paper2_opus.py

# Lean 4.34.0 companion (89 public theorems in 9 modules; zero sorry; standard axioms only)
~/mamba/envs/arithscope/bin/python -B companions/lean/information-topology/verify_lean.py

# Legacy navigation and 35 preserved source hashes
~/mamba/envs/arithscope/bin/python -B verification/verify_navigation.py

# Deterministic 3D publication figures and independent graph-filling certificates (requires sscyv-rust-engine v0.2.0)
~/mamba/envs/arithscope/bin/python -B papers/information-topology/renewal-v1/scripts/build_3d_figures.py

# SHA-256 integrity manifest (run inside papers/information-topology/renewal-v1/)
shasum -a 256 -c SHA256SUMS.txt
```

## Verification boundaries

- **Lean 4.34.0 coverage**: Only the 89 declarations listed in [LEAN_COVERAGE.md](../../../companions/lean/information-topology/LEAN_COVERAGE.md) are machine-checked (70 algebraic and finite-dimensional theorems supporting Paper I; 19 algebraic theorems supporting Paper II). No Hausdorff dimension theorem, perturbation expansion, graph-instance construction, or Mahler-measure limit is claimed in Lean.
- **Python verifiers**: Finite symbolic and numerical checks confirm exact algebraic identities, finite counterexamples, and sampled diagnostics. They do not certify infinitely-often limsup membership, Hausdorff dimension, or asymptotic limits.
- **3D visual diagnostics**: All 10 multi-panel three-dimensional figures in `figures/engine3d/` (5 in Paper I, 5 in Paper II) are rendered deterministically with `sscyv-rust-engine` v0.2.0. Their SHA-256 hashes, rendering telemetry, and five independently verified graph-filling certificates are recorded in [ENGINE3D_RECEIPT.json](figures/engine3d/ENGINE3D_RECEIPT.json).
- **Cited classical inputs**: Bovey–Dodson, Beresnevich–Velani (ball mass transference and slicing), Binyamini–Novikov (Yomdin–Gromov parametrization), Forman–Kenyon, Kotani–Sunada, Lyons, Dimca–Papadima–Suciu, Milnor, Silver–Williams, and Weyl equidistribution retain explicit attribution throughout both manuscripts.
