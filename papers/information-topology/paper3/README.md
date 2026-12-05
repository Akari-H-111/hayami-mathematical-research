# Information Topology Renewal — Paper III

[Series overview](../README.md) · [Renewal v1 (Papers I--II)](../renewal-v1/README.md) · [Series index](../../README.md) · [Repository home](../../../README.md) · [Research board](../../../RESEARCH_BOARD.md)

*Congruence-Tower Filling Growth, Spectral-Sequence Divisors, and Variable-Width Curved Spectra* (50 pp., 7 figures) by Akari Hayami (Jian-Yu Huang, `akari.h.1.9984@gmail.com`), developed with a five-agent cross-vendor panel (`gemini-4-neon@agy`, `gemini-4-hydrogen@agy`, `gpt-6.1-sol@codex`, `claude-opus-5.5-a@claude-code`, `claude-opus-5.5-b@claude-code`) and backed by an extended zero-`sorry` Lean 4.34.0 companion.

All 31 hash-bound files of [Papers I--II](../renewal-v1/README.md) and all 35 archived legacy source files remain untouched and byte-identical.

## Manuscript and scope

- **TeX entrypoint:** [paper3_congruence_anisotropic_filling.tex](paper3_congruence_anisotropic_filling.tex)
- **Compiled PDF (50 pp., zero warnings / overfull boxes):** [paper3_congruence_anisotropic_filling.pdf](paper3_congruence_anisotropic_filling.pdf)
- **Sections:**
  1. [Introduction and overview of results](sections/p3_sec1_intro.tex)
  2. [Spectral-sequence divisors and formality obstructions](sections/p3_sec2_spectral.tex) — DVR/Bockstein dictionary, filtered comparison with the formal de Rham deformation and its Sullivan $A_{\mathrm{PL}}$ analogue (the identification with Farber's cut-open model is not established), congruence-cover non-$1$-formality ($8_{20}$ counterexample and $X_6$ lift), and all-degree Sullivan non-formality ($r_k \le 1$).
  3. [Congruence-tower filling growth and curved-locus arithmetic](sections/p3_sec3_congruence.tex) — torsion-ray lower bound and Vandermonde exponent cap, Galois exponential upper bound, $d=1$ two-sided growth and Baker--W\"ustholz dichotomy ($5_2$ knot), Mann 20-torsion-zero classification of $G=0$, strict convexity and the $N^{4m/3}$ bound at every large level, curvature--tangent cancellation ($\limsup \ge 7m/3 > 2m$), and curved-vs-flat separation. Barber (Bull. LMS 2023) obtained the exponents $4/3$ and $7/3$ for sums of five roots of unity; Remark 3.11 states the relation and what Paper III adds.
  4. [Multivariable uniformity and variable-width curved spectra](sections/p3_sec4_anisotropic.tex) — determinantal-minor / Nash-arc uniformity criterion, exact $(G^2, GH)$ double phase-transition dimension across all transition scales via 1D ball mass transference and Fatou slicing, general variable-width curved tube theorem, and finite-contact family.
  5. [Higher-degree gauge and H\"older no-go dichotomy & verification](sections/p3_sec5_nogo_and_lean.tex) — Weyl--Mirsky spectral collapse, diagonal voltage criterion and loopless dual-graph surface duality, filling-faithful H\"older-$1/r$ obstruction, sharp dichotomy, and the Lean/Python coverage boundaries.

## Verification and reproducibility

Never run Python with `-O` (the verifiers rely on `assert`). From the repository root:

```sh
# Section 2: exact truncated SNF over Q[[eps]] vs Toeplitz Bockstein ranks on selected examples (40/40)
~/mamba/envs/arithscope/bin/python -B papers/information-topology/paper3/scripts/verify_p3_spectral.py

# Section 3: exhaustive (Z/30)^2 and (Z/60)^2 enumerations, 5_2 knot, numerical g(N), 608 chords at 160 digits (26/26)
~/mamba/envs/arithscope/bin/python -B papers/information-topology/paper3/scripts/verify_p3_congruence.py

# Section 4: exact identities, Taylor coefficients, rational grids, high-precision diagnostics (75,835 assertions)
~/mamba/envs/arithscope/bin/python -B papers/information-topology/paper3/scripts/verify_p3_anisotropic.py

# Section 5: exact D1 D2 = 0 and grid voltages; seeded numerical Weyl, gauge and spectra checks (2,015 checks)
~/mamba/envs/arithscope/bin/python -B papers/information-topology/paper3/scripts/verify_p3_nogo.py

# Regenerate Figures 2, 3, 5 and 6; asserts selected caption numbers and every level of Fig. 2(a); no creation date, so rebuilds are byte-stable
~/mamba/envs/arithscope/bin/python -B papers/information-topology/paper3/scripts/build_p3_figures.py

# Regenerate Figures 1 and 4 (knot 8_20 cover splitting; one golden-zero chord); asserts the computed caption numbers
~/mamba/envs/arithscope/bin/python -B papers/information-topology/paper3/scripts/build_p3_extra_figures.py

# Lean 4.34.0 companion (126 public theorems in 13 modules: 89 Papers I-II + 37 Paper III; zero sorry; standard axioms only)
~/mamba/envs/arithscope/bin/python -B companions/lean/information-topology/verify_lean.py

# Navigation and SHA-256 integrity across legacy, renewal-v1, and Paper III
~/mamba/envs/arithscope/bin/python -B verification/verify_navigation.py

# Paper III SHA-256 manifest (run inside papers/information-topology/paper3/)
shasum -a 256 -c SHA256SUMS.txt
```

## Verification boundaries

- **Lean 4.34.0 coverage:** Only the 126 theorems listed in [LEAN_COVERAGE.md](../../../companions/lean/information-topology/LEAN_COVERAGE.md) (89 for Papers I--II, 37 added for Paper III across `CurvedLocus`, `GaugeNoGo`, `CoverFourier`, and `HeisenbergSpectrum`) are machine-checked. Paper III is not Lean-formalized as a whole; see Section~6 of the manuscript for the full negative-scope list.
- **Python verifiers:** All four scripts pass (77,916 total checks on 2026-12-05). Finite exact checks and high-precision diagnostics do not prove asymptotic, measure-theoretic, or infinitely-often theorems, the general Galois bound, the Baker--W\"ustholz theorem, or the general dictionary and comparison theorems.
- **Independent checks:** Four reports and the record of the corrections made from them are in [checks/](checks/) (see [checks/APPLIED.md](checks/APPLIED.md)).
- **Open problems preserved honestly:** The identification with Farber's cut-open spectral sequence; polynomial lower bounds on $g(N)$ for the curved $d=2$ oval (Myerson's question; Habegger 2018 and Cheng 2026 give partial results; the oval is not essentially atoral in the sense of Dimitrov--Habegger), random-model $\liminf = 2$ and $\limsup = 3$, $\mu(\theta) = 2$ for the $5_2$ knot, critical Haar measure at $\alpha = 4/3$, profiles optimized only at $\theta_* \ge 1$, and rotated irrational-tangent anisotropic bulges remain explicitly open.
